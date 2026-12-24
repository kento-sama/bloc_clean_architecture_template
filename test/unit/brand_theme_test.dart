import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:starter_app/core/brand/brand_theme.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final (name, theme) in [
    ('light', brandLightTheme),
    ('dark', brandDarkTheme),
  ]) {
    test('text in the $name theme is readable', () {
      final c = theme.colorScheme;
      for (final (text, background) in [
        (c.onPrimary, c.primary),
        (c.onPrimaryContainer, c.primaryContainer),
        (c.onSecondary, c.secondary),
        (c.onSecondaryContainer, c.secondaryContainer),
        (c.onTertiary, c.tertiary),
        (c.onTertiaryContainer, c.tertiaryContainer),
        (c.onInverseSurface, c.inverseSurface),
        (c.inversePrimary, c.inverseSurface),
        for (final surface in [
          c.surface,
          c.surfaceContainerLow,
          c.surfaceContainer,
          c.surfaceContainerHighest,
        ]) ...[(c.onSurface, surface), (c.onSurfaceVariant, surface)],
        (c.primary, c.surface),
        (c.error, c.surface),
      ]) {
        // The minimum of WCAG AA for normal text.
        expect(
          _contrast(text, background),
          greaterThanOrEqualTo(4.5),
          reason: '$text on $background',
        );
      }
    });
  }
}
