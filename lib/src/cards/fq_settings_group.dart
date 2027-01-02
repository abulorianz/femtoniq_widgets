import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// A titled card of settings, its children parted by thin lines.
class FqSettingsGroup extends StatelessWidget {
  /// A card of [children], under [title].
  const FqSettingsGroup({
    required this.title,
    required this.children,
    super.key,
  });

  /// What the settings are about.
  final String title;

  /// The settings, such as [FqSettingsRow].
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FqSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.labelLarge?.copyWith(color: colors.muted),
            ),
          ),
          const SizedBox(height: FqSpacing.s2),
          Material(
            color: colors.surface,
            borderRadius: FqRadii.lgAll,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final (index, child) in children.indexed) ...<Widget>[
                  if (index > 0) Divider(height: 1, color: colors.line),
                  child,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One line of an [FqSettingsGroup] that opens something: its mark, its name,
/// the kept value, and a chevron.
class FqSettingsRow extends StatelessWidget {
  /// A line that says [label].
  const FqSettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    super.key,
  });

  /// What it is about.
  final IconData icon;

  /// The name of the setting.
  final String label;

  /// Opens it. `null` turns the line off.
  final VoidCallback? onTap;

  /// What is kept now.
  final String? value;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final kept = value;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: FqSizes.touchMin + FqSpacing.s4,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FqSpacing.s3,
              vertical: FqSpacing.s2,
            ),
            child: Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.soft,
                      borderRadius: FqRadii.mdAll,
                    ),
                    child: Icon(icon, size: 20, color: colors.primary),
                  ),
                ),
                const SizedBox(width: FqSpacing.s3),
                Expanded(child: Text(label, style: text.bodyLarge)),
                if (kept != null) ...<Widget>[
                  const SizedBox(width: FqSpacing.s2),
                  // Sized to its text, so the chevrons stay in one line.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: Text(
                      kept,
                      style: text.bodySmall?.copyWith(color: colors.muted),
                    ),
                  ),
                ],
                const SizedBox(width: FqSpacing.s1),
                // Mirrors itself in right-to-left.
                Icon(Icons.chevron_right_rounded, color: colors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
