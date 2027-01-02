import 'package:flutter/services.dart'
    show TextEditingValue, TextInputFormatter, TextRange, TextSelection;

/// Writes every digit as `0–9` while typing, never `٠–٩`.
///
/// An Arabic or Persian keyboard types `٠–٩` or `۰–۹`; each becomes its `0–9` in
/// place. Both are one code unit, so the caret does not move.
final class FqDigitsFormatter extends TextInputFormatter {
  /// A formatter that changes digits and nothing else.
  const FqDigitsFormatter();

  /// [text] with its Arabic-Indic and Persian digits as `0–9`.
  static String normalize(String text) {
    final buffer = StringBuffer();
    for (final unit in text.codeUnits) {
      if (unit >= 0x660 && unit <= 0x669) {
        buffer.writeCharCode(unit - 0x660 + 0x30);
      } else if (unit >= 0x6F0 && unit <= 0x6F9) {
        buffer.writeCharCode(unit - 0x6F0 + 0x30);
      } else {
        buffer.writeCharCode(unit);
      }
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = normalize(newValue.text);
    return text == newValue.text ? newValue : newValue.copyWith(text: text);
  }
}

/// What a number field takes while typing.
enum FqNumberKind {
  /// Digits and one decimal point, such as a price: `15000` or `2.5`.
  decimal,

  /// An amount of money: as [decimal], shown with a comma after every three
  /// digits while typing, `1,250,000`, since a long amount is easy to mistype.
  /// What the field reports has no commas ([FqNumberFormatter.ungroup]).
  money,

  /// Digits only, such as a count.
  whole,

  /// Digits, `+` and spaces.
  phone,
}

/// Keeps only what a number field of [kind] takes, as it is typed or
/// pasted: every digit is written `0–9` ([FqDigitsFormatter]), and
/// anything else is dropped, so `15,000` becomes `15000` and letters never
/// reach the field. The caret stays after the last kept character it
/// followed.
final class FqNumberFormatter extends TextInputFormatter {
  /// A formatter for a field of [kind].
  const FqNumberFormatter(this.kind);

  /// What the field takes.
  final FqNumberKind kind;

  /// [text] with only what [kind] takes. The Arabic decimal separator `٫`
  /// is a point; only the first point stays.
  static String clean(String text, FqNumberKind kind) {
    final normalized = FqDigitsFormatter.normalize(text);
    final buffer = StringBuffer();
    var hasPoint = false;
    for (final unit in normalized.codeUnits) {
      if (unit >= 0x30 && unit <= 0x39) {
        buffer.writeCharCode(unit);
      } else if ((kind == FqNumberKind.decimal || kind == FqNumberKind.money) &&
          (unit == 0x2E || unit == 0x66B) &&
          !hasPoint) {
        hasPoint = true;
        buffer.write('.');
      } else if (kind == FqNumberKind.phone && (unit == 0x2B || unit == 0x20)) {
        buffer.writeCharCode(unit);
      }
    }
    return buffer.toString();
  }

  /// [text] (already [clean]) with a comma after every three digits of
  /// its whole part: `1250000.5` → `1,250,000.5`.
  static String group(String text) {
    final point = text.indexOf('.');
    final whole = point < 0 ? text : text.substring(0, point);
    final rest = point < 0 ? '' : text.substring(point);
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
      buffer.write(whole[i]);
    }
    return '$buffer$rest';
  }

  /// [text] without the commas [group] put in.
  static String ungroup(String text) => text.replaceAll(',', '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (kind == FqNumberKind.money) return _grouped(newValue);
    final text = clean(newValue.text, kind);
    if (text == newValue.text) return newValue;
    final caret = newValue.selection.extentOffset;
    final offset = caret < 0 || caret > newValue.text.length
        ? text.length
        : clean(newValue.text.substring(0, caret), kind).length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
      composing: TextRange.empty,
    );
  }

  /// Cleans and groups; the caret stays after the same digit it followed.
  TextEditingValue _grouped(TextEditingValue value) {
    final text = group(clean(value.text, kind));
    if (text == value.text) return value;
    final caret = value.selection.extentOffset;
    final kept = caret < 0 || caret > value.text.length
        ? clean(value.text, kind).length
        : clean(value.text.substring(0, caret), kind).length;
    var offset = 0;
    var seen = 0;
    while (offset < text.length && seen < kept) {
      if (text[offset] != ',') seen++;
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
      composing: TextRange.empty,
    );
  }
}
