import 'package:flutter/material.dart';

import '../strings.dart';
import '../theme.dart';
import '../theme_mode.dart';

/// The overflow menu shared by the home screen and the login prompt.
class OverflowMenu extends StatelessWidget {
  final bool loggedIn;
  final VoidCallback onLogin;
  final VoidCallback onManual;
  final VoidCallback onLogout;
  const OverflowMenu({
    super.key,
    required this.loggedIn,
    required this.onLogin,
    required this.onManual,
    required this.onLogout,
  });

  PopupMenuItem<String> _item(
      BuildContext context,
      String value,
      IconData icon,
      String label, {
        Color? color,
        Color? iconColor,
      }) {
    final c = context.cs;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor ?? color ?? c.primary),
          const SizedBox(width: Sp.md),
          Text(label, style: T.bodyMd.copyWith(color: color ?? c.onSurface)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return PopupMenuButton<String>(
      tooltip: t('accountOptions'),
      offset: const Offset(0, 44),
      position: PopupMenuPosition.under,
      onSelected: (v) {
        switch (v) {
          case 'login':
            onLogin();
          case 'manual':
            onManual();
          case 'dark':
            toggleDarkMode(context);
          case 'lang':
            setLanguage(appLang.value == 'en' ? 'fr' : 'en');
          case 'logout':
            onLogout();
        }
      },
      itemBuilder: (_) => [
        if (loggedIn) _item(context, 'login', Icons.login, t('logInAgain')),
        _item(context, 'manual', Icons.link, t('enterCode')),
        _item(context, 'dark', Icons.dark_mode_outlined, t('darkMode')),
        _item(context, 'lang', Icons.translate, t('otherLanguage')),
        if (loggedIn)
          _item(context, 'logout', Icons.logout, t('logOut'), color: c.error),
      ],
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.more_vert, size: 18, color: c.onSurface),
      ),
    );
  }
}
