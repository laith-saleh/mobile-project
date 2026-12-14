import '../models/course.dart';
import '../models/notebook_entry.dart';

class NotebookData {
  int nextCourseId = 4;
  int nextEntryId = 7;

  final List<Course> courses = [
    Course(
      id: 1,
      name: 'Mobile Development',
      code: 'MOB101',
      instructor: 'Dr. Ahmad',
      description: 'Flutter and Dart course notebook.',
    ),
    Course(
      id: 2,
      name: 'Object Oriented Programming',
      code: 'OOP201',
      instructor: 'Dr. Sara',
      description: 'Classes, objects and inheritance.',
      colorIndex: 1,
    ),
    Course(
      id: 3,
      name: 'Database Systems',
      code: 'DB202',
      instructor: 'Dr. Omar',
      description: 'Database design and SQL.',
      colorIndex: 2,
    ),
  ];

  final List<NotebookEntry> entries = [
    NotebookEntry(
      id: 1,
      courseId: 1,
      title: 'Stateful widgets',
      content:
          'A StatefulWidget stores changing data in a State object. Call setState when the data changes so Flutter rebuilds the interface.',
      type: 'Lecture note',
      createdAt: DateTime(2026, 12, 8),
      isBookmarked: true,
      attachmentPath: 'assets/sample_note.png',
    ),
    NotebookEntry(
      id: 2,
      courseId: 1,
      title: 'Phase 1 submission',
      content:
          'Sample date: prepare the Flutter screens and local data for the demonstration.',
      type: 'Important date',
      createdAt: DateTime(2026, 12, 9),
      eventDate: DateTime(2026, 12, 20),
    ),
    NotebookEntry(
      id: 3,
      courseId: 2,
      title: 'Project discussion',
      content: 'Sample date: bring the class diagram to the discussion.',
      type: 'Important date',
      createdAt: DateTime(2026, 12, 9),
      eventDate: DateTime(2026, 12, 15),
    ),
    NotebookEntry(
      id: 4,
      courseId: 1,
      title: 'Online lecture',
      content: 'Sample announcement: the next lecture will be held online.',
      type: 'Announcement',
      createdAt: DateTime(2026, 12, 10),
    ),
    NotebookEntry(
      id: 5,
      courseId: 1,
      title: 'Course slides',
      content:
          'Review the Stateful Widgets and ListView Builder chapters before the lab.',
      type: 'Resource',
      createdAt: DateTime(2026, 12, 10),
      isBookmarked: true,
    ),
    NotebookEntry(
      id: 6,
      courseId: 3,
      title: 'Question for the instructor',
      content: 'Ask for another example of a one-to-many relationship.',
      type: 'General note',
      createdAt: DateTime(2026, 12, 10),
    ),
  ];

  Course courseById(int id) {
    for (final course in courses) {
      if (course.id == id) return course;
    }
    throw StateError('Course not found');
  }

  void addCourse(Course course) {
    courses.add(course);
    nextCourseId++;
  }

  void deleteCourse(int id) {
    entries.removeWhere((entry) => entry.courseId == id);
    courses.removeWhere((course) => course.id == id);
  }

  void addEntry(NotebookEntry entry) {
    entries.add(entry);
    nextEntryId++;
  }

  void deleteEntry(int id) {
    entries.removeWhere((entry) => entry.id == id);
  }
}

String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
