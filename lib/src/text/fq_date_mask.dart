import 'package:flutter/services.dart';

/// Puts the marks between day, month and year as the digits are typed, since
/// the number keys of many phones have none: `20012027` becomes `20/01/2027`.
///
/// A mark comes with the digit after it, so the delete key never fights it.
final class FqDateMask extends TextInputFormatter {
  /// A mask for three numbers of [parts], with [marks] between them.
  const FqDateMask({
    required this.parts,
    required this.marks,
    required this.normalize,
  });

  /// What each number is, in the order of the language.
  final List<FqDatePart> parts;

  /// What stands after the first number and after the second.
  final List<String> marks;

  /// Writes the digits as the language does.
  final String Function(String text) normalize;

  static final RegExp _digit = RegExp(r'[0-9\u0660-\u0669\u06F0-\u06F9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = normalize(newValue.text);
    final isAtEnd = newValue.selection.extentOffset == text.length;
    // Only a key at the end is helped: what is deleted, or changed in the
    // middle, stays as it is.
    final isTyped =
        isAtEnd &&
        !oldValue.text.startsWith(text) &&
        (text.length <= oldValue.text.length + 1 || _isDigits(text));
    final shown = isTyped ? _mask(text) : text;
    return shown == newValue.text
        ? newValue
        : TextEditingValue(
            text: shown,
            selection: shown == text
                ? newValue.selection
                : TextSelection.collapsed(offset: shown.length),
          );
  }

  bool _isDigits(String text) => text.split('').every(_digit.hasMatch);

  String _mask(String text) {
    final shown = StringBuffer();
    var part = 0;
    var number = '';
    void next() {
      shown.write(marks[part]);
      part++;
      number = '';
    }

    for (final key in text.split('')) {
      final isLast = part == parts.length - 1;
      if (!_digit.hasMatch(key)) {
        if (number.isNotEmpty && !isLast) next();
        continue;
      }
      if (parts[part].isFull(number)) {
        if (isLast) continue;
        next();
      }
      shown.write(key);
      number += key;
    }
    return shown.toString();
  }
}

/// A number of a date.
enum FqDatePart {
  /// 1–31.
  day(2, 3),

  /// 1–12.
  month(2, 1),

  /// Four digits.
  year(4, 9);

  const FqDatePart(this._length, this._largestFirst);

  final int _length;
  final int _largestFirst;

  /// Whether no digit can follow [number], such as after a month of 2.
  bool isFull(String number) {
    if (number.length != 1) return number.length >= _length;
    // The digits of every script stand in order, each ten from a round place.
    final unit = number.codeUnitAt(0);
    return (unit < 0x80 ? unit - 0x30 : unit & 0xF) > _largestFirst;
  }
}
