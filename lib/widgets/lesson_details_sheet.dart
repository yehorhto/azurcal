import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../date_helpers.dart';
import '../lesson.dart';
import '../lesson_kind.dart';
import '../strings.dart';
import '../subject_colors.dart';
import '../theme.dart';
import 'info_row.dart';

/// Lets the user choose the colour of a subject.
class ColorPicker extends StatefulWidget {
  final String title;
  const ColorPicker({super.key, required this.title});

  @override
  State<ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<ColorPicker> {
  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final current = subjectColor(widget.title);
    final overridden = colorOverrides.containsKey(subjectKey(widget.title));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(t('subjectColor'),
                  style: T.labelLg.copyWith(color: c.onSurface)),
            ),
            if (overridden)
              TextButton(
                onPressed: () {
                  setColorOverride(widget.title, null);
                  setState(() {});
                },
                child: Text(t('resetColor'),
                    style: T.bodySm.copyWith(color: c.primary)),
              ),
          ],
        ),
        const SizedBox(height: Sp.sm),
        Wrap(
          spacing: Sp.md,
          runSpacing: Sp.md,
          children: [
            for (var i = 0; i < subjectPalette.length; i++)
              GestureDetector(
                onTap: () {
                  setColorOverride(widget.title, i);
                  setState(() {});
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: subjectPalette[i],
                    shape: BoxShape.circle,
                    border: subjectPalette[i] == current
                        ? Border.all(color: c.onSurface, width: 2.5)
                        : null,
                  ),
                  child: subjectPalette[i] == current
                      ? Icon(
                    Icons.check,
                    size: 18,
                    color: ThemeData.estimateBrightnessForColor(
                        subjectPalette[i]) ==
                        Brightness.light
                        ? Colors.black87
                        : Colors.white,
                  )
                      : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Bottom sheet with the details of one lesson.
void showLessonDetails(BuildContext context, Lesson lesson) {
  final kind = kindOf(lesson.title);
  final time = DateFormat('HH:mm');
  final date = cap(DateFormat('EEEE d MMMM', kLocale).format(lesson.start));
  final now = DateTime.now();
  final isNow = !now.isBefore(lesson.start) && now.isBefore(lesson.end);
  final total = lesson.end.difference(lesson.start).inMinutes;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) {
      final c = ctx.cs;
      final (chipBg, chipFg) = kind.colors(ctx);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Sp.page, 0, Sp.page, Sp.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: Sp.xs + 2,
                        children: [
                          if (isNow)
                            Chip2(t('now'),
                                background: c.primary, foreground: c.onPrimary),
                          if (kind.label.isNotEmpty)
                            Chip2(kind.label,
                                background: chipBg, foreground: chipFg),
                        ],
                      ),
                      const SizedBox(height: Sp.sm),
                      Text(kind.title,
                          style: T.headlineLg.copyWith(color: c.onSurface)),
                    ],
                  ),
                ),
                const SizedBox(width: Sp.md),
                CircleButton(
                  icon: Icons.close,
                  tooltip: t('closeDetails'),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: Sp.lg),
            InfoRow(
              Icons.schedule,
              '$date · ${time.format(lesson.start)} – ${time.format(lesson.end)} '
                  '(${formatDuration(total)})',
              iconSize: 18,
              onSurface: true,
            ),
            if (lesson.room.isNotEmpty || lesson.teacher.isNotEmpty) ...[
              const SizedBox(height: Sp.xs + 2),
              Wrap(
                spacing: Sp.lg,
                runSpacing: Sp.xs + 2,
                children: [
                  if (lesson.room.isNotEmpty)
                    InfoRow(Icons.location_on_outlined, lesson.room,
                        iconSize: 18, onSurface: true),
                  if (lesson.teacher.isNotEmpty)
                    InfoRow(Icons.person_outline, lesson.teacher,
                        iconSize: 18, onSurface: true),
                ],
              ),
            ],
            if (lesson.description.trim().isNotEmpty) ...[
              const SizedBox(height: Sp.xl),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Sp.lg),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(Rd.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('courseDetails'),
                        style: T.labelLg.copyWith(color: c.onSurface)),
                    const SizedBox(height: Sp.md),
                    Text(
                      lesson.description.trim(),
                      style: T.bodyMd.copyWith(color: c.onSurface),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: Sp.xl),
            ColorPicker(title: lesson.title),
            const SizedBox(height: Sp.xl),
            PrimaryButton(
              label: t('backToSchedule'),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      );
    },
  );
}
