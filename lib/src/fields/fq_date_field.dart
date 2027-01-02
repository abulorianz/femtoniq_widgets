import 'package:material_ui/material_ui.dart';

import '../text/fq_calendar.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_typography.dart';
import 'fq_form_errors.dart';
import 'fq_text_field.dart';

/// A day picked from the calendar. It holds a day and no time. The app holds
/// the value.
class FqDateField extends StatelessWidget {
  /// A day for [label].
  const FqDateField({
    required this.label,
    required this.value,
    required this.format,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.hint,
    this.helperText,
    this.errorText,
    this.clearLabel,
    super.key,
  });

  /// What is filled in, in a word or two.
  final String label;

  /// The day picked, or null for none.
  final DateTime? value;

  /// Turns the day into text in the app's language and digits.
  final String Function(DateTime day) format;

  /// `null` only after [clearLabel]'s button.
  final ValueChanged<DateTime?> onChanged;

  /// The first day that can be picked.
  final DateTime firstDate;

  /// The last day that can be picked.
  final DateTime lastDate;

  /// Shown in place of the value while there is none.
  final String? hint;

  /// What helps with it, under the field. [errorText] takes its place.
  final String? helperText;

  /// What is wrong with it, said whole. Null while nothing is.
  final String? errorText;

  /// Shows a clear button when set and a day is picked.
  final String? clearLabel;

  Future<void> _pick(BuildContext context) async {
    final now = DateUtils.dateOnly(DateTime.now());
    final start = value ?? now;
    final initial = start.isBefore(firstDate)
        ? firstDate
        : (start.isAfter(lastDate) ? lastDate : start);
    final localizations = MaterialLocalizations.of(context);
    const calendar = FqCalendar();
    String write(DateTime day) =>
        calendar.formatCompactDate(day, localizations);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: label,
      calendarDelegate: calendar,
      // Flutter says that a typed day is wrong, and not what would be right.
      errorFormatText:
          '${localizations.invalidDateFormatLabel}\n'
          '${calendar.dateHelpText(localizations)}',
      errorInvalidText:
          '${localizations.dateOutOfRangeLabel}\n'
          '${write(firstDate)} – ${write(lastDate)}',
      // Its days stand in cells of one size: a larger text would cut the second
      // digit, and 17 would read as 1. With a smaller one Flutter shrinks the
      // dialog and not what is in it, which squeezes the field.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 1,
        maxScaleFactor: 1.3,
        child: _withRoom(context, child!),
      ),
    );
    if (picked != null) {
      onChanged(DateUtils.dateOnly(picked));
    }
  }

  /// Makes room in the typing mode, whose parts have a fixed height.
  ///
  /// On a phone on its side its head is low and narrow, and Flutter writes it in
  /// `headlineSmall` whatever the theme of the calendar says: in its own size
  /// the month would be cut. The field is lower, for the two lines of a message.
  Widget _withRoom(BuildContext context, Widget child) {
    final theme = Theme.of(context);
    final texts = theme.textTheme;
    final calendar = theme.datePickerTheme;
    final field =
        calendar.inputDecorationTheme ?? const InputDecorationThemeData();
    return Theme(
      data: theme.copyWith(
        textTheme: texts.copyWith(
          headlineSmall: texts.headlineSmall?.copyWith(
            fontSize: FqTypography.heading.fontSize,
            height: FqTypography.heading.height,
          ),
        ),
        datePickerTheme: calendar.copyWith(
          inputDecorationTheme: InputDecorationTheme(
            data: field.copyWith(
              contentPadding: const EdgeInsets.all(FqSpacing.s3),
            ),
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final day = value;
    final clear = clearLabel;
    return FqErrorAnchor(
      hasError: errorText != null,
      child: Semantics(
        container: true,
        button: true,
        value: day == null ? null : format(day),
        child: InkWell(
          borderRadius: FqRadii.smAll,
          onTap: () => _pick(context),
          child: InputDecorator(
            isEmpty: day == null,
            decoration: fqInputDecoration(
              context,
              label: label,
              errorText: errorText,
              suffixIcon: clear != null && day != null
                  ? IconButton(
                      tooltip: clear,
                      icon: const Icon(Icons.close),
                      onPressed: () => onChanged(null),
                    )
                  : Icon(Icons.calendar_today_outlined, color: colors.muted),
            ).copyWith(hintText: hint, helperText: helperText),
            child: ExcludeSemantics(
              child: Text(day == null ? '' : format(day)),
            ),
          ),
        ),
      ),
    );
  }
}
