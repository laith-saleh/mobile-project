import 'package:flutter/material.dart';

import '../data/notebook_data.dart';
import '../models/course.dart';
import '../widgets/notebook_widgets.dart';

class CourseFormScreen extends StatefulWidget {
  final NotebookData data;
  final Course? course;
  const CourseFormScreen({super.key, required this.data, this.course});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final code = TextEditingController();
  final instructor = TextEditingController();
  final description = TextEditingController();
  int colorIndex = 0;

  @override
  void initState() {
    super.initState();
    final course = widget.course;
    if (course != null) {
      name.text = course.name;
      code.text = course.code;
      instructor.text = course.instructor;
      description.text = course.description;
      colorIndex = course.colorIndex;
    }
  }

  @override
  void dispose() {
    name.dispose();
    code.dispose();
    instructor.dispose();
    description.dispose();
    super.dispose();
  }

  void saveCourse() {
    if (!form.currentState!.validate()) return;
    final course = widget.course;
    if (course == null) {
      widget.data.addCourse(
        Course(
          id: widget.data.nextCourseId,
          name: name.text.trim(),
          code: code.text.trim(),
          instructor: instructor.text.trim(),
          description: description.text.trim(),
          colorIndex: colorIndex,
        ),
      );
    } else {
      course.name = name.text.trim();
      course.code = code.text.trim();
      course.instructor = instructor.text.trim();
      course.description = description.text.trim();
      course.colorIndex = colorIndex;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course == null ? 'Add course' : 'Edit course'),
      ),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              NotebookField(
                controller: name,
                label: 'Course name',
                validator: requiredText,
              ),
              NotebookField(
                controller: code,
                label: 'Course code',
                validator: requiredText,
              ),
              NotebookField(
                controller: instructor,
                label: 'Instructor',
                validator: requiredText,
              ),
              NotebookField(
                controller: description,
                label: 'Description',
                maxLines: 3,
              ),
              Text('Notebook color: ${courseColorNames[colorIndex]}'),
              Row(
                children: [
                  for (int i = 0; i < courseColors.length; i++)
                    IconButton(
                      tooltip: courseColorNames[i],
                      icon: Icon(
                        colorIndex == i ? Icons.check_circle : Icons.circle,
                        color: courseColors[i],
                      ),
                      onPressed: () => setState(() => colorIndex = i),
                    ),
                ],
              ),
              ElevatedButton(
                onPressed: saveCourse,
                child: const Text('Save course'),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
