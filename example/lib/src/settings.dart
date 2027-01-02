import 'package:material_ui/material_ui.dart';

/// What the menu of each page changes.
@immutable
class Settings {
  const Settings({
    this.isArabic = true,
    this.isDark = false,
    this.isLarge = false,
  });

  final bool isArabic;
  final bool isDark;

  /// Twice the text size.
  final bool isLarge;

  Settings copyWith({bool? isArabic, bool? isDark, bool? isLarge}) => Settings(
    isArabic: isArabic ?? this.isArabic,
    isDark: isDark ?? this.isDark,
    isLarge: isLarge ?? this.isLarge,
  );
}

/// The [arabic] or the [english] words, as the app's language is. An app would
/// keep its texts in files; an example is easier to read with them in place.
String tr(BuildContext context, String arabic, String english) =>
    Localizations.localeOf(context).languageCode == 'ar' ? arabic : english;
