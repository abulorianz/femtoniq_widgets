import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../text/fq_digits.dart';
import '../text/fq_text_direction.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_typography.dart';
import 'fq_form_errors.dart';

/// The decoration the fields share: a soft filled ground, a rounded border that
/// turns to the primary color on focus, and the error below.
InputDecoration fqInputDecoration(
  BuildContext context, {
  required String label,
  String? errorText,
  String? suffixText,
  Widget? suffixIcon,
  bool mandatory = false,
}) {
  final colors = FqColors.of(context);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: FqRadii.mdAll,
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: mandatory ? null : label,
    label: mandatory ? FqFieldLabel(label, mandatory: true) : null,
    errorText: errorText,
    suffixText: suffixText,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: colors.soft,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: FqSpacing.s4,
      vertical: FqSpacing.s3,
    ),
    border: border(colors.line),
    enabledBorder: border(colors.line),
    focusedBorder: border(colors.primary, 2),
    errorBorder: border(colors.dangerInk),
    focusedErrorBorder: border(colors.dangerInk, 2),
  );
}

/// The mark after a mandatory field's label: a sign, the same in every
/// language.
const String fqMandatoryMark = ' *';

/// A field's label, with a red mark after it when the field has to be filled.
class FqFieldLabel extends StatelessWidget {
  /// Says [label].
  const FqFieldLabel(this.label, {this.mandatory = false, super.key});

  /// What the field is for.
  final String label;

  /// Whether the mark follows.
  final bool mandatory;

  @override
  Widget build(BuildContext context) {
    if (!mandatory) return Text(label);
    // Two texts, so the label still reads alone (screen readers, finders).
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        Text(
          fqMandatoryMark,
          style: TextStyle(color: FqColors.of(context).dangerInk),
        ),
      ],
    );
  }
}

/// A labelled text field. A number field ([number] set) takes only what
/// its kind takes ([FqNumberFormatter]), uses tabular figures so
/// amounts line up, and the number keyboard.
class FqTextField extends StatefulWidget {
  /// A field for [label].
  const FqTextField({
    required this.label,
    required this.onChanged,
    this.initialValue,
    this.helperText,
    this.errorText,
    this.suffixText,
    this.number,
    this.obscure = false,
    this.onToggleObscure,
    this.showLabel,
    this.hideLabel,
    this.mandatory = false,
    this.autofocus = false,
    this.readOnly = false,
    this.keyboardType = TextInputType.text,
    this.autofillHints,
    super.key,
  });

  /// What is filled in, in a word or two.
  final String label;

  /// The keyboard of a text field, such as an email's.
  final TextInputType keyboardType;

  /// What the device's password manager fills in ([AutofillHints]).
  final Iterable<String>? autofillHints;

  /// Whether it has to be filled: a red mark after [label].
  final bool mandatory;

  /// Takes the cursor when it comes on screen, for one field after another.
  final bool autofocus;

  /// Keeps what was typed as it is, such as while it is being sent.
  final bool readOnly;

  /// What it holds when it comes on screen.
  final String? initialValue;

  /// What helps with it, under the field. [errorText] takes its place.
  final String? helperText;

  /// What is wrong with it, said whole. Null while nothing is.
  final String? errorText;

  /// Shown at the end of the field, such as a unit.
  final String? suffixText;

  /// What a number field takes; `null` for text.
  final FqNumberKind? number;

  /// Hides what is typed, for a secret.
  final bool obscure;

  /// Set for a secret: an eye at the end shows or hides what is typed. The app
  /// keeps whether it is shown, and passes [obscure].
  final VoidCallback? onToggleObscure;

  /// The eye's tooltip while the text is hidden.
  final String? showLabel;

  /// The eye's tooltip while the text is shown.
  final String? hideLabel;

  /// Told what is typed, each time it changes.
  final ValueChanged<String> onChanged;

  @override
  State<FqTextField> createState() => _FqTextFieldState();
}

class _FqTextFieldState extends State<FqTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: _initialText(),
  );

  /// The first text, as it would be if it were typed: a money amount is shown
  /// with its commas.
  String _initialText() {
    final initial = widget.initialValue ?? '';
    final kind = widget.number;
    if (kind == null) return FqDigitsFormatter.normalize(initial);
    final clean = FqNumberFormatter.clean(initial, kind);
    return kind == FqNumberKind.money ? FqNumberFormatter.group(clean) : clean;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.number;
    assert(
      kind == null || !(widget.initialValue ?? '').trimLeft().startsWith('-'),
      'A number field takes no minus: ${widget.initialValue} would be shown without it.',
    );
    final toggle = widget.onToggleObscure;
    final secret = widget.obscure || toggle != null;
    final style = kind == null
        ? null
        : FqTypography.amountStat.copyWith(
            color: FqColors.of(context).ink,
            fontSize: 16,
          );
    final money = kind == FqNumberKind.money;
    final phone = kind == FqNumberKind.phone;
    // The direction of text follows what is typed.
    final field = ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) => TextFormField(
        controller: _controller,
        autofocus: widget.autofocus,
        readOnly: widget.readOnly,
        // The plus of a phone number is before it in every language.
        textDirection: phone
            ? TextDirection.ltr
            : kind == null && !widget.obscure
            ? fqTextDirection(value.text)
            : null,
        textAlign: phone && Directionality.of(context) == TextDirection.rtl
            ? TextAlign.right
            : TextAlign.start,
        // A money field reports its amount without the commas it shows.
        onChanged: money
            ? (text) => widget.onChanged(FqNumberFormatter.ungroup(text))
            : widget.onChanged,
        obscureText: widget.obscure,
        // Shown or hidden, a keyboard keeps nothing of a secret.
        enableSuggestions: !secret,
        autocorrect: !secret,
        enableIMEPersonalizedLearning: !secret,
        autofillHints: widget.autofillHints,
        style: style,
        keyboardType: switch (kind) {
          null => widget.keyboardType,
          FqNumberKind.decimal || FqNumberKind.money =>
            const TextInputType.numberWithOptions(decimal: true),
          FqNumberKind.whole => TextInputType.number,
          FqNumberKind.phone => TextInputType.phone,
        },
        inputFormatters: <TextInputFormatter>[
          if (kind == null)
            const FqDigitsFormatter()
          else
            FqNumberFormatter(kind),
        ],
        decoration: fqInputDecoration(
          context,
          label: widget.label,
          mandatory: widget.mandatory,
          errorText: widget.errorText,
          suffixText: widget.suffixText,
          suffixIcon: toggle == null
              ? null
              : IconButton(
                  onPressed: toggle,
                  tooltip: widget.obscure ? widget.showLabel : widget.hideLabel,
                  icon: Icon(
                    widget.obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
        ).copyWith(helperText: widget.helperText, helperMaxLines: 3),
      ),
    );
    return FqErrorAnchor(hasError: widget.errorText != null, child: field);
  }
}
