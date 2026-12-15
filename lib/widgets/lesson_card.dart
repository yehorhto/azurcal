import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../date_helpers.dart';
import '../lesson.dart';
import '../lesson_kind.dart';
import '../strings.dart';
import '../subject_colors.dart';
import '../theme.dart';
import 'info_row.dart';
import 'lesson_details_sheet.dart';

/// Lessons of a day with the free time between them: a lunch break when the
/// gap covers the middle of the day, "No class" otherwise.
List<Widget> lessonRows(List<Lesson> lessons, DateTime now) {
  final rows = <Widget>[];
  DateTime? lastEnd;
  for (final l in lessons) {
    if (lastEnd != null) {
      final gap = l.start.difference(lastEnd).inMinutes;
      if (gap >= 20) {
        final noon = DateTime(lastEnd.year, lastEnd.month, lastEnd.day, 12);
        final two = DateTime(lastEnd.year, lastEnd.month, lastEnd.day, 14);
        final from = lastEnd.isAfter(noon) ? lastEnd : noon;
        final to = l.start.isBefore(two) ? l.start : two;
        final lunch = to.difference(from).inMinutes >= 30;
        rows.add(BreakRow(
          lunch: lunch,
          from: lastEnd,
          to: l.start,
        ));
      }
    }
    rows.add(LessonCard(lesson: l, now: now));
    if (lastEnd == null || l.end.isAfter(lastEnd)) lastEnd = l.end;
  }
  return rows;
}

const double _timeColumn = 54;

Widget _oneLine(String text, TextStyle style) => SizedBox(
      width: _timeColumn,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(text, maxLines: 1, softWrap: false, style: style),
      ),
    );

/// Start time at the top edge of the card, end time at the bottom edge.
class TimeColumn extends StatelessWidget {
  final DateTime start;
  final DateTime end;
  const TimeColumn({super.key, required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final f = DateFormat('HH:mm');
    return SizedBox(
      width: _timeColumn,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Sp.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // One line always: on phones with big text or a wider font the
            // time shrinks a little instead of breaking ("08:0 / 0").
            _oneLine(
              f.format(start),
              T.monoMd.copyWith(
                color: c.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            _oneLine(
              f.format(end),
              T.monoMd.copyWith(
                color: c.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BreakRow extends StatelessWidget {
  final bool lunch;
  final DateTime from;
  final DateTime to;
  const BreakRow({super.key, required this.lunch, required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final minutes = to.difference(from).inMinutes;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.page, 0, Sp.page, Sp.md),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TimeColumn(start: from, end: to),
            const SizedBox(width: Sp.md),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: Sp.lg, vertical: Sp.md + 2),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(Rd.md),
                  border: Border.all(color: c.outlineVariant.withAlpha(120)),
                ),
                child: Row(
                  children: [
                    Icon(
                      lunch ? Icons.restaurant : Icons.weekend_outlined,
                      size: 20,
                      color: c.onSurfaceVariant,
                    ),
                    const SizedBox(width: Sp.md),
                    Expanded(
                      child: Text(
                        lunch ? t('lunchBreak') : t('noClass'),
                        style: T.labelLg.copyWith(color: c.onSurface),
                      ),
                    ),
                    Text(
                      formatDuration(minutes),
                      style: T.monoSm.copyWith(color: c.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LessonCard extends StatelessWidget {
  final Lesson lesson;
  final DateTime now;
  const LessonCard({super.key, required this.lesson, required this.now});

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final kind = kindOf(lesson.title);
    final (chipBg, chipFg) = kind.colors(context);
    final accent = subjectColor(lesson.title);

    final isNow = !now.isBefore(lesson.start) && now.isBefore(lesson.end);
    final isPast =
        !isNow && lesson.end.isBefore(now) && sameDay(lesson.start, now);
    final total = lesson.end.difference(lesson.start).inMinutes;
    final progress = isNow && total > 0
        ? (now.difference(lesson.start).inMinutes / total)
        .clamp(0.0, 1.0)
        .toDouble()
        : 0.0;
    final roomBg = Color.alphaBlend(
      accent.withAlpha(c.brightness == Brightness.dark ? 70 : 38),
      c.surfaceContainerLowest,
    );

    return Opacity(
      opacity: isPast ? 0.6 : 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.page, 0, Sp.page, Sp.md),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Start time at the top of the card, end time at the bottom.
              TimeColumn(start: lesson.start, end: lesson.end),
              const SizedBox(width: Sp.md),
              Expanded(
                child: Material(
                  color:
                  isNow ? c.surfaceContainerLowest : c.surfaceContainerLow,
                  elevation: isNow ? 1 : 0,
                  shadowColor: Colors.black.withAlpha(60),
                  surfaceTintColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Rd.md),
                    side: isNow ? BorderSide(color: c.primary) : BorderSide.none,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => showLessonDetails(context, lesson),
                    child: Padding(
                      padding: const EdgeInsets.all(Sp.md + 2),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Colour of the subject.
                            Container(
                              width: 5,
                              decoration: BoxDecoration(
                                color: accent,
                                borderRadius: BorderRadius.circular(Rd.full),
                              ),
                            ),
                            const SizedBox(width: Sp.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          kind.title,
                                          style: T.titleMd
                                              .copyWith(color: c.onSurface),
                                        ),
                                      ),
                                      if (isNow) ...[
                                        const SizedBox(width: Sp.sm),
                                        Chip2(t('now'),
                                            background: c.primary,
                                            foreground: c.onPrimary),
                                      ],
                                      if (kind.label.isNotEmpty) ...[
                                        const SizedBox(width: Sp.xs + 2),
                                        Chip2(kind.label,
                                            background: chipBg,
                                            foreground: chipFg),
                                      ],
                                    ],
                                  ),
                                  if (lesson.room.isNotEmpty) ...[
                                    const SizedBox(height: Sp.sm),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: Sp.sm + 2, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: roomBg,
                                        borderRadius:
                                        BorderRadius.circular(Rd.sm),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.location_on_outlined,
                                              size: 16, color: c.onSurface),
                                          const SizedBox(width: Sp.xs),
                                          Flexible(
                                            child: Text(
                                              lesson.room,
                                              style: T.labelLg.copyWith(
                                                  color: c.onSurface),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: Sp.sm),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: lesson.teacher.isNotEmpty
                                            ? InfoRow(Icons.person_outline,
                                            lesson.teacher)
                                            : const SizedBox.shrink(),
                                      ),
                                      Text(
                                        formatDuration(total),
                                        style: T.monoSm.copyWith(
                                            color: c.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                  if (isNow) ...[
                                    const SizedBox(height: Sp.md),
                                    ClipRRect(
                                      borderRadius:
                                      BorderRadius.circular(Rd.full),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 6,
                                        color: c.primary,
                                        backgroundColor:
                                        c.surfaceContainerHigh,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
