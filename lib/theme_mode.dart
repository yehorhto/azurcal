import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---- app ------------------------------------------------------------------

const themeKey = 'theme_mode'; // 'light' | 'dark'; missing = follow the phone

final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);

/// Reads the saved theme choice at start-up.
Future<void> loadThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  switch (prefs.getString(themeKey)) {
    case 'dark':
      themeMode.value = ThemeMode.dark;
    case 'light':
      themeMode.value = ThemeMode.light;
  }
}

Future<void> toggleDarkMode(BuildContext context) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  themeMode.value = isDark ? ThemeMode.light : ThemeMode.dark;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(themeKey, isDark ? 'light' : 'dark');
}

