import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_courses_notebook/screens/login.dart';
import 'package:my_courses_notebook/data/notebook_data.dart';

void main() {
  testWidgets('Guest enters with only a name and can log out', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.ensureVisible(find.text('Continue as guest'));
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsOneWidget);
    await tester.enterText(
        find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(TextField)),
        '  Sam  ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Sam (Guest)'), findsOneWidget);
    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile and logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
  });
  test('Guest notebooks and attachments are session specific', () async {
    final data = NotebookData.guest('Sam');
    await data.saveCourse(null, 'Math', '101', 'Teacher', '', 0);
    final id = data.courses.single.id;
    await data.saveEntry(
        old: null,
        courseId: id,
        title: 'Lesson',
        content: 'Notes',
        type: 'Lecture note',
        eventDate: null,
        bookmarked: false,
        keepImage: false,
        bytes: Uint8List.fromList([1, 2]));
    final note = data.entries.single;
    await data.toggle(note);
    expect(note.isBookmarked, isTrue);
    expect(await data.download(note.attachmentPath!), [1, 2]);
    expect(NotebookData.guest('Sam').courses, isEmpty);
    await data.deleteCourse(id);
    expect(data.entries, isEmpty);
  });
}
