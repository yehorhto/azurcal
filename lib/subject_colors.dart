import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lesson_kind.dart';

/// The colours ADE uses, so the app can look like the timetable people know.
const subjectPalette = <Color>[
  Color(0xFFFF6666), // salmon red
  Color(0xFFFF3333), // red
  Color(0xFFFF8000), // orange
  Color(0xFFFFFF00), // yellow
  Color(0xFFCCFF66), // lime
  Color(0xFF00FF00), // green
  Color(0xFF999900), // olive
  Color(0xFF66CCFF), // light blue
  Color(0xFF3366FF), // blue
  Color(0xFFCC66FF), // violet
  Color(0xFFFF00FF), // magenta
  Color(0xFFFF6FCF), // pink
  Color(0xFFFF3366), // crimson
  Color(0xFFA8ADB3), // grey
];

/// Colours read from the ADE timetable (screenshots, semester 3), by subject
/// code. Anything not listed gets a stable colour from the palette above, and
/// every subject can be changed by hand.
const _knownSubjectColors = <String, Color>{
  'R301': Color(0xFFFFFF00),
  'R302': Color(0xFF00FF00),
  'R304': Color(0xFFFF00FF),
  'R305': Color(0xFFFF8000),
  'R307': Color(0xFFFF6666),
  'R308': Color(0xFFCCFF66),
  'R309': Color(0xFF66CCFF),
  'R310': Color(0xFFCC66FF),
  'R311': Color(0xFF3366FF),
  'R312': Color(0xFFFF6FCF),
  'R313': Color(0xFF999900),
};

String subjectKey(String title) {
  final code = RegExp(r'[A-Za-z]{1,3}\d{3}[A-Za-z]?').firstMatch(title);
  if (code != null) return code.group(0)!.toUpperCase();
  // No code (for example the SAÉ): CM / TD prefix and group are left out.
  return kindOf(title)
      .title
      .toUpperCase()
      .replaceAll(RegExp(r'\s+G\d+\w*$'), '')
      .trim();
}

/// Colours the user picked by hand: subject key -> palette index.
final Map<String, int> colorOverrides = {};
final ValueNotifier<int> colorTick = ValueNotifier(0);
const _colorsKey = 'subject_colors2'; // palette changed: old choices dropped

Future<void> loadColorOverrides() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_colorsKey);
  if (raw == null) return;
  try {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    map.forEach((k, v) => colorOverrides[k] = (v as num).toInt());
  } catch (_) {}
}

Future<void> setColorOverride(String title, int? index) async {
  final key = subjectKey(title);
  if (index == null) {
    colorOverrides.remove(key);
  } else {
    colorOverrides[key] = index;
  }
  colorTick.value++;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_colorsKey, jsonEncode(colorOverrides));
}

Color subjectColor(String title) {
  final key = subjectKey(title);
  final picked = colorOverrides[key];
  if (picked != null && picked >= 0 && picked < subjectPalette.length) {
    return subjectPalette[picked];
  }
  final known = _knownSubjectColors[key];
  if (known != null) return known;
  if (key.startsWith('SAÉ') || key.startsWith('SAE')) {
    return subjectPalette.last; // grey, like in ADE
  }
  var h = 0;
  for (final u in key.codeUnits) {
    h = (h * 31 + u) & 0x7fffffff;
  }
  return subjectPalette[h % (subjectPalette.length - 1)];
}
