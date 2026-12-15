import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Current language of the app: 'fr' (default) or 'en'.
final ValueNotifier<String> appLang = ValueNotifier('fr');

const _langKey = 'language';

/// Locale name used for dates ("lundi 14 décembre" / "Monday 14 December").
String get kLocale => appLang.value == 'en' ? 'en_US' : 'fr_FR';

/// Loads the saved language. French stays the default until the user
/// chooses another one; the choice is then kept.
Future<void> loadLanguage() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_langKey);
  if (saved == 'en' || saved == 'fr') appLang.value = saved!;
}

Future<void> setLanguage(String lang) async {
  appLang.value = lang;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_langKey, lang);
}

const _fr = <String, String>{
  'timetable': 'Emploi du temps',
  'day': 'Jour',
  'agenda': 'Agenda',
  'refresh': 'Actualiser',
  'accountOptions': 'Options du compte',
  'logInAgain': 'Se reconnecter',
  'enterCode': 'Saisir un code ou un lien',
  'darkMode': 'Basculer le mode sombre',
  'otherLanguage': 'English',
  'logOut': 'Se déconnecter',
  'selectDate': 'Choisir une date',
  'goToDate': 'Aller à la date',
  'cancel': 'Annuler',
  'close': 'Fermer',
  'connectTitle': 'Connectez votre emploi du temps',
  'connectText': 'Connectez-vous avec votre compte universitaire, puis '
      'générez votre lien de calendrier une seule fois. L’application le '
      'garde et actualise votre emploi du temps toute seule.',
  'logInUniv': 'Se connecter avec le compte universitaire',
  'pasteLink': 'Coller un lien de calendrier',
  'unavailable': 'Emploi du temps indisponible',
  'tryAgain': 'Réessayer',
  'changeCode': 'Changer le code ou le lien',
  'noLessonsFound': 'Aucun cours trouvé',
  'noLessonsFoundText': 'Le calendrier a été téléchargé mais ne contient '
      'aucun cours. Le code n’est peut-être pas celui attendu par l’export.',
  'today': 'AUJOURD’HUI',
  'backToToday': 'Retour à aujourd’hui',
  'nothingPlanned': 'Rien de prévu',
  'lesson': 'cours',
  'lessons': 'cours',
  'free': 'Libre',
  'noLessonsScheduled': 'Aucun cours prévu',
  'enjoy': 'Profitez de votre temps libre.',
  'now': 'EN COURS',
  'lunchBreak': 'Pause déjeuner',
  'noClass': 'Pas de cours',
  'prevWeek': 'Semaine précédente',
  'nextWeek': 'Semaine suivante',
  'viewMode': 'Mode d’affichage',
  'closeDetails': 'Fermer les détails',
  'courseDetails': 'Détails du cours et du groupe',
  'backToSchedule': 'Retour à l’emploi du temps',
  'subjectColor': 'Couleur de la matière',
  'resetColor': 'Couleur automatique',
  'enterAdeTitle': 'Saisir un code ADE ou un lien',
  'calUrlLabel': 'URL du calendrier ou code de ressource',
  'saveSync': 'Enregistrer',
  'univLogin': 'Connexion université',
  'exporting': 'Export en cours…',
  'back': 'Retour',
  'reloadLogin': 'Recharger la page',
  'exportFailed': 'Export automatique impossible. Appuyez sur Export (l’icône '
      'de dossier dans la barre d’outils), puis sur « Generate URL ». '
      'L’application récupère le lien toute seule.',
  'exportingYour': 'Export de votre emploi du temps…',
  'exportingSub': 'Cela ne prend que quelques secondes et ne se fait qu’une '
      'seule fois.',
  'errNotCalendar': 'Le serveur a répondu, mais pas avec un calendrier. Ce '
      'code n’est probablement pas celui attendu par l’export ICS.',
  'errHttp': 'Le serveur a répondu avec le code HTTP',
  'errReach': 'Impossible de joindre le serveur.',
  'errNothingSaved': 'Rien n’est encore enregistré.',
  'errBadLink': 'Saisissez un lien complet (https://…) ou un code.',
  'updateTitle': 'Mise à jour disponible',
  'updateNow': 'Mettre à jour',
  'updateLater': 'Plus tard',
  'updateSkip': 'Ignorer cette version',
  'updateNotes': 'Nouveautés',
};

