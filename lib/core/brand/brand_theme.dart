import 'package:material_ui/material_ui.dart';

import 'brand.dart';

final ThemeData brandLightTheme = _theme(
  ColorScheme.fromSeed(seedColor: Brand.color),
);
final ThemeData brandDarkTheme = _theme(
  ColorScheme.fromSeed(seedColor: Brand.color, brightness: Brightness.dark),
);

ThemeData _theme(ColorScheme colors) {
  final base = ThemeData(
    colorScheme: colors,
    // Windows would get small, dense controls. Computers there have touch
    // screens too, so every platform gets the same large targets.
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
  const buttonSize = Size(64, 48);
  return base.copyWith(
    textTheme: base.textTheme.merge(
      const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.bold),
        titleLarge: TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: buttonSize),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: buttonSize),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
