import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// One round choice of a color or an icon.
class FqSelectorDot extends StatelessWidget {
  /// A choice of [color].
  const FqSelectorDot.color({
    required Color this.color,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  }) : icon = null;

  /// A choice of [icon].
  const FqSelectorDot.icon({
    required IconData this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
    super.key,
  });

  /// The color it is, or the color of its icon.
  final Color? color;

  /// The icon it is, or null when it is a color.
  final IconData? icon;

  /// Its name, which is read and shown as a tooltip.
  final String label;

  /// Whether it is the one picked.
  final bool selected;

  /// `null` when read-only.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final mark = icon;
    final fill = color;
    final ground = mark == null ? (fill ?? colors.soft) : colors.surface;
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      selected: selected,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: FqSizes.touchMin / 2,
          child: SizedBox.square(
            dimension: FqSizes.touchMin,
            child: Center(
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 160),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: ground,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.ink : colors.line,
                    width: selected ? 2.5 : 1,
                  ),
                ),
                child: mark != null
                    ? Icon(
                        mark,
                        size: 20,
                        color: selected
                            ? (fill ?? colors.primary)
                            : colors.muted,
                      )
                    : (selected
                          ? Icon(
                              Icons.check,
                              size: 18,
                              color:
                                  ThemeData.estimateBrightnessForColor(
                                        ground,
                                      ) ==
                                      Brightness.dark
                                  ? Colors.white
                                  : Colors.black,
                            )
                          : null),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A color and an icon for a thing, with its preview. The app gives the colors
/// and the icons to pick from.
class FqAppearanceField extends StatelessWidget {
  /// A choice for [label].
  const FqAppearanceField({
    required this.label,
    required this.colors,
    required this.icons,
    required this.selectedColor,
    required this.selectedIcon,
    required this.onColor,
    required this.onIcon,
    this.previewTitle,
    this.readOnly = false,
    super.key,
  });

  /// What the color and the icon are for.
  final String label;

  /// The colors to pick from, each with its name.
  final List<(Color, String)> colors;

  /// The icons to pick from, each with its name.
  final List<(IconData, String)> icons;

  /// The color picked.
  final Color? selectedColor;

  /// The icon picked.
  final IconData? selectedIcon;

  /// Told the color that is pressed.
  final ValueChanged<Color> onColor;

  /// Told the icon that is pressed.
  final ValueChanged<IconData> onIcon;

  /// The name of the thing, beside its preview.
  final String? previewTitle;

  /// Whether the choice is shown and cannot be changed.
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final palette = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final tint = selectedColor ?? palette.primary;
    final title = previewTitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, style: text.labelLarge),
        const SizedBox(height: FqSpacing.s2),
        Row(
          children: <Widget>[
            ExcludeSemantics(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.14),
                  borderRadius: FqRadii.mdAll,
                ),
                child: Icon(
                  selectedIcon ?? Icons.category_outlined,
                  color: tint,
                ),
              ),
            ),
            if (title != null) ...<Widget>[
              const SizedBox(width: FqSpacing.s3),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: FqSpacing.s2),
        Wrap(
          children: <Widget>[
            for (final (color, name) in colors)
              FqSelectorDot.color(
                color: color,
                label: name,
                selected: color == selectedColor,
                onTap: readOnly ? null : () => onColor(color),
              ),
          ],
        ),
        Wrap(
          children: <Widget>[
            for (final (icon, name) in icons)
              FqSelectorDot.icon(
                icon: icon,
                label: name,
                color: selectedColor,
                selected: icon == selectedIcon,
                onTap: readOnly ? null : () => onIcon(icon),
              ),
          ],
        ),
      ],
    );
  }
}
