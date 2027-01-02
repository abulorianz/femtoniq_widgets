import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:material_ui/material_ui.dart';

import 'fq_date_mask.dart';
import 'fq_digits.dart';

/// The usual calendar, with the digits of its head, its months and its field as
/// those of its days.
///
/// In Arabic, Flutter writes the days as `15` and the rest as `١٥`, and refuses
/// every date that is typed: it looks for marks of direction that no keyboard
/// has.
class FqCalendar extends GregorianCalendarDelegate {
  /// The calendar of an app that writes `0–9`.
  const FqCalendar();

  /// The marks of direction that some languages put into a short date.
  static final RegExp _marks = RegExp('[\u061C\u200E\u200F]');
  static final RegExp _date = RegExp(r'^\D*(\d+)(\D+)(\d+)(\D+)(\d+)\D*$');

  /// Whether the days are in `0–9`. Where they are not, such as in Persian, the
  /// rest stays as they are.
  bool _isLatin(MaterialLocalizations localizations) =>
      localizations.formatDecimal(1) == '1';

  String _write(String text, MaterialLocalizations localizations) =>
      _isLatin(localizations) ? FqDigitsFormatter.normalize(text) : text;

  @override
  String formatMonthYear(DateTime date, MaterialLocalizations localizations) =>
      _write(super.formatMonthYear(date, localizations), localizations);

  @override
  String formatYear(int year, MaterialLocalizations localizations) =>
      _write(super.formatYear(year, localizations), localizations);

  @override
  String formatMediumDate(DateTime date, MaterialLocalizations localizations) =>
      _write(super.formatMediumDate(date, localizations), localizations);

  @override
  String formatShortMonthDay(
    DateTime date,
    MaterialLocalizations localizations,
  ) => _write(super.formatShortMonthDay(date, localizations), localizations);

  @override
  String formatShortDate(DateTime date, MaterialLocalizations localizations) =>
      _write(super.formatShortDate(date, localizations), localizations);

  @override
  String formatFullDate(DateTime date, MaterialLocalizations localizations) =>
      _write(super.formatFullDate(date, localizations), localizations);

  @override
  String formatCompactDate(
    DateTime date,
    MaterialLocalizations localizations,
  ) => _write(
    super.formatCompactDate(date, localizations),
    localizations,
  ).replaceAll(_marks, '');

  @override
  List<TextInputFormatter>? keyboardInputFormatters(
    MaterialLocalizations localizations,
  ) {
    final sample = _sample(localizations);
    final order = _order(localizations);
    if (sample == null || order == null) return null;
    return <TextInputFormatter>[
      FqDateMask(
        parts: order,
        marks: <String>[sample[2]!, sample[4]!],
        normalize: (text) => _write(text, localizations),
      ),
    ];
  }

  /// Three numbers, in the order that the language writes them, with anything
  /// between them. Null for a day that is not there, such as 30 February, and
  /// for a year short of a digit.
  @override
  DateTime? parseCompactDate(
    String? inputString,
    MaterialLocalizations localizations,
  ) {
    final order = _order(localizations);
    // Digits that are neither Latin, Arabic nor Persian are left to Flutter.
    if (order == null) {
      return super.parseCompactDate(inputString, localizations);
    }
    final typed = _date.firstMatch(
      FqDigitsFormatter.normalize(inputString ?? ''),
    );
    if (typed == null) return null;
    int? number(FqDatePart part) =>
        int.tryParse(typed[order.indexOf(part) * 2 + 1]!);
    final year = number(FqDatePart.year);
    final month = number(FqDatePart.month);
    final day = number(FqDatePart.day);
    if (year == null || month == null || day == null) return null;
    if (year < 1000) return null;
    final date = DateTime(year, month, day);
    return date.year == year && date.month == month && date.day == day
        ? date
        : null;
  }

  /// What an empty field asks for. In some languages, Arabic one of them,
  /// Flutter asks for `yyyy/mm/dd` and then takes the day first: the parts are
  /// put in the order that is taken.
  @override
  String dateHelpText(MaterialLocalizations localizations) {
    final hint = super.dateHelpText(localizations);
    final sample = _sample(localizations);
    final order = _order(localizations);
    if (sample == null || order == null) return hint;
    final letters = <FqDatePart, String>{
      for (final match in RegExp('[a-z]+').allMatches(hint))
        ?switch (match[0]!) {
          'dd' => FqDatePart.day,
          'mm' => FqDatePart.month,
          final part when part.length == 4 => FqDatePart.year,
          _ => null,
        }: match[0]!,
    };
    // Other letters are left as the language has them.
    if (letters.length != order.length) return hint;
    return '${letters[order[0]]}${sample[2]}${letters[order[1]]}${sample[4]}'
        '${letters[order[2]]}';
  }

  /// How the language writes a day whose three numbers cannot be taken for each
  /// other.
  RegExpMatch? _sample(MaterialLocalizations localizations) => _date.firstMatch(
    FqDigitsFormatter.normalize(
      localizations
          .formatCompactDate(DateTime(2033, 11, 22))
          .replaceAll(_marks, ''),
    ),
  );

  List<FqDatePart>? _order(MaterialLocalizations localizations) {
    final sample = _sample(localizations);
    if (sample == null) return null;
    return <FqDatePart>[
      for (final group in const <int>[1, 3, 5])
        switch (sample[group]) {
          '11' => FqDatePart.month,
          '22' => FqDatePart.day,
          _ => FqDatePart.year,
        },
    ];
  }
}
