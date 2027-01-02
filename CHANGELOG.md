## 0.1.0-dev

Not published. The widgets arrive group by group before 0.1.0. So far:

- `FqTheme`, `FqColors` and `FqTypography`: a theme from the app's own colors and font.
- `FqSpacing`, `FqRadii`, `FqSizes` and `FqSizeClass`.
- Buttons: `FqButton`, `FqButtonPair`.
- Choices: `FqSegmented`, `FqChoiceTile`, `FqFilterChip`, `FqFilterRow`, `FqChoiceBar`, `FqSwitchCard`, `FqSwitchRow`.
- Layout: `FqFlow`, `FqFormColumns`, `FqAdaptiveColumns`, `FqEndRow`.
- Text: `FqBalancedText`, `FqDigitsFormatter`, `FqNumberFormatter`, `fqTextDirection`.
- `FqTone`, `FqHue` and `FqShake`.
- Fields: `FqTextField`, `FqField`, `FqMoneyField`, `FqDateField`, `FqCodeField`, `FqPasscodeField`, `FqComboBox`, `FqAppearanceField`, and `FqFormErrors` to reach the first wrong one.
- `FqIpv4Formatter`.
- Lists: `FqListItem` with its content, end and swipes, and `FqListHeader`.
- Cards: `FqSectionCard`, `FqSettingsGroup`, `FqStatCard`, `FqInfoBox`, and `FqActionTile`.
- Small marks and bars: `FqAvatar`, `FqPill`, `FqMeterRow`, `FqSplitBar`.
- States: `FqEmptyView`, `FqErrorView`, `FqShimmer` with `FqSkeletonBlock`.
- Dialogs: `FqDialogs` for a confirmation, a notice, a choice, a text, a secret, values to copy, and sheets; `FqSnack` for a message.
- Pages: `FqAppShell` with a side menu, a rail or a bottom bar, `FqAppBar`, `FqPageHeader`, `FqStandardPage`, `FqTwoPanes`, and `FqTileGrid`.
- Fixed before the first release: what a screen reader hears and can press, a combo box that opened while it was off, fields that a refused save did not reach, a long figure that was cut, secrets that a keyboard could learn, a bottom bar that marked the wrong place, and a page without an action that had no way back to the top.
- Fixed too: a calendar that showed one digit of a day at a large text size, a list of several choices that built every row and hid its button, a mark that could not be seen on a filter, and odd input that stopped a page.
- Fixed in a third review: cards of one height that cut their words, a dialog that left an object in memory for every frame it opened in, choices that arrived after their list was opened, a form without groups, and a first value that was not written as a typed one.
- `FqPasscodeField` has two looks, `FqPasscodeLook.field` and `FqPasscodeLook.boxes`. The first is the one it has unless told otherwise, and now looks like the other fields.
- The field of a dialog looks like a field on a page.
- `FqCodeField.autofocus`, to leave the cursor where it is.
- An example that shows every widget, in Arabic and English, light and dark.
- Fixed: in an app without a font of its own, buttons had another font than the page.
- Fixed: the Arabic calendar wrote `١٥` in its head over days written `15`, and refused every date that was typed in it.
- A date is typed without its marks, `20012027`, since the number keys of many phones have none.
- Fixed: with the phone's text set small, the calendar squeezed its days, and its field under a message.
- Fixed: on a phone on its side the head of the calendar cut its month while a date was typed.
- Fixed: the empty field of the Arabic calendar asked for `yyyy/mm/dd` and took the day first.
- A date that is refused says what is taken: the order of its parts, or the first and the last day.
