import 'dart:math' show min;

import 'package:flutter/services.dart';

import 'fq_digits.dart';

/// An IPv4 address while typing: digits and dots only, four parts of 0 to 255
/// without leading zeros, and the dot written for the typist once a part cannot
/// take another digit (`192`, `0` or `26`).
///
/// It shapes the text only. Whether the address is right is for the app to say.
final class FqIpv4Formatter extends TextInputFormatter {
  /// A formatter of one address.
  const FqIpv4Formatter();

  static const int _parts = 4;
  static const int _partDigits = 3;

  // Dot, comma, Arabic decimal separator, Arabic comma.
  static const Set<int> _separators = <int>{0x2E, 0x2C, 0x66B, 0x60C};

  /// [text] with only what an address takes. A comma or an Arabic
  /// separator counts as a dot, as some keyboards have no other.
  static String clean(String text) {
    final parts = <StringBuffer>[StringBuffer()];
    final units = FqDigitsFormatter.normalize(text).codeUnits;
    final lastSeparator = units.lastIndexWhere(_separators.contains);
    for (var i = 0; i < units.length; i++) {
      final unit = units[i];
      if (unit >= 0x30 && unit <= 0x39) {
        if (parts.last.length == _partDigits) {
          // Flows into the next part only past the last written dot, so
          // an edit in the middle never pushes into the parts after it.
          if (parts.length == _parts || i < lastSeparator) continue;
          parts.add(StringBuffer());
        }
        var part = parts.last.toString();
        if (part == '0') part = '';
        final next = '$part${String.fromCharCode(unit)}';
        if (int.parse(next) > 255) continue;
        parts.last
          ..clear()
          ..write(next);
      } else if (_separators.contains(unit) &&
          parts.last.isNotEmpty &&
          parts.length < _parts) {
        parts.add(StringBuffer());
      }
    }
    return parts.join('.');
  }

  /// Whether the last part of [text] is finished and a dot should follow.
  static bool _closes(String text) {
    final parts = text.split('.');
    final last = parts.last;
    if (parts.length == _parts || last.isEmpty) return false;
    // No part starts with a zero, and none passes 255.
    return last.length == _partDigits ||
        last == '0' ||
        int.parse(last) * 10 > 255;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = clean(newValue.text);
    final caret = newValue.selection.extentOffset;
    final atEnd = caret < 0 || caret >= newValue.text.length;
    // Only while typing on: deleting a written dot must stay deleted.
    final typed =
        atEnd &&
        newValue.text.length > oldValue.text.length &&
        RegExp(r'\d$').hasMatch(text);
    if (typed && _closes(text)) text = '$text.';
    if (text == newValue.text) return newValue;
    final offset = atEnd
        ? text.length
        : min(text.length, clean(newValue.text.substring(0, caret)).length);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
      composing: TextRange.empty,
    );
  }
}
