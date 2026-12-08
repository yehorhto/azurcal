import 'lesson.dart';

// Page numbers of the day / week pager are counted from this Monday.
final _epoch = DateTime(2020, 1, 6);
const kDayCount = 7300; // about 20 years
const kWeekCount = 1040;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - 1));
int dayIndex(DateTime d) => DateTime.utc(d.year, d.month, d.day)
    .difference(DateTime.utc(_epoch.year, _epoch.month, _epoch.day))
    .inDays;
DateTime dayFromIndex(int i) =>
    DateTime(_epoch.year, _epoch.month, _epoch.day + i);
int weekIndex(DateTime d) => dayIndex(mondayOf(d)) ~/ 7;
DateTime weekFromIndex(int i) => dayFromIndex(i * 7);


String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

Map<DateTime, List<Lesson>> groupByDay(List<Lesson> lessons) {
  final map = <DateTime, List<Lesson>>{};
  for (final l in lessons) {
    map.putIfAbsent(dateOnly(l.start), () => []).add(l);
  }
  return map;
}

String formatDuration(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}min';
  if (m == 0) return '${h}h';
  return '${h}h${m.toString().padLeft(2, '0')}';
}
