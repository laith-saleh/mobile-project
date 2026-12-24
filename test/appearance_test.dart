import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_courses_notebook/appearance.dart';
import 'package:my_courses_notebook/screens/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('theme changes keep form input and persist locally',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(ValueListenableBuilder(
        valueListenable: appearance,
        builder: (_, mode, __) => MaterialApp(
            theme: notebookTheme(Brightness.light),
            darkTheme: notebookTheme(Brightness.dark),
            themeMode: mode,
            home: const LoginScreen())));
    await tester.enterText(find.byType(TextField).first, 'student@example.com');
    await tester.tap(find.byTooltip('Change theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(LoginScreen))).brightness,
        Brightness.dark);
    expect(find.text('student@example.com'), findsOneWidget);
    appearance.value = ThemeMode.system;
    await restoreAppearance();
    expect(appearance.value, ThemeMode.dark);
  });
}
