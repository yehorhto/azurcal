import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ics_parser.dart';
import 'lesson.dart';
import 'strings.dart';

const _icsEndpoint =
    'https://edtweb.univ-cotedazur.fr/jsp/custom/modules/plannings/anonymous_cal.jsp';
const _projectId = '6';

/// Rolling window requested from ADE on every refresh.
const daysBack = 14;
const daysAhead = 180;

class TimetableResult {
  final List<Lesson> lessons;
  final DateTime fetchedAt;

  /// true when the download failed and we are showing the saved copy.
  final bool fromCache;

  const TimetableResult({
    required this.lessons,
    required this.fetchedAt,
    required this.fromCache,
  });
}

/// [source] is either a timetable code / ADE resource ID (letters, digits),
/// or a complete https link to an .ics export, used as is.
String buildIcsUrl(String source) {
  if (source.startsWith('http')) return source;
  final fmt = DateFormat('yyyy-MM-dd');
  final now = DateTime.now();
  final from = fmt.format(now.subtract(const Duration(days: daysBack)));
  final to = fmt.format(now.add(const Duration(days: daysAhead)));
  return '$_icsEndpoint?resources=${Uri.encodeQueryComponent(source)}'
      '&projectId=$_projectId&calType=ical&firstDate=$from&lastDate=$to';
}

/// Downloads the timetable. On success the raw ICS is saved on the phone;
/// on failure (no network, server down) the last saved copy is used.
Future<TimetableResult> loadTimetable(String source) async {
  final prefs = await SharedPreferences.getInstance();
  String problem;

  try {
    final res = await http
        .get(Uri.parse(buildIcsUrl(source)))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode == 200) {
      // Decode the bytes ourselves so accents (é, è, ...) stay correct.
      final body = utf8.decode(res.bodyBytes, allowMalformed: true);
      // Only trust real calendar data, never an HTML error page.
      if (body.trimLeft().startsWith('BEGIN:VCALENDAR')) {
        final now = DateTime.now();
        await prefs.setString('ics', body);
        await prefs.setString('ics_time', now.toIso8601String());
        await prefs.setString('ics_src', source);
        return TimetableResult(
          lessons: parseIcs(body),
          fetchedAt: now,
          fromCache: false,
        );
      }
      problem = t('errNotCalendar');
    } else {
      problem = '${t('errHttp')} ${res.statusCode}.';
    }
  } catch (_) {
    problem = t('errReach');
  }

  final cached = prefs.getString('ics');
  if (cached == null || prefs.getString('ics_src') != source) {
    throw Exception('$problem\n${t('errNothingSaved')}');
  }
  final savedAt =
      DateTime.tryParse(prefs.getString('ics_time') ?? '') ?? DateTime.now();
  return TimetableResult(
    lessons: parseIcs(cached),
    fetchedAt: savedAt,
    fromCache: true,
  );
}

/// Forgets the saved copy (used on log out).
Future<void> clearSavedTimetable() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('ics');
  await prefs.remove('ics_time');
  await prefs.remove('ics_src');
}