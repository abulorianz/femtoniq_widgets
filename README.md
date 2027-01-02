# femtoniq_widgets

Flutter widgets for business apps: buttons, fields, lists, cards, dialogs and page
layouts. Right to left and left to right, light and dark, phone and desktop, with your
own colors and your own font.

**0.1.0 is not on pub.dev yet.**

![Buttons, lists, cards and choices in Arabic, light](https://raw.githubusercontent.com/abulorianz/femtoniq_widgets/main/screenshots/arabic.png)

![Fields, lists, cards and a sheet in English, dark](https://raw.githubusercontent.com/abulorianz/femtoniq_widgets/main/screenshots/english_dark.png)

The pictures are of the [example](https://github.com/abulorianz/femtoniq_widgets/tree/main/example),
which shows every widget. Their font is IBM Plex Sans Arabic; the package ships none.

Created by [abu_lorianz](https://github.com/abulorianz) at
[FEMTONIQ](https://femtoniq.com).

## Start

```sh
flutter pub add femtoniq_widgets
```

The package has no colors of its own. Give it yours once for each theme:

```dart
import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

MaterialApp(
  theme: FqTheme.from(
    brightness: Brightness.light,
    colors: lightColors, // an FqColors
    fontFamily: 'Your Font', // or none, for the font of the platform
  ),
  darkTheme: FqTheme.from(brightness: Brightness.dark, colors: darkColors),
  home: const OrdersPage(),
)
```

Two sets of colors to start from are in
[`example/lib/src/colors.dart`](https://github.com/abulorianz/femtoniq_widgets/blob/main/example/lib/src/colors.dart).
An app with a theme of its own can add an `FqColors` to `ThemeData.extensions` instead.

It uses Material from
[`material_ui`](https://pub.dev/packages/material_ui), which moved out of the Flutter
SDK. Import it in place of `package:flutter/material.dart`.

## Use

```dart
Future<void> delete(BuildContext context) async {
  final isSure = await FqDialogs.confirm(
    context,
    title: 'Delete the order?',
    message: 'It cannot be brought back.',
    confirmLabel: 'Delete',
    cancelLabel: 'Cancel',
    tone: FqTone.danger,
  );
  if (!isSure || !context.mounted) return;
  // Delete it in your own code, then say so.
  FqSnack.success(context, 'The order was deleted');
}
```

```dart
FqMoneyField(
  label: 'Amount',
  unit: 'IQD',
  initialValue: '1250000', // shown as 1,250,000
  errorText: state.amountError, // the field judges nothing by itself
  onChanged: (amount) => save(amount), // '1250000', without commas
)
```

## What is in it

| | |
| --- | --- |
| Buttons | `FqButton`, `FqButtonPair`, `FqActionTile` |
| Fields | `FqField`, `FqTextField`, `FqMoneyField`, `FqDateField`, `FqPasscodeField`, `FqCodeField`, `FqComboBox`, `FqAppearanceField`, `FqFormErrors` |
| Choices | `FqSegmented`, `FqChoiceBar`, `FqChoiceTile`, `FqFilterChip`, `FqFilterRow`, `FqSwitchCard`, `FqSwitchRow` |
| Lists | `FqListItem`, `FqListHeader`, `FqSettingsGroup`, `FqAvatar` |
| Cards | `FqStatCard`, `FqSectionCard`, `FqInfoBox`, `FqPill`, `FqSplitBar`, `FqMeterRow` |
| Dialogs | `FqDialogs`, `FqSnack` |
| States | `FqEmptyView`, `FqErrorView`, `FqShimmer` |
| Pages | `FqAppShell`, `FqStandardPage`, `FqAppBar`, `FqFlow`, `FqFormColumns`, `FqTwoPanes`, `FqTileGrid` |
| Theme | `FqTheme`, `FqColors`, `FqTypography`, `FqSpacing`, `FqRadii` |

## Good to know

- **Texts are yours.** Every word, and every label for a screen reader, comes from the
  app, so it is in the app's language.
- **State is yours.** A widget shows what it is given and reports what is done. It works
  with any state management, and brings none.
- **Digits are 0–9.** A field writes them so from an Arabic or Persian keyboard too.
- **Words are not cut.** A figure that has no room gets smaller or goes to a line of its
  own. The tests draw every widget from 320 to 1920 wide, and at twice the text size.
- **Less motion** is respected where the system asks for it.

Tested by machine, on Flutter 3.47.0 and 3.50.3. A check by hand with a screen reader on
a real phone has not been done yet.

## License

BSD 3-Clause. See [LICENSE](LICENSE).
