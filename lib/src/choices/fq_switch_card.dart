import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// A setting that is on or off, with what it does under its title. The whole card
/// toggles it.
class FqSwitchCard extends StatelessWidget {
  /// A setting that says [title].
  const FqSwitchCard({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    super.key,
  });

  /// The name of the setting.
  final String title;

  /// What it does.
  final String? subtitle;

  /// Whether it is on.
  final bool value;

  /// `null` turns the card off.
  final ValueChanged<bool>? onChanged;

  /// Shown before the title.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final enabled = onChanged != null;
    final note = subtitle;
    final mark = icon;
    return Material(
      color: value ? colors.soft : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: FqRadii.lgAll,
        side: BorderSide(color: value ? colors.primary : colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeThumbColor: colors.onPrimary,
        activeTrackColor: colors.primary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FqSpacing.s4,
          vertical: FqSpacing.s1,
        ),
        secondary: mark == null
            ? null
            : Icon(mark, color: value ? colors.primary : colors.muted),
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: enabled ? colors.ink : colors.muted),
        ),
        subtitle: note == null
            ? null
            : Text(
                note,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.muted),
              ),
      ),
    );
  }
}
