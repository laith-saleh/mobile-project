import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appearance = ValueNotifier(ThemeMode.system);

Future<void> restoreAppearance() async {
  try {
    final saved =
        (await SharedPreferences.getInstance()).getString('appearance');
    appearance.value = ThemeMode.values
        .firstWhere((m) => m.name == saved, orElse: () => ThemeMode.system);
  } catch (_) {
    appearance.value = ThemeMode.system;
  }
}

class ThemeMenu extends StatelessWidget {
  const ThemeMenu({super.key});
  static const choices = {
    ThemeMode.system: (Icons.brightness_auto_outlined, 'System'),
    ThemeMode.light: (Icons.light_mode_outlined, 'Light'),
    ThemeMode.dark: (Icons.dark_mode_outlined, 'Dark'),
  };

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: appearance,
        builder: (context, mode, _) => PopupMenuButton<ThemeMode>(
          tooltip: 'Change theme',
          icon: Icon(choices[mode]!.$1),
          initialValue: mode,
          onSelected: (next) async {
            appearance.value = next;
            try {
              if (await (await SharedPreferences.getInstance())
                  .setString('appearance', next.name)) return;
            } catch (_) {
              // Keep the selected theme for this session.
            }
            if (context.mounted)
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Could not save theme on this device.')));
          },
          itemBuilder: (_) => [
            for (final item in choices.entries)
              PopupMenuItem(
                  value: item.key,
                  child: Row(children: [
                    Icon(item.value.$1),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item.value.$2)),
                    if (mode == item.key) const Icon(Icons.check),
                  ])),
          ],
        ),
      );
}

ThemeData notebookTheme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xff5145bc), brightness: brightness);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surfaceContainerLow,
    appBarTheme: AppBarTheme(
        backgroundColor: colors.surfaceContainerLow,
        centerTitle: false,
        titleTextStyle: TextStyle(
            color: colors.onSurface,
            fontSize: 21,
            fontWeight: FontWeight.w700)),
    cardTheme: CardThemeData(
        color: colors.surfaceContainerLowest,
        elevation: 0,
        shape: shape.copyWith(side: BorderSide(color: colors.outlineVariant))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.outlineVariant)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            elevation: 0,
            minimumSize: const Size(64, 48),
            shape: shape)),
  );
}
