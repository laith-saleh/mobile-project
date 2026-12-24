import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_courses_notebook/data/notebook_data.dart';
import 'package:my_courses_notebook/screens/add_entry.dart';

void main() {
  testWidgets('calendar defaults to today and saves without selecting a date',
      (tester) async {
    final data = NotebookData.guest('Sam');
    await data.saveCourse(null, 'Math', '101', 'Teacher', '', 0);
    await tester.pumpWidget(MaterialApp(
        home: EntryFormScreen(data: data, course: data.courses.single)));
    await tester.enterText(find.byType(TextField).first, 'Topic');
    await tester.enterText(find.byType(TextField).last, 'Notes');
    final icon = find.byIcon(Icons.calendar_month_outlined);
    await tester.ensureVisible(icon);
    await tester.pumpAndSettle();
    await tester.tap(icon);
    await tester.pumpAndSettle();
    final today = DateUtils.dateOnly(DateTime.now());
    expect(
        tester
            .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
            .initialDate,
        today);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save entry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save entry'));
    await tester.pumpAndSettle();
    expect(data.entries.single.eventDate, today);
  });
}
