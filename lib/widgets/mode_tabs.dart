import 'package:flutter/material.dart';

import '../strings.dart';
import '../theme.dart';

/// Pill-shaped Day / Agenda switch.
class ModeTabs extends StatelessWidget {
  final bool agenda;
  final ValueChanged<bool> onChanged;
  const ModeTabs({super.key, required this.agenda, required this.onChanged});

  Widget _tab(BuildContext context, String label, bool selected, bool toAgenda) {
    final c = context.cs;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(toAgenda),
      child: AnimatedContainer(
        duration: Mo.state,
        curve: Mo.stateCurve,
        padding: const EdgeInsets.symmetric(horizontal: Sp.lg, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(Rd.full),
          boxShadow: selected
              ? [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ]
              : null,
        ),
        child: Text(
          label,
          style: T.bodySm.copyWith(
            color: selected ? c.onSurface : c.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return Semantics(
      label: t('viewMode'),
      child: Container(
        padding: const EdgeInsets.all(Sp.xs),
        decoration: BoxDecoration(
          color: c.surfaceContainer,
          borderRadius: BorderRadius.circular(Rd.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _tab(context, t('day'), !agenda, false),
            _tab(context, t('agenda'), agenda, true),
          ],
        ),
      ),
    );
  }
}
