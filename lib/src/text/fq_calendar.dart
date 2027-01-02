import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:material_ui/material_ui.dart';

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
  static final RegExp _typed = RegExp(r'^\D*(\d+)\D+(\d+)\D+(\d+)\D*$');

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
  ) => _isLatin(localizations)
      ? const <TextInputFormatter>[FqDigitsFormatter()]
      : null;

  /// Three numbers, in the order that the language writes them, with anything
  /// between them. Null for a day that is not there, such as 30 February.
  @override
  DateTime? parseCompactDate(
    String? inputString,
    MaterialLocalizations localizations,
  ) {
    final typed = _numbers(inputString ?? '');
    // A day whose three numbers cannot be taken for each other.
    final order = _numbers(
      localizations.formatCompactDate(DateTime(2033, 11, 22)),
    );
    if (typed == null || order == null) return null;
    final year = typed[order.indexWhere((number) => number % 100 == 33)];
    final month = typed[order.indexOf(11)];
    final day = typed[order.indexOf(22)];
    final date = DateTime(year, month, day);
    return date.year == year && date.month == month && date.day == day
        ? date
        : null;
  }

  List<int>? _numbers(String text) {
    final match = _typed.firstMatch(FqDigitsFormatter.normalize(text));
    if (match == null) return null;
    final numbers = <int>[
      for (var i = 1; i <= 3; i++) ?int.tryParse(match[i]!),
    ];
    return numbers.length == 3 ? numbers : null;
  }
}
