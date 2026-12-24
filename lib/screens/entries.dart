import '../widgets/notebook_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../data/notebook_data.dart';
import '../models/course.dart';
import '../models/notebook_entry.dart';
import '../widgets/notebook_widgets.dart';
import 'add_courses.dart';
import 'add_entry.dart';
import 'archive.dart';

class EntriesScreen extends StatefulWidget {
  final NotebookData data;
  final Course? course;
  final bool datesOnly;
  final bool bookmarksOnly;
  const EntriesScreen({
    super.key,
    required this.data,
    this.course,
    this.datesOnly = false,
    this.bookmarksOnly = false,
  });

  @override
  State<EntriesScreen> createState() => _EntriesScreenState();
}

class _EntriesScreenState extends State<EntriesScreen> {
  String query = '';
  String typeFilter = 'All types';
  bool onlyBookmarks = false;

  List<NotebookEntry> visibleEntries() {
    final List<NotebookEntry> result = [];
    for (final entry in widget.data.entries) {
      if (widget.course != null && entry.courseId != widget.course!.id)
        continue;
      if (widget.datesOnly && entry.eventDate == null) continue;
      if ((widget.bookmarksOnly || onlyBookmarks) && !entry.isBookmarked)
        continue;
      if (typeFilter != 'All types' && entry.type != typeFilter) continue;
      final text = query.trim().toLowerCase();
      if (!entry.title.toLowerCase().contains(text) &&
          !entry.content.toLowerCase().contains(text)) continue;
      result.add(entry);
    }
    if (widget.datesOnly) {
      result.sort((a, b) => a.eventDate!.compareTo(b.eventDate!));
    } else {
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return result;
  }

  Future<void> toggle(NotebookEntry entry) async {
    if (await runRequest(context, () => widget.data.toggle(entry)) && mounted)
      setState(() {});
  }

  Future<void> openEntry(NotebookEntry entry) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) =>
            EntryDetailsScreen(data: widget.data, entry: entry),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> addEntry() async {
    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (context) =>
            EntryFormScreen(data: widget.data, course: widget.course!),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> editCourse() async {
    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (context) =>
            CourseFormScreen(data: widget.data, course: widget.course),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> deleteCourse() async {
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (context) => DeleteScreen(
          data: widget.data,
          title: 'Delete course',
          message: 'Delete "${widget.course!.name}" and all its entries?',
        ),
      ),
    );
    if (!mounted) return;
    if (confirmed == true) {
      if (!await runRequest(
              context, () => widget.data.deleteCourse(widget.course!.id)) ||
          !mounted) return;
      Navigator.pop(context);
    }
  }

  Future<void> changeType() async {
    final selected = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
          builder: (context) => EntryTypeScreen(widget.data)),
    );
    if (!mounted) return;
    if (selected != null) setState(() => typeFilter = selected);
  }

  @override
  Widget build(BuildContext context) {
    final entries = visibleEntries();
    final course = widget.course;
    final title = course != null
        ? course.name
        : widget.datesOnly
            ? 'Important Dates'
            : 'Bookmarks';
    return Scaffold(
      drawer: NotebookDrawer(widget.data,
          datesOnly: course == null ? widget.datesOnly : null),
      appBar: AppBar(
        leadingWidth: 96,
        leading: const Row(children: [BackButton(), DrawerButton()]),
        title: Text(title),
        actions: [
          if (course != null)
            IconButton(
              tooltip: 'Edit course',
              onPressed: editCourse,
              icon: const Icon(Icons.edit),
            ),
          if (course != null)
            IconButton(
              tooltip: 'Delete course',
              onPressed: deleteCourse,
              icon: const Icon(Icons.delete),
            ),
        ],
      ),
      body: Column(
        children: [
          if (course != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: courseColors[course.colorIndex].withValues(alpha: .14),
              child: Text(
                '${course.code} | ${course.instructor}${course.description.isEmpty ? '' : '\n${course.description}'}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: const InputDecoration(
                labelText: 'Search title or content',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: changeType,
                    child: Text('Type: $typeFilter'),
                  ),
                ),
                if (!widget.bookmarksOnly)
                  IconButton(
                    tooltip: onlyBookmarks
                        ? 'Show all entries'
                        : 'Show bookmarks only',
                    icon: Icon(
                      onlyBookmarks ? Icons.bookmark : Icons.bookmark_border,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: () =>
                        setState(() => onlyBookmarks = !onlyBookmarks),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            child: Text(
              '${entries.length} entries${widget.datesOnly ? ' | Earliest date first' : ''}',
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? const EmptyMessage(
                    message:
                        'No entries to display. Add an entry or change your search and filters.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final owner = widget.data.courseById(entry.courseId);
                      return EntryCard(
                        entry: entry,
                        courseName: owner.name,
                        color: courseColors[owner.colorIndex],
                        onOpen: () => openEntry(entry),
                        onBookmark: () => toggle(entry),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: course == null
          ? null
          : FloatingActionButton(
              onPressed: addEntry,
              tooltip: 'Add entry',
              child: const Icon(Icons.add),
            ),
    );
  }
}

class EntryTypeScreen extends StatelessWidget {
  final NotebookData data;
  const EntryTypeScreen(this.data, {super.key});

  @override
  Widget build(BuildContext context) {
    final types = [
      'All types',
      'Lecture note',
      'Important date',
      'Announcement',
      'Resource',
      'General note',
    ];
    return Scaffold(
      drawer: NotebookDrawer(data),
      appBar: AppBar(
          leadingWidth: 96,
          leading: const Row(children: [BackButton(), DrawerButton()]),
          title: const Text('Filter by type')),
      body: ListView.builder(
        itemCount: types.length,
        itemBuilder: (context, index) => ListTile(
          title: Text(types[index]),
          onTap: () => Navigator.pop(context, types[index]),
        ),
      ),
    );
  }
}
