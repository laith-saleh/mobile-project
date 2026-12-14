import 'package:flutter/material.dart';

import '../data/notebook_data.dart';
import '../models/course.dart';
import '../models/notebook_entry.dart';
import '../widgets/notebook_widgets.dart';

class EntryFormScreen extends StatefulWidget {
  final NotebookData data;
  final Course course;
  final NotebookEntry? entry;
  const EntryFormScreen({
    super.key,
    required this.data,
    required this.course,
    this.entry,
  });

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController();
  final content = TextEditingController();
  final date = TextEditingController();
  String type = entryTypes[0];
  bool isBookmarked = false;
  bool hasImage = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    if (entry != null) {
      title.text = entry.title;
      content.text = entry.content;
      if (entry.eventDate != null)
        date.text = formatDate(entry.eventDate!);
      type = entry.type;
      isBookmarked = entry.isBookmarked;
      hasImage = entry.attachmentPath != null;
    }
  }

  @override
  void dispose() {
    title.dispose();
    content.dispose();
    date.dispose();
    super.dispose();
  }

  String? validateDate(String? value) {
    final text = value == null ? '' : value.trim();
    if (text.isEmpty) {
      if (type == 'Important date') return 'Enter the important date';
      return null;
    }
    final parsedDate = DateTime.tryParse(text);
    if (parsedDate == null || formatDate(parsedDate) != text)
      return 'Enter a valid date as YYYY-MM-DD';
    return null;
  }

  void saveEntry() {
    if (!form.currentState!.validate()) return;
    final dateText = date.text.trim();
    final eventDate = dateText.isEmpty ? null : DateTime.parse(dateText);
    final entry = widget.entry;
    if (entry == null) {
      widget.data.addEntry(
        NotebookEntry(
          id: widget.data.nextEntryId,
          courseId: widget.course.id,
          title: title.text.trim(),
          content: content.text.trim(),
          type: type,
          createdAt: DateTime.now(),
          eventDate: eventDate,
          isBookmarked: isBookmarked,
          attachmentPath: hasImage ? 'assets/sample_note.png' : null,
        ),
      );
    } else {
      entry.title = title.text.trim();
      entry.content = content.text.trim();
      entry.type = type;
      entry.eventDate = eventDate;
      entry.isBookmarked = isBookmarked;
      entry.attachmentPath = hasImage ? 'assets/sample_note.png' : null;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'Add entry' : 'Edit entry'),
      ),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: Text(
                  widget.course.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              NotebookField(
                controller: title,
                label: 'Title',
                validator: requiredText,
              ),
              NotebookField(
                controller: content,
                label: 'Content',
                maxLines: 5,
                validator: requiredText,
              ),
              const Text('Entry type'),
              for (final option in entryTypes)
                Row(
                  children: [
                    Checkbox(
                      value: type == option,
                      onChanged: (value) => setState(() => type = option),
                    ),
                    Expanded(child: Text(option)),
                  ],
                ),
              NotebookField(
                controller: date,
                label: type == 'Important date'
                    ? 'Event date (YYYY-MM-DD)'
                    : 'Event date (optional, YYYY-MM-DD)',
                validator: validateDate,
              ),
              Row(
                children: [
                  Checkbox(
                    value: isBookmarked,
                    onChanged: (value) =>
                        setState(() => isBookmarked = value ?? false),
                  ),
                  const Expanded(child: Text('Bookmark this entry')),
                ],
              ),
              Row(
                children: [
                  Checkbox(
                    value: hasImage,
                    onChanged: (value) =>
                        setState(() => hasImage = value ?? false),
                  ),
                  const Expanded(child: Text('Attach sample note image')),
                ],
              ),
              if (hasImage) Image.asset('assets/sample_note.png', height: 160),
              ElevatedButton(
                onPressed: saveEntry,
                child: const Text('Save entry'),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
