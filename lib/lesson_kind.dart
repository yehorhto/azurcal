import 'package:flutter/material.dart';

import 'theme.dart';

// ---- lesson types ---------------------------------------------------------

/// Label of a lesson, read from its title ("TD - R302 ..."), and the title
/// without that prefix.
class LessonKind {
  final String label; // CM, TD, TP, Exam or ''
  final String title;
  const LessonKind(this.label, this.title);

  /// Chip colours from the design system.
  (Color, Color) colors(BuildContext context) {
    final c = context.cs;
    final a = context.az;
    switch (label) {
      case 'CM':
        return (a.cmBg, a.cmText);
      case 'TD':
        return (a.tdBg, a.tdText);
      case 'TP':
        return (c.tertiaryContainer, c.onTertiaryContainer);
      case 'Exam':
        return (c.errorContainer, c.onErrorContainer);
      default:
        return (c.surfaceContainerHigh, c.onSurfaceVariant);
    }
  }
}

LessonKind kindOf(String raw) {
  var title = raw.trim();
  var head = '';
  final i = title.indexOf(' - ');
  if (i > 0 && i <= 6) {
    head = title.substring(0, i).trim().toUpperCase();
    title = title.substring(i + 3).trim();
  }
  final upper = raw.toUpperCase();
  if (head == 'CM' || head == 'TD' || head == 'TP') return LessonKind(head, title);
  if (head == 'DS' || upper.contains('EXAM') || upper.contains('CONTR')) {
    return LessonKind('Exam', title);
  }
  return LessonKind(head, title);
}
