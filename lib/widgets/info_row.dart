import 'package:flutter/material.dart';

import '../theme.dart';

/// Icon + text, 16 px icon (room, teacher).
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final double iconSize;
  final bool onSurface;
  const InfoRow(this.icon, this.text, {super.key,
      this.iconSize = 16, this.onSurface = false});

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: onSurface ? c.primary : c.onSurfaceVariant),
        const SizedBox(width: Sp.xs + 2),
        Flexible(
          child: Text(
            text,
            style: T.bodyMd.copyWith(
              color: onSurface ? c.onSurface : c.onSurfaceVariant,
              fontSize: iconSize > 16 ? 15 : 14,
            ),
          ),
        ),
      ],
    );
  }
}
