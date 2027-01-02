import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../text/fq_digits.dart';
import '../text/fq_ipv4.dart';
import '../text/fq_text_direction.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import 'fq_form_errors.dart';

/// What an [FqField] holds: it decides the keyboard, the digits' look and what
/// may be typed.
enum FqFieldKind {
  /// Words on one line.
  text,

  /// A number that may have a decimal part.
  number,

  /// Digits only.
  whole,

  /// A phone number.
  phone,

  /// A network address.
  ipv4,

  /// Words on more than one line.
  multiline,
}

/// A form field with its label above, an optional mark, a hint under it, and an
/// error that says exactly what is wrong.
///
/// It judges nothing by itself: the app decides, and passes its message as
/// [errorText]. So the field and the save never disagree.
class FqField extends StatefulWidget {
  /// A field for [label].
  const FqField({
    required this.label,
    required this.onChanged,
    this.initialValue,
    this.optionalLabel,
    this.helperText,
    this.errorText,
    this.suffixText,
    this.prefixIcon,
    this.kind = FqFieldKind.text,
    this.maxLength,
    this.readOnly = false,
    this.onTap,
    this.textInputAction,
    super.key,
  });

  /// What is filled in, in a word or two.
  final String label;

  /// Written after the label, such as the word for optional.
  final String? optionalLabel;

  /// What it holds when it comes on screen.
  final String? initialValue;

  /// What helps with it, under the field. [errorText] takes its place.
  final String? helperText;

  /// What is wrong with it, said whole. Null while nothing is.
  final String? errorText;

  /// Shown at the end of the field, such as a unit.
  final String? suffixText;

  /// Shown before the text.
  final IconData? prefixIcon;

  /// What it holds.
  final FqFieldKind kind;

  /// The most characters it takes.
  final int? maxLength;

  /// Whether it shows its text and takes none.
  final bool readOnly;

  /// Called when it is pressed.
  final VoidCallback? onTap;

  /// The keyboard's own button.
  final TextInputAction? textInputAction;

  /// Told what is typed, each time it changes.
  final ValueChanged<String> onChanged;

  @override
  State<FqField> createState() => _FqFieldState();
}

class _FqFieldState extends State<FqField> {
  late final TextEditingController _controller = TextEditingController(
    text: _initialText(),
  );

  /// The first text, as it would be if it were typed.
  String _initialText() {
    final initial = widget.initialValue ?? '';
    final number = _numberKind;
    return number == null
        ? FqDigitsFormatter.normalize(initial)
        : FqNumberFormatter.clean(initial, number);
  }

  FqNumberKind? get _numberKind => switch (widget.kind) {
    FqFieldKind.number => FqNumberKind.decimal,
    FqFieldKind.whole => FqNumberKind.whole,
    FqFieldKind.phone => FqNumberKind.phone,
    FqFieldKind.text || FqFieldKind.ipv4 || FqFieldKind.multiline => null,
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final error = widget.errorText;
    final helper = widget.helperText;
    final optional = widget.optionalLabel;
    final icon = widget.prefixIcon;
    final numberKind = _numberKind;
    final address = widget.kind == FqFieldKind.ipv4;
    final digits = numberKind != null || address;
    // Digits read left to right, on the side the app's language starts.
    final digitsAlign = Directionality.of(context) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: FqRadii.mdAll,
          borderSide: BorderSide(color: color, width: width),
        );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Said by the field itself.
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              text: widget.label,
              children: <InlineSpan>[
                if (optional != null)
                  TextSpan(
                    text: ' $optional',
                    style: TextStyle(
                      color: colors.muted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
            style: text.labelLarge,
          ),
        ),
        const SizedBox(height: FqSpacing.s1 + FqSpacing.s0_5),
        // The direction follows what is typed.
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) => Semantics(
            label: optional == null
                ? widget.label
                : '${widget.label} $optional',
            child: TextField(
              controller: _controller,
              onChanged: widget.onChanged,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              maxLength: widget.maxLength,
              textInputAction: widget.textInputAction,
              keyboardType: switch (widget.kind) {
                FqFieldKind.text => TextInputType.text,
                FqFieldKind.number => const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                FqFieldKind.whole => TextInputType.number,
                FqFieldKind.ipv4 => const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                FqFieldKind.phone => TextInputType.phone,
                FqFieldKind.multiline => TextInputType.multiline,
              },
              minLines: widget.kind == FqFieldKind.multiline ? 3 : 1,
              maxLines: widget.kind == FqFieldKind.multiline ? 6 : 1,
              inputFormatters: <TextInputFormatter>[
                if (address)
                  const FqIpv4Formatter()
                else if (numberKind == null)
                  const FqDigitsFormatter()
                else
                  FqNumberFormatter(numberKind),
              ],
              textDirection: digits
                  ? TextDirection.ltr
                  : fqTextDirection(value.text),
              textAlign: digits ? digitsAlign : TextAlign.start,
              style: text.bodyLarge?.copyWith(
                fontFeatures: digits
                    ? const <FontFeature>[FontFeature.tabularFigures()]
                    : null,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: widget.readOnly ? colors.bg : colors.soft,
                prefixIcon: icon == null ? null : Icon(icon, size: 20),
                suffixText: widget.suffixText,
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: FqSpacing.s4,
                  vertical: FqSpacing.s3 + FqSpacing.s0_5,
                ),
                border: border(colors.line),
                enabledBorder: border(
                  error == null ? colors.line : colors.dangerInk,
                ),
                focusedBorder: border(
                  error == null ? colors.primary : colors.dangerInk,
                  2,
                ),
              ),
            ),
          ),
        ),
        if (error != null)
          _FieldNote(text: error, color: colors.dangerInk, isError: true)
        else if (helper != null)
          _FieldNote(text: helper, color: colors.muted),
      ],
    );
    return FqErrorAnchor(hasError: error != null, child: body);
  }
}

class _FieldNote extends StatelessWidget {
  const _FieldNote({
    required this.text,
    required this.color,
    this.isError = false,
  });

  final String text;
  final Color color;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: color, height: 1.5);
    return Padding(
      padding: const EdgeInsets.only(top: FqSpacing.s1 + 2),
      child: Semantics(
        liveRegion: isError,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (isError) ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(Icons.error_outline, size: 15, color: color),
              ),
              const SizedBox(width: FqSpacing.s1 + 2),
            ],
            Expanded(child: Text(text, style: style)),
          ],
        ),
      ),
    );
  }
}
