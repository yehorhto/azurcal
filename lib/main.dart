import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'home_page.dart';
import 'strings.dart';
import 'subject_colors.dart';
import 'theme.dart';
import 'theme_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  await initializeDateFormatting('en_US');
  await loadLanguage();
  await loadColorOverrides();
  await loadThemeMode();
  runApp(const TimetableApp());
}

class TimetableApp extends StatelessWidget {
  const TimetableApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([themeMode, appLang]),
      builder: (_, __) => MaterialApp(
        title: 'AzurCal',
        debugShowCheckedModeBanner: false,
        theme: azurTheme(Brightness.light),
        darkTheme: azurTheme(Brightness.dark),
        themeMode: themeMode.value,
        locale: Locale(appLang.value),
        supportedLocales: const [Locale('fr'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomePage(),
      ),
    );
  }
}
