const entryTypes = [
  'Lecture note',
  'Important date',
  'Announcement',
  'Resource',
  'General note',
];

class NotebookEntry {
  final int id;
  final int courseId;
  String title;
  String content;
  String type;
  final DateTime createdAt;
  DateTime? eventDate;
  bool isBookmarked;
  String? attachmentPath;

  NotebookEntry({
    required this.id,
    required this.courseId,
    required this.title,
    required this.content,
    required this.type,
    required this.createdAt,
    this.eventDate,
    this.isBookmarked = false,
    this.attachmentPath,
  });
}
