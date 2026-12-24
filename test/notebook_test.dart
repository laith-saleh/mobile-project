import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_courses_notebook/screens/login.dart';
import 'package:my_courses_notebook/screens/entries.dart';
import 'package:my_courses_notebook/data/notebook_data.dart';
import 'package:my_courses_notebook/models/course.dart';
import 'package:my_courses_notebook/models/notebook_entry.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OfflineClient extends Fake implements SupabaseClient {}

void main() {
  testWidgets('Enter submits login and login has no drawer', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).drawer, isNull);
    for (final key in ['email', 'password']) {
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Enter a valid email'), findsOneWidget);
      expect(find.text('Use at least 6 characters'), findsOneWidget);
    }
  });
  testWidgets('switch collections directly and return home', (tester) async {
    final data = NotebookData(OfflineClient());
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => Scaffold(
                body: TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => EntriesScreen(
                                data: data, bookmarksOnly: true))),
                    child: const Text('Open'))))));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Bookmarks'), findsOneWidget);
    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Important Dates'));
    await tester.pumpAndSettle();
    expect(find.text('Important Dates'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
  });
  testWidgets('invalid login and registration stay on the form',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    await tester.tap(find.text('Create an account'));
    await tester.pump();
    expect(find.text('Full name'), findsOneWidget);
  });
  testWidgets('dates are sorted across courses and searchable by content',
      (tester) async {
    final data = NotebookData(OfflineClient());
    for (final i in [2, 1]) {
      data.courses.add(Course(
          id: i,
          name: 'Course $i',
          code: 'C$i',
          instructor: 'Teacher',
          description: ''));
      data.entries.add(NotebookEntry(
          id: i,
          courseId: i,
          title: 'Due $i',
          content: 'Topic $i',
          type: 'Important date',
          createdAt: DateTime.now(),
          eventDate: DateTime(2026, 12, i)));
    }
    await tester.pumpWidget(
        MaterialApp(home: EntriesScreen(data: data, datesOnly: true)));
    expect(tester.getTopLeft(find.text('Due 1')).dy,
        lessThan(tester.getTopLeft(find.text('Due 2')).dy));
    await tester.enterText(find.byType(TextField), 'topic 2');
    await tester.pump();
    expect(find.text('Due 1'), findsNothing);
    expect(find.text('Due 2'), findsOneWidget);
  });
}
