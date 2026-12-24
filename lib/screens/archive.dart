import '../widgets/notebook_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../data/notebook_data.dart';
import '../models/notebook_entry.dart';
import '../widgets/notebook_widgets.dart';
import 'add_entry.dart';

class EntryDetailsScreen extends StatefulWidget {
  final NotebookData data;
  final NotebookEntry entry;
  const EntryDetailsScreen({
    super.key,
    required this.data,
    required this.entry,
  });

  @override
  State<EntryDetailsScreen> createState() => _EntryDetailsScreenState();
}

class _EntryDetailsScreenState extends State<EntryDetailsScreen> {
  Future<void> toggle(NotebookEntry entry) async {
    if (await runRequest(context, () => widget.data.toggle(entry)) && mounted)
      setState(() {});
  }

  Future<void> editEntry() async {
    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (context) => EntryFormScreen(
          data: widget.data,
          course: widget.data.courseById(widget.entry.courseId),
          entry: widget.entry,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> deleteEntry() async {
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (context) => DeleteScreen(
          data: widget.data,
          title: 'Delete entry',
          message: 'Delete "${widget.entry.title}"?',
        ),
      ),
    );
    if (!mounted) return;
    if (confirmed == true) {
      if (!await runRequest(
              context, () => widget.data.deleteEntry(widget.entry.id)) ||
          !mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final course = widget.data.courseById(entry.courseId);
    return Scaffold(
      drawer: NotebookDrawer(widget.data),
      appBar: AppBar(
        leadingWidth: 96,
        leading: const Row(children: [BackButton(), DrawerButton()]),
        title: const Text('Entry Details'),
        actions: [
          IconButton(
            tooltip: 'Edit entry',
            onPressed: editEntry,
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            tooltip: 'Delete entry',
            onPressed: deleteEntry,
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            course.name,
            style: TextStyle(
              color: accent(context, courseColors[course.colorIndex]),
              fontSize: 17,
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              entry.title,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
          ),
          Text(entry.type),
          Text('Created: ${formatDate(entry.createdAt)}'),
          if (entry.eventDate != null)
            Text(
              'Event date: ${formatDate(entry.eventDate!)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          Row(
            children: [
              IconButton(
                tooltip: entry.isBookmarked ? 'Remove bookmark' : 'Bookmark',
                icon: Icon(
                  entry.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: courseColors[course.colorIndex],
                ),
                onPressed: () => toggle(entry),
              ),
              Text(entry.isBookmarked ? 'Bookmarked' : 'Add to bookmarks'),
            ],
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              entry.content,
              style: const TextStyle(fontSize: 17, height: 1.5),
            ),
          ),
          if (entry.attachmentPath != null)
            Attachment(widget.data, entry.attachmentPath!),
        ],
      ),
    );
  }
}
