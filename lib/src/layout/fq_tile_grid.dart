import 'package:material_ui/material_ui.dart';

import '../marks/fq_badged_icon.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// Places as a grid of marked tiles, three to five across by the room there is.
/// A tile grows with a long name or a large text rather than cutting it.
class FqTileGrid extends StatelessWidget {
  /// A grid of [children].
  const FqTileGrid({required this.children, super.key});

  /// The tiles, such as [FqPlaceTile].
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final across = (constraints.maxWidth / 84).floor().clamp(3, 5);
      final width = constraints.maxWidth / across;
      return Wrap(
        runSpacing: FqSpacing.s3,
        children: <Widget>[
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// One place of a [FqTileGrid].
class FqPlaceTile extends StatelessWidget {
  /// A tile that opens [label].
  const FqPlaceTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.badge = 0,
    super.key,
  });

  /// The name of the place.
  final String label;

  /// Its mark.
  final IconData icon;

  /// Whether it is the place shown now.
  final bool selected;

  /// Opens it.
  final VoidCallback onTap;

  /// What waits there; shown when above zero.
  final int badge;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: FqRadii.lgAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FqSpacing.s0_5,
            vertical: FqSpacing.s1,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? colors.primary : colors.soft,
                  borderRadius: FqRadii.lgAll,
                ),
                child: FqBadgedIcon(
                  icon: icon,
                  count: badge,
                  color: selected ? colors.onPrimary : colors.primary,
                ),
              ),
              const SizedBox(height: FqSpacing.s1),
              Text(
                label,
                textAlign: TextAlign.center,
                style: text.labelMedium?.copyWith(
                  color: selected ? colors.primary : colors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
