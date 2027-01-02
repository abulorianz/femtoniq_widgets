import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_typography.dart';

/// One box for each digit of a code, drawn under a field that is not seen. It
/// reads left to right in every language.
class FqDigitBoxes extends StatelessWidget {
  /// The boxes of [length] digits, of which [typed] are there.
  const FqDigitBoxes({
    required this.typed,
    required this.length,
    required this.hasFocus,
    required this.isWrong,
    this.isHidden = false,
    super.key,
  });

  /// What is typed until now.
  final String typed;

  /// How many digits there can be.
  final int length;

  /// Whether the next box is marked.
  final bool hasFocus;

  /// Whether the borders say that it is wrong.
  final bool isWrong;

  /// Whether a dot stands in place of each digit.
  final bool isHidden;

  static const double _height = 60;
  static const String _dot = '\u2022';

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final height = MediaQuery.textScalerOf(context).scale(_height);
    return Row(
      textDirection: TextDirection.ltr,
      children: <Widget>[
        for (var i = 0; i < length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: FqSpacing.s2),
          Expanded(
            child: Container(
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: FqRadii.mdAll,
                border: hasFocus && i == typed.length
                    ? Border.all(color: colors.primary, width: 2)
                    : Border.all(
                        color: isWrong ? colors.dangerInk : colors.line,
                      ),
              ),
              // Smaller where many boxes and large text leave it no room.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  i >= typed.length ? '' : (isHidden ? _dot : typed[i]),
                  style: FqTypography.amountStat.copyWith(
                    color: colors.ink,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
