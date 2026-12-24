import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Where layouts change. The app starts from a phone held upright and uses
/// extra room when there is some. Widths decide, never the kind of device, so
/// a rotated phone, a split screen and a resized window work the same way.
abstract final class Breakpoints {
  /// From this window width the menu stands at the side.
  static const sideMenu = 600.0;

  /// Below this height only the most important button stays pinned.
  static const short = 420.0;
}

/// Gives a scrolling list side padding, so rows stay readable on a wide screen
/// while the whole width still scrolls.
class PageWidth extends StatelessWidget {
  const PageWidth({
    super.key,
    this.maxWidth = 720,
    this.gutter = 0,
    this.bottom = 16,
    required this.builder,
  });

  final double maxWidth;

  /// The smallest space at the sides.
  final double gutter;

  /// Space below the last row, for example 88 for a floating button.
  final double bottom;
  final Widget Function(EdgeInsets padding) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = math.max(gutter, (constraints.maxWidth - maxWidth) / 2);
      return builder(
        EdgeInsets.fromLTRB(
          side,
          gutter,
          side,
          bottom + MediaQuery.paddingOf(context).bottom,
        ),
      );
    },
  );
}

/// The main action of a screen, pinned at the bottom where a thumb reaches it.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.child, this.maxWidth = 480});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Align(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
