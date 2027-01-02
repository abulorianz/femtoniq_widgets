import 'package:material_ui/material_ui.dart';

/// The type scale.
///
/// A style names no font and no color: both come from the theme, where the app
/// put them. Amounts use figures of one width, so that they line up in a list.
abstract final class FqTypography {
  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// The one amount a page is about.
  static const TextStyle amountHero = TextStyle(
    fontSize: 44,
    height: 58 / 44,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );

  /// A total.
  static const TextStyle amountTotal = TextStyle(
    fontSize: 36,
    height: 47 / 36,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );

  /// The figure of a small card.
  static const TextStyle amountStat = TextStyle(
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );

  /// The title of a page.
  static const TextStyle title = TextStyle(
    fontSize: 26,
    height: 34 / 26,
    fontWeight: FontWeight.w600,
  );

  /// The heading of a section or a row.
  static const TextStyle heading = TextStyle(
    fontSize: 17,
    height: 26 / 17,
    fontWeight: FontWeight.w600,
  );

  /// Running text.
  static const TextStyle body = TextStyle(
    fontSize: 14,
    height: 22 / 14,
    fontWeight: FontWeight.w400,
  );

  /// The words of a button or above a field.
  static const TextStyle label = TextStyle(
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w500,
  );

  /// A note under something else.
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 18 / 12,
    fontWeight: FontWeight.w400,
  );

  /// Navigation labels and pills: the smallest size there is, heavier than a
  /// [caption] of it.
  static const TextStyle micro = TextStyle(
    fontSize: 12,
    height: 18 / 12,
    fontWeight: FontWeight.w500,
  );

  /// The size a field's label is given while it floats over the field.
  ///
  /// Material draws it at three quarters of its size, so this is what comes out
  /// as [caption].
  static const double floatingLabelSize = 12 / 0.75;

  /// The scale as Material's text theme, in [ink] and, for notes, [muted].
  static TextTheme textTheme({required Color ink, required Color muted}) {
    return TextTheme(
      displayLarge: amountHero.copyWith(color: ink),
      displayMedium: amountTotal.copyWith(color: ink),
      headlineSmall: title.copyWith(color: ink),
      titleLarge: amountStat.copyWith(color: ink),
      titleMedium: heading.copyWith(color: ink),
      titleSmall: label.copyWith(color: ink),
      bodyLarge: body.copyWith(color: ink),
      bodyMedium: body.copyWith(color: ink),
      bodySmall: caption.copyWith(color: muted),
      labelLarge: label.copyWith(color: ink),
      labelMedium: caption.copyWith(color: muted),
      labelSmall: micro.copyWith(color: muted),
    );
  }
}
