import '../widgets/notebook_drawer.dart';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/notebook_data.dart';
import '../models/notebook_entry.dart';

const courseColors = [
  Colors.indigo,
  Colors.teal,
  Colors.deepOrange,
  Colors.purple,
];
const courseColorNames = ['Indigo', 'Teal', 'Orange', 'Purple'];

class NotebookField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final int maxLines;
  final String? Function(String?)? validator;

  const NotebookField({
    super.key,
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: true,
        ),
      ),
    );
  }
}

String? requiredText(String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required';
  return null;
}

class EmptyMessage extends StatelessWidget {
  final String message;
  const EmptyMessage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17),
        ),
      ),
    );
  }
}

Color accent(BuildContext context, Color color) => HSLColor.fromColor(color)
    .withLightness(
        Theme.of(context).brightness == Brightness.dark ? 0.77 : 0.34)
    .toColor();

class NotebookIcon extends StatelessWidget {
  final Color color;
  final IconData icon;
  const NotebookIcon(this.color, this.icon, {super.key});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: color.withValues(alpha: .15),
          borderRadius: BorderRadius.circular(14)),
      child: Icon(icon, color: accent(context, color)));
}

class EntryCard extends StatelessWidget {
  final NotebookEntry entry;
  final String courseName;
  final Color color;
  final void Function() onOpen;
  final void Function() onBookmark;

  const EntryCard({
    super.key,
    required this.entry,
    required this.courseName,
    required this.color,
    required this.onOpen,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: NotebookIcon(
          color,
          entry.type == 'Important date' ? Icons.event : Icons.description,
        ),
        title: Text(
          entry.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '$courseName\n${entry.type}${entry.eventDate == null ? '' : ' | ${formatDate(entry.eventDate!)}'}\n${entry.content}',
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          tooltip: entry.isBookmarked ? 'Remove bookmark' : 'Bookmark',
          icon: Icon(
            entry.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
            color: accent(context, color),
          ),
          onPressed: onBookmark,
        ),
        onTap: onOpen,
      ),
    );
  }
}

class DeleteScreen extends StatelessWidget {
  final String title;
  final String message;
  final NotebookData data;
  const DeleteScreen(
      {super.key,
      required this.data,
      required this.title,
      required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: NotebookDrawer(data),
      appBar: AppBar(
          leadingWidth: 96,
          leading: const Row(children: [BackButton(), DrawerButton()]),
          title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(message, style: const TextStyle(fontSize: 18)),
          Container(
            margin: const EdgeInsets.only(top: 24),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

Future<bool> runRequest(
    BuildContext context, Future<void> Function() action) async {
  final nav = Navigator.of(context);
  final dialog = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
          canPop: false, child: Center(child: CircularProgressIndicator())));
  nav.push(dialog);
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) {
      final message = e is AuthException
          ? e.message
          : e is FormatException
              ? e.message
              : 'Request failed. Check your connection and try again.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
    return false;
  } finally {
    if (nav.mounted && dialog.isActive) nav.removeRoute(dialog);
  }
}

class Attachment extends StatefulWidget {
  final NotebookData data;
  final String path;
  Attachment(this.data, this.path) : super(key: ValueKey(path));
  @override
  State<Attachment> createState() => _AttachmentState();
}

class _AttachmentState extends State<Attachment> {
  late Future<Uint8List> download = widget.data.download(widget.path);
  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
      future: download,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return TextButton(
              onPressed: () =>
                  setState(() => download = widget.data.download(widget.path)),
              child: const Text('Image unavailable. Retry'));
        if (!snapshot.hasData) return const LinearProgressIndicator();
        return Image.memory(snapshot.data!,
            errorBuilder: (_, a, b) =>
                const Text('Cannot display this image.'));
      });
}