const _en = <String, String>{
  'timetable': 'Timetable',
  'day': 'Day',
  'agenda': 'Agenda',
  'refresh': 'Refresh',
  'accountOptions': 'Account options',
  'logInAgain': 'Log in again',
  'enterCode': 'Enter code or link',
  'darkMode': 'Toggle dark mode',
  'otherLanguage': 'Français',
  'logOut': 'Log out',
  'selectDate': 'Select date',
  'goToDate': 'Go to date',
  'cancel': 'Cancel',
  'close': 'Close',
  'connectTitle': 'Connect your university schedule',
  'connectText': 'Log in with your university account, then generate your '
      'calendar link once. The app keeps it and refreshes your timetable by '
      'itself.',
  'logInUniv': 'Log in with university account',
  'pasteLink': 'Paste a calendar link instead',
  'unavailable': 'Timetable unavailable',
  'tryAgain': 'Try again',
  'changeCode': 'Change code or link',
  'noLessonsFound': 'No lessons found',
  'noLessonsFoundText': 'The calendar was downloaded but contains no '
      'lessons. The code may not be the one the export expects.',
  'today': 'TODAY',
  'backToToday': 'Back to Today',
  'nothingPlanned': 'Nothing planned',
  'lesson': 'lesson',
  'lessons': 'lessons',
  'free': 'Free',
  'noLessonsScheduled': 'No lessons scheduled',
  'enjoy': 'Enjoy your free time.',
  'now': 'NOW',
  'lunchBreak': 'Lunch break',
  'noClass': 'No class',
  'prevWeek': 'Previous week',
  'nextWeek': 'Next week',
  'viewMode': 'Calendar view mode',
  'closeDetails': 'Close course details',
  'courseDetails': 'Course & Group Details',
  'backToSchedule': 'Back to schedule',
  'subjectColor': 'Subject colour',
  'resetColor': 'Automatic colour',
  'enterAdeTitle': 'Enter ADE code or link',
  'calUrlLabel': 'Calendar URL or resource code',
  'saveSync': 'Save & Sync',
  'univLogin': 'University login',
  'exporting': 'Exporting…',
  'back': 'Back',
  'reloadLogin': 'Reload login page',
  'exportFailed': "Couldn't export automatically. Press Export (the folder "
      'icon in the toolbar), then "Generate URL". The app picks the link up '
      'by itself.',
  'exportingYour': 'Exporting your timetable…',
  'exportingSub': 'This only takes a few seconds and only happens once.',
  'errNotCalendar': 'The server answered, but not with a calendar. This code '
      'is probably not the one the ICS export expects.',
  'errHttp': 'The server answered with HTTP',
  'errReach': "Couldn't reach the server.",
  'errNothingSaved': 'Nothing is saved yet.',
  'errBadLink': 'Enter a full link (https://…) or a code.',
  'updateTitle': 'Update available',
  'updateNow': 'Update',
  'updateLater': 'Later',
  'updateSkip': 'Skip this version',
  'updateNotes': "What's new",
};

/// Text for [key] in the current language.
String t(String key) =>
    (appLang.value == 'en' ? _en : _fr)[key] ?? _en[key] ?? key;

/// "3 cours" / "1 lesson" / "2 lessons".
String countLessons(int n) => '$n ${t(n == 1 ? 'lesson' : 'lessons')}';

/// "La version 1.2.0 est disponible (vous avez la 1.0.0)."
String updateMessage(String latest, String current) => appLang.value == 'en'
    ? 'Version $latest is available (you have $current).'
    : 'La version $latest est disponible (vous avez la $current).';

/// Message shown when the saved copy is used.
String offlineMessage(String when) => appLang.value == 'en'
    ? "Couldn't reach the server. Showing data saved on $when."
    : 'Serveur injoignable. Données enregistrées le $when.';