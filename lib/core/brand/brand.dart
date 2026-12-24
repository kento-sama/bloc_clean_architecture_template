import 'dart:ui';

/// The words and colours of the app. docs/branding.md explains how to replace
/// them.
abstract final class Brand {
  static const name = 'Starter App';
  static const tagline = 'Say here what the app is for.';

  /// Every colour of the app is derived from this one.
  static const color = Color(0xFF3F51B5);
}
