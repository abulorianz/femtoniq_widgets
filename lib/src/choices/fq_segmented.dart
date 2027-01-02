import 'package:material_ui/material_ui.dart';

import '../fields/fq_form_errors.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// A labelled choice of a few options in one bar. Always with its label, so the
/// options never stand alone. The app holds the choice.
///
/// It measures the room it gets, so it cannot stand in an [IntrinsicHeight].
class FqSegmented<T> extends StatelessWidget {
  /// A bar of [options].
  const FqSegmented({
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.helperText,
    this.errorText,
    this.showLabel = true,
    super.key,
  });

  /// Shown above the bar and read by screen readers; with [showLabel]
  /// off (a table column already says it) it is read only.
  final String label;

  /// Each value with its words.
  final List<(T, String)> options;

  /// The value picked, or null for none.
  final T? selected;

  /// `null` turns the bar off.
  final ValueChanged<T>? onChanged;

  /// What helps with the choice, under the bar.
  final String? helperText;

  /// What is wrong with the choice, in place of [helperText].
  final String? errorText;

  /// Whether [label] is seen, and not only read.
  final bool showLabel;

  /// Around the options, and beside each one's words.
  static const double _rim = 3;
  static const double _side = FqSpacing.s2;

  /// Whether the longest word of each option has room in its share of [width]: it is
  /// never cut, nor broken in two.
  bool _fits(BuildContext context, double width) {
    final room = width / options.length - 2 * _side;
    final style = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w600);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    try {
      for (final (_, name) in options) {
        painter
          ..text = TextSpan(text: name, style: style)
          ..layout();
        if (painter.minIntrinsicWidth > room) return false;
      }
      return true;
    } finally {
      painter.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final note = errorText ?? helperText;
    final pick = onChanged;
    final segments = <Widget>[
      for (final (value, name) in options)
        _Segment(
          label: name,
          selected: value == selected,
          onTap: pick == null ? null : () => pick(value),
        ),
    ];
    return FqErrorAnchor(
      hasError: errorText != null,
      child: Semantics(
        container: true,
        label: label,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showLabel) ...<Widget>[
              ExcludeSemantics(child: Text(label, style: text.labelLarge)),
              const SizedBox(height: FqSpacing.s1 + FqSpacing.s0_5),
            ],
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.soft,
                borderRadius: FqRadii.mdAll,
                border: Border.all(
                  color: errorText == null ? colors.line : colors.dangerInk,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(_rim),
                child: LayoutBuilder(
                  builder: (context, box) => _fits(context, box.maxWidth)
                      ? IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (final segment in segments)
                                Expanded(child: segment),
                            ],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: segments,
                        ),
                ),
              ),
            ),
            if (note != null) ...<Widget>[
              const SizedBox(height: FqSpacing.s1 + 2),
              Semantics(
                liveRegion: errorText != null,
                child: Text(
                  note,
                  style: text.bodySmall?.copyWith(
                    color: errorText == null ? colors.muted : colors.dangerInk,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: selected ? colors.primary : Colors.transparent,
        borderRadius: FqRadii.smAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: FqRadii.smAll,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: FqSizes.touchMin),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FqSpacing.s2,
                  vertical: FqSpacing.s1,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? colors.onPrimary : colors.ink,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
