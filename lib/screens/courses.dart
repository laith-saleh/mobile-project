import '../widgets/notebook_drawer.dart';
import '../appearance.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/notebook_data.dart';
import '../models/course.dart';
import '../widgets/notebook_widgets.dart';
import 'add_courses.dart';
import 'entries.dart';

class CoursesScreen extends StatefulWidget {
  final NotebookData? guest;
  const CoursesScreen({super.key, this.guest});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  late final data = widget.guest ?? NotebookData(Supabase.instance.client);
  late Future<void> loading = data.load();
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
    return FutureBuilder<void>(
        future: loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done)
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          if (snapshot.hasError)
            return Scaffold(
                appBar: AppBar(
                    actions: const [ThemeMenu()],
                    title: const Text('My Courses')),
                body: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text(
                      'Could not load notebooks. Check connection and setup.'),
                  ElevatedButton(
                      onPressed: () => setState(() => loading = data.load()),
                      child: const Text('Retry')),
                  TextButton(
                      onPressed: () => showProfile(context, data),
                      child: const Text('Profile and logout'))
                ])));
          final query = search.text.trim().toLowerCase();
          final courses = data.courses
              .where((c) => '${c.name} ${c.code} ${c.instructor}'
                  .toLowerCase()
                  .contains(query))
              .toList();
          final counts = <int, int>{};
          for (final entry in data.entries) {
            counts.update(entry.courseId, (n) => n + 1, ifAbsent: () => 1);
          }
          final scheme = Theme.of(context).colorScheme;
          return Scaffold(
            appBar: AppBar(
                actions: const [ThemeMenu()], title: const Text('My Courses')),
            drawer: NotebookDrawer(data),
            body: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ListView.builder(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 104),
                      itemCount: courses.isEmpty ? 2 : courses.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0)
                          return Column(children: [
                            Container(
                                width: double.infinity,
                                margin:
                                    const EdgeInsets.fromLTRB(12, 0, 12, 16),
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    color: scheme.primaryContainer),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          data.isGuest
                                              ? 'Welcome, ${data.guestName} (Guest)'
                                              : 'Study overview',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                  color:
                                                      scheme.onPrimaryContainer,
                                                  fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(
                                          '${data.courses.length} ${data.courses.length == 1 ? "course" : "courses"}   •   ${data.entries.length} ${data.entries.length == 1 ? "entry" : "entries"}',
                                          style: TextStyle(
                                              color:
                                                  scheme.onPrimaryContainer)),
                                      const SizedBox(height: 14),
                                      Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            FilledButton.icon(
                                                onPressed: () =>
                                                    openCollection(false),
                                                icon: const Icon(
                                                    Icons.bookmark_border),
                                                label: const Text('Bookmarks')),
                                            FilledButton.icon(
                                                onPressed: () =>
                                                    openCollection(true),
                                                icon: const Icon(Icons.event),
                                                label: const Text(
                                                    'Important dates')),
                                          ])
                                    ])),
                            if (data.courses.isNotEmpty)
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 0, 12, 10),
                                  child: TextField(
                                      controller: search,
                                      onChanged: (_) => setState(() {}),
                                      decoration: InputDecoration(
                                          hintText:
                                              'Course, code or instructor',
                                          prefixIcon: const Icon(Icons.search),
                                          suffixIcon: search.text.isEmpty
                                              ? null
                                              : IconButton(
                                                  tooltip: 'Clear search',
                                                  icon: const Icon(Icons.close),
                                                  onPressed: () =>
                                                      setState(search.clear)))))
                          ]);
                        if (courses.isEmpty)
                          return EmptyMessage(
                              message: data.courses.isEmpty
                                  ? 'Tap Add course to create your first notebook.'
                                  : 'No matching courses. Try another name or code.');
                        final course = courses[index - 1];
                        final count = counts[course.id] ?? 0;
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: NotebookIcon(
                                courseColors[course.colorIndex],
                                Icons.menu_book_rounded),
                            title: Text(
                              course.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${course.code} | ${course.instructor}\n$count ${count == 1 ? "entry" : "entries"}',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => openCourse(course),
                          ),
                        );
                      },
                    ))),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: addCourse,
              label: const Text('Add course'),
              icon: const Icon(Icons.add),
            ),
          );
        });
  }
}
