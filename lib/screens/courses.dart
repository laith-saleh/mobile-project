import 'package:flutter/material.dart';

import '../data/notebook_data.dart';
import '../models/course.dart';
import '../widgets/notebook_widgets.dart';
import 'add_courses.dart';
import 'entries.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final data = NotebookData();

  Future<void> openCourse(Course course) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => EntriesScreen(data: data, course: course),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> addCourse() async {
    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (context) => CourseFormScreen(data: data),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> openCollection(bool datesOnly) async {
    Navigator.pop(context);
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => EntriesScreen(
          data: data,
          datesOnly: datesOnly,
          bookmarksOnly: !datesOnly,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Courses')),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.menu_book, size: 48, color: Colors.indigo),
                  Text(
                    'My Courses Notebook',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text('Your personal course notes'),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('My Courses'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.bookmark),
              title: const Text('Bookmarks'),
              onTap: () => openCollection(false),
            ),
            ListTile(
              leading: const Icon(Icons.event),
              title: const Text('Important Dates'),
              onTap: () => openCollection(true),
            ),
          ],
        ),
      ),
      body: data.courses.isEmpty
          ? const EmptyMessage(
              message: 'No courses yet. Tap + to create your first notebook.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 88),
              itemCount: data.courses.length,
              itemBuilder: (context, index) {
                final course = data.courses[index];
                int count = 0;
                for (final entry in data.entries) {
                  if (entry.courseId == course.id) count++;
                }
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Icon(
                      Icons.menu_book,
                      color: courseColors[course.colorIndex],
                      size: 36,
                    ),
                    title: Text(
                      course.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${course.code} | ${course.instructor}\n$count entries',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openCourse(course),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: addCourse,
        tooltip: 'Add course',
        child: const Icon(Icons.add),
      ),
    );
  }
}
