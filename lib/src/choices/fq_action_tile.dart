import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';

/// One thing to do in a sheet of actions, with what it leads to.
final class FqAction<T> {
  /// An action that says [label].
  const FqAction({
    required this.label,
    required this.value,
    required this.icon,
    this.note,
    this.tone = FqTone.info,
  });

  /// What it does.
  final String label;

  /// What picking it returns.
  final T value;

  /// Shown before the label.
  final IconData icon;

  /// What happens after it, in one line, such as where the money goes.
  final String? note;

  /// [FqTone.danger] for what cannot be taken back.
  final FqTone tone;
}

/// An action in a sheet: its icon on a small ground, its name, and under it
/// what it leads to. The words wrap; they are never cut.
class FqActionTile extends StatelessWidget {
  /// An action that says [label].
  const FqActionTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.note,
    this.tone = FqTone.info,
    super.key,
  });

  /// What it does.
  final String label;

  /// Shown before the label.
  final IconData icon;

  /// Does it.
  final VoidCallback onTap;

  /// What it leads to.
  final String? note;

  /// Its colors.
  final FqTone tone;

  static const double _mark = 44;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final (:ink, :ground) = fqToneColors(context, tone);
    final under = note;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: FqRadii.lgAll,
            side: BorderSide(color: colors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(FqSpacing.s3),
              child: Row(
                children: <Widget>[
                  Container(
                    width: _mark,
                    height: _mark,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ground,
                      borderRadius: FqRadii.mdAll,
                    ),
                    child: Icon(icon, color: ink),
                  ),
                  const SizedBox(width: FqSpacing.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          label,
                          style: text.titleSmall?.copyWith(
                            color: tone == FqTone.danger ? ink : colors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (under != null)
                          Text(
                            under,
                            style: text.bodySmall?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
