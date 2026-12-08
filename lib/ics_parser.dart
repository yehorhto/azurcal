import 'lesson.dart';

/// Minimal ICS (iCalendar) parser, enough for ADE exports.
/// Written by hand so the app does not depend on a package whose API
/// changes between versions.
List<Lesson> parseIcs(String raw) {
  // 1. Normalise line endings, then "unfold" long lines: in ICS, a line that
  //    starts with a space or tab continues the previous line.
  final text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final lines = <String>[];
  for (final line in text.split('\n')) {
    if ((line.startsWith(' ') || line.startsWith('\t')) && lines.isNotEmpty) {
      lines[lines.length - 1] += line.substring(1);
    } else {
      lines.add(line);
    }
  }

  // 2. Collect the properties of each VEVENT block into a map.
  final lessons = <Lesson>[];
  Map<String, String>? event;
  for (final line in lines) {
    if (line == 'BEGIN:VEVENT') {
      event = {};
      continue;
    }
    if (line == 'END:VEVENT') {
      if (event != null) {
        final lesson = _toLesson(event);
        if (lesson != null) lessons.add(lesson);
      }
      event = null;
      continue;
    }
    if (event == null) continue;

    final colon = line.indexOf(':');
    if (colon < 0) continue;
    var name = line.substring(0, colon);
    final semicolon = name.indexOf(';'); // e.g. DTSTART;TZID=Europe/Paris
    if (semicolon >= 0) name = name.substring(0, semicolon);
    event[name.toUpperCase()] = line.substring(colon + 1);
  }

  // ADE does not export events in date order.
  lessons.sort((a, b) => a.start.compareTo(b.start));
  return lessons;
}

Lesson? _toLesson(Map<String, String> e) {
  final start = _parseDate(e['DTSTART']);
  final end = _parseDate(e['DTEND']);
  if (start == null || end == null) return null;

  final description = _unescape(e['DESCRIPTION'] ?? '').trim();
  return Lesson(
    title: _unescape(e['SUMMARY'] ?? '').trim(),
    room: _unescape(e['LOCATION'] ?? '').trim(),
    teacher: _teacherFrom(description),
    description: description,
    start: start,
    end: end,
  );
}

/// Handles 20261214T144500Z (UTC), 20261214T144500 (local) and 20261214 (date).
DateTime? _parseDate(String? value) {
  if (value == null) return null;
  final m = RegExp(r'^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})(Z)?)?$')
      .firstMatch(value.trim());
  if (m == null) return null;

  final year = int.parse(m[1]!);
  final month = int.parse(m[2]!);
  final day = int.parse(m[3]!);
  final hour = int.parse(m[4] ?? '0');
  final minute = int.parse(m[5] ?? '0');
  final second = int.parse(m[6] ?? '0');

  if (m[7] == 'Z') {
    // UTC time: convert to the phone's local time zone.
    return DateTime.utc(year, month, day, hour, minute, second).toLocal();
  }
  return DateTime(year, month, day, hour, minute, second);
}

String _unescape(String s) => s.replaceAllMapped(
    RegExp(r'\\([nN,;\\])'), (m) => m[1]!.toLowerCase() == 'n' ? '\n' : m[1]!);

/// ADE puts the teacher(s) as plain lines in DESCRIPTION, next to lines for
/// the module code ("TBFTR304 - ..."), the group ("G01TD-BUT 2T ...") and the
/// department ("GD - Informatique"). Those other lines contain digits, a
/// colon or " - ", a person's name does not. This is a heuristic: if some
/// names come out wrong, adjust the rule here.
String _teacherFrom(String description) {
  final names = <String>[];
  for (final raw in description.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    if (RegExp(r'\d').hasMatch(line)) continue;
    if (line.contains(':') || line.contains(' - ')) continue;
    names.add(line);
  }
  return names.join(', ');
}