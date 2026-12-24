import 'appearance.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/courses.dart';
import 'screens/login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ixndfbqanvopwlaeycpz.supabase.co',
  );
  const key = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_j4_fCqdJHwvZx-TWkheiIQ_ZbOp3RrZ',
  );
  String? problem;
  if (Uri.tryParse(url)?.hasAuthority != true || key.isEmpty) {
    problem =
        'Set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY as described in README.md.';
  } else {
    try {
      await Supabase.initialize(url: url, publishableKey: key);
    } catch (_) {
      problem =
          'Unable to start Supabase. Check your configuration and restart.';
    }
  }
  await restoreAppearance();
  runApp(MyApp(problem: problem));
}

class MyApp extends StatelessWidget {
  final String? problem;
  const MyApp({super.key, this.problem});
  @override
  Widget build(BuildContext context) {
    final auth = problem == null ? Supabase.instance.client.auth : null;
    return StreamBuilder<AuthState>(
        stream: auth?.onAuthStateChange,
        builder: (context, snapshot) {
          final user = auth?.currentSession?.user;
          return ValueListenableBuilder(
              valueListenable: appearance,
              builder: (_, mode, __) => MaterialApp(
                  themeMode: mode,
                  darkTheme: notebookTheme(Brightness.dark),
                  key: ValueKey(user?.id),
                  title: 'My Courses Notebook',
                  debugShowCheckedModeBanner: false,
                  theme: notebookTheme(Brightness.light),
                  home: problem != null
                      ? Scaffold(body: Center(child: Text(problem!)))
                      : user == null
                          ? const LoginScreen()
                          : const CoursesScreen()));
        });
  }
}
