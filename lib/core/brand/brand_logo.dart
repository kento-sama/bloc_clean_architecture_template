import 'package:material_ui/material_ui.dart';

import 'brand.dart';

/// A placeholder for the logo: the first letter of the name on a tile.
/// Replace the inside of [build] with your own picture.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: '${Brand.name} logo',
      image: true,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(size / 4),
        ),
        child: Text(
          Brand.name.characters.first,
          // The tile does not grow, so its letter must not either.
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: colors.onPrimary,
            fontSize: size / 2,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/// The mark with the name and the tagline below it.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.markSize = 64});

  final double markSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: BrandMark(size: markSize)),
        const SizedBox(height: 12),
        Text(
          Brand.name,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          Brand.tagline,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
