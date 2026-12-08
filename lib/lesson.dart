/// One lesson (an ICS VEVENT) in a form the UI can use directly.
class Lesson {
  final String title;
  final String room;
  final String teacher;
  final String description;
  final DateTime start; // already converted to the phone's local time
  final DateTime end;

  const Lesson({
    required this.title,
    required this.room,
    required this.teacher,
    required this.description,
    required this.start,
    required this.end,
  });
}