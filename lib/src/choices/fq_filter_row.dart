import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// One filter in a sheet of filters: its icon on a soft round ground, its name,
/// the value it has now, and a chevron. [active] paints it in the app's color;
/// [destructive], such as one that clears them all, in the color of a danger
/// and with no chevron.
class FqFilterRow extends StatelessWidget {
  /// A filter that says [title].
  const FqFilterRow({
    required this.title,
    required this.value,
    required this.icon,
    required this.onTap,
    this.active = false,
    this.destructive = false,
    super.key,
  });

  /// The name of the filter.
  final String title;

  /// What it is set to.
  final String value;

  /// What it is about.
  final IconData icon;

  /// Opens it, or clears the filters.
  final VoidCallback onTap;

  /// Whether it narrows the list now.
  final bool active;

  /// Whether it takes away what is set.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final ink = destructive
        ? colors.dangerInk
        : (active ? colors.primary : colors.ink);
    return Padding(
      padding: const EdgeInsets.only(bottom: FqSpacing.s3),
      child: Semantics(
        button: true,
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: FqRadii.lgAll,
            side: BorderSide(color: active ? colors.primary : colors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: FqSizes.touchMin + FqSpacing.s4,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FqSpacing.s4,
                  vertical: FqSpacing.s2,
                ),
                child: Row(
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: ink.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(FqSpacing.s2),
                        child: Icon(icon, color: ink, size: 22),
                      ),
                    ),
                    const SizedBox(width: FqSpacing.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            title,
                            style: text.titleSmall?.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (!destructive)
                            Text(
                              value,
                              style: text.bodyMedium?.copyWith(
                                color: active ? colors.primary : colors.muted,
                                fontWeight: active ? FontWeight.w600 : null,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (!destructive)
                      Icon(Icons.chevron_right_rounded, color: colors.muted),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
