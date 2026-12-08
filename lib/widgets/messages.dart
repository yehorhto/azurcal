import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../strings.dart';
import '../theme.dart';

class EmptyDay extends StatelessWidget {
  const EmptyDay({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final a = context.az;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.page),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Sp.section, horizontal: Sp.xl),
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Rd.lg),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: a.cmBg, shape: BoxShape.circle),
              child: Icon(Icons.wb_sunny_outlined, size: 32, color: a.cmText),
            ),
            const SizedBox(height: Sp.lg),
            Text(t('noLessonsScheduled'),
                textAlign: TextAlign.center,
                style: T.headlineMd.copyWith(color: c.onSurface)),
            const SizedBox(height: Sp.xs),
            Text(t('enjoy'),
                textAlign: TextAlign.center,
                style: T.bodyMd.copyWith(color: c.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  final DateTime savedAt;
  const OfflineBanner({super.key, required this.savedAt});

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final when = DateFormat('d MMM, HH:mm', kLocale).format(savedAt);
    return Container(
      margin: const EdgeInsets.fromLTRB(Sp.page, Sp.xs, Sp.page, Sp.sm),
      padding: const EdgeInsets.symmetric(horizontal: Sp.lg, vertical: Sp.md),
      decoration: BoxDecoration(
        color: c.tertiaryContainer,
        borderRadius: BorderRadius.circular(Rd.base),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, size: 18, color: c.onTertiaryContainer),
          const SizedBox(width: Sp.md),
          Expanded(
            child: Text(
              offlineMessage(when),
              style: T.bodySm.copyWith(color: c.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// Centred card: onboarding prompt and error / empty states.
class MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final List<Widget> actions;
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final a = context.az;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Sp.page, 0, Sp.page, Sp.section),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Sp.xl),
          decoration: BoxDecoration(
            color: c.surfaceContainerLow,
            borderRadius: BorderRadius.circular(Rd.xl),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: a.cmBg,
                  borderRadius: BorderRadius.circular(Rd.lg),
                ),
                child: Icon(icon, size: 32, color: a.cmText),
              ),
              const SizedBox(height: Sp.lg),
              Text(title,
                  textAlign: TextAlign.center,
                  style: T.headlineLg.copyWith(color: c.onSurface)),
              const SizedBox(height: Sp.sm),
              Text(text,
                  textAlign: TextAlign.center,
                  style: T.bodyMd.copyWith(color: c.onSurfaceVariant)),
              const SizedBox(height: Sp.xl),
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(height: Sp.sm),
                actions[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
