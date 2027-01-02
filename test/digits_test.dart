import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Digits are always `0–9`.
void main() {
  group('FqDigitsFormatter', () {
    test('writes Arabic-Indic and Persian digits as 0-9', () {
      expect(FqDigitsFormatter.normalize('٠٧٥٤ ۱۲۳'), '0754 123');
      expect(FqDigitsFormatter.normalize('الاسم ١'), 'الاسم 1');
      expect(FqDigitsFormatter.normalize('abc 42'), 'abc 42');
    });

    test('keeps the caret where it was', () {
      const typed = TextEditingValue(
        text: 'رقم ٧٨',
        selection: TextSelection.collapsed(offset: 6),
      );
      final out = const FqDigitsFormatter().formatEditUpdate(
        TextEditingValue.empty,
        typed,
      );
      expect(out.text, 'رقم 78');
      expect(out.selection, typed.selection);
    });
  });

  group('FqNumberFormatter', () {
    test('a decimal field keeps digits and the first point', () {
      String clean(String text) =>
          FqNumberFormatter.clean(text, FqNumberKind.decimal);
      expect(clean('خخخ'), '');
      expect(clean('15,000 IQD'), '15000');
      expect(clean('١٢٫٥'), '12.5');
      expect(clean('1.2.3'), '1.23');
    });

    test('a whole field keeps digits only; a phone keeps + and spaces', () {
      expect(FqNumberFormatter.clean('12.5a', FqNumberKind.whole), '125');
      expect(
        FqNumberFormatter.clean('+٩٦٤ 75x0', FqNumberKind.phone),
        '+964 750',
      );
    });

    test('the caret stays after the last kept character', () {
      const typed = TextEditingValue(
        text: '12a3',
        selection: TextSelection.collapsed(offset: 3),
      );
      final out = const FqNumberFormatter(FqNumberKind.whole)
          .formatEditUpdate(TextEditingValue.empty, typed);
      expect(out.text, '123');
      expect(out.selection, const TextSelection.collapsed(offset: 2));
    });
  });

  group('money', () {
    test('groups every three digits of the whole part', () {
      expect(FqNumberFormatter.group('0'), '0');
      expect(FqNumberFormatter.group('999'), '999');
      expect(FqNumberFormatter.group('1000'), '1,000');
      expect(FqNumberFormatter.group('1250000.5'), '1,250,000.5');
      expect(FqNumberFormatter.ungroup('1,250,000.5'), '1250000.5');
    });

    test('typing keeps the caret after the same digit', () {
      const typed = TextEditingValue(
        text: '1,2500',
        selection: TextSelection.collapsed(offset: 4),
      );
      final out = const FqNumberFormatter(FqNumberKind.money)
          .formatEditUpdate(TextEditingValue.empty, typed);
      expect(out.text, '12,500');
      // After «1,25»: the third digit, now before «00».
      expect(out.selection, const TextSelection.collapsed(offset: 4));
    });
  });
}
