import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';

/// [icon] with [count] on its corner when above zero.
class FqBadgedIcon extends StatelessWidget {
  /// An icon that may carry a number.
  const FqBadgedIcon({
    required this.icon,
    required this.count,
    this.size,
    this.color,
    super.key,
  });

  /// What is drawn.
  final IconData icon;

  /// The number, shown when above zero. Above 99 it is `99+`.
  final int count;

  /// The icon's size, or null for the size around it.
  final double? size;

  /// The icon's color, or null for the color around it.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: colors.dangerInk,
      label: Text(count > 99 ? '99+' : '$count'),
      child: Icon(icon, size: size, color: color),
    );
  }
}
