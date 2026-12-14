import 'package:flutter/material.dart';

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
          border: const OutlineInputBorder(),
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
        leading: Icon(
          entry.type == 'Important date' ? Icons.event : Icons.description,
          color: color,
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
            color: color,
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
  const DeleteScreen({super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(message, style: const TextStyle(fontSize: 18)),
          Container(
            margin: const EdgeInsets.only(top: 24),
            child: ElevatedButton(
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
