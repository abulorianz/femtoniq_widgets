import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Long enough to go over more than one line on a phone.
const String _long = 'اسم طويل جدا حتى يبين إذا ينقص منه شي';

/// Every widget of the package, with what is hardest to fit.
final Map<String, Widget Function()> _widgets = <String, Widget Function()>{
  for (final variant in FqButtonVariant.values)
    'button ${variant.name}': () => FqButton(
      label: _long,
      icon: Icons.add,
      variant: variant,
      onPressed: () {},
    ),
  'button pair': () => FqButtonPair(
    first: FqButton(label: _long, expand: true, onPressed: () {}),
    second: FqButton(label: _long, expand: true, onPressed: () {}),
  ),
  'segmented': () => FqSegmented<int>(
    label: _long,
    options: const <(int, String)>[(1, 'شهري'), (2, 'سنوي'), (3, 'مدى الحياة')],
    selected: 1,
    errorText: _long,
    onChanged: (_) {},
  ),
  'choice tile': () => FqChoiceTile(
    label: _long,
    detail: _long,
    leading: const Icon(Icons.place_outlined),
    trailing: const Text('214'),
    selected: true,
    onTap: () {},
  ),
  'filter chip': () =>
      FqFilterChip(label: 'مفتوحة · 31', selected: true, onSelected: (_) {}),
  'switch card': () => FqSwitchCard(
    title: _long,
    subtitle: _long,
    icon: Icons.notifications_outlined,
    value: true,
    onChanged: (_) {},
  ),
  'choice bar': () => FqChoiceBar<int>(
    options: const <(int, String)>[(1, 'بلا'), (2, 'مبلغ')],
    selected: 1,
    onSelected: (_) {},
  ),
  'switch row': () =>
      FqSwitchRow(label: _long, info: _long, value: true, onChanged: (_) {}),
  for (final isActive in <bool>[false, true])
    'filter row ${isActive ? 'active' : 'idle'}': () => FqFilterRow(
      title: _long,
      value: _long,
      icon: Icons.tune,
      active: isActive,
      onTap: () {},
    ),
  'text field': () => FqTextField(
    label: 'المبلغ',
    number: FqNumberKind.money,
    initialValue: '125000000',
    suffixText: 'IQD',
    mandatory: true,
    errorText: _long,
    onChanged: (_) {},
  ),
  'field': () => FqField(
    label: _long,
    optionalLabel: _long,
    prefixIcon: Icons.person_outline,
    errorText: _long,
    onChanged: (_) {},
  ),
  'code field': () =>
      FqCodeField(label: _long, length: 8, errorText: _long, onChanged: (_) {}),
  'passcode field': () => FqPasscodeField(
    label: 'الرمز',
    showLabel: 'إظهار',
    hideLabel: 'إخفاء',
    errorText: 'غلط',
    onChanged: (_) {},
  ),
  'combo box': () => FqComboBox<int>(
    label: 'المدينة',
    options: const <(int, String)>[(1, 'بغداد')],
    value: 1,
    searchLabel: 'بحث',
    emptyLabel: 'ماكو',
    errorText: _long,
    mandatory: true,
    onChanged: (_) {},
  ),
  'date field': () => FqDateField(
    label: 'اليوم',
    value: DateTime(2027),
    format: (_) => '2027-01-01',
    firstDate: DateTime(2026),
    lastDate: DateTime(2028),
    onChanged: (_) {},
  ),
  'appearance field': () => FqAppearanceField(
    label: _long,
    colors: const <(Color, String)>[(Color(0xFF1F6FEB), 'أزرق')],
    icons: const <(IconData, String)>[(Icons.star_outline, 'نجمة')],
    selectedColor: const Color(0xFF1F6FEB),
    selectedIcon: Icons.star_outline,
    onColor: (_) {},
    onIcon: (_) {},
  ),
  'list item': () => FqListItem(
    leading: const FqAvatar.text('علي حسين'),
    content: const FqListContent(
      title: _long,
      titleMaxLines: null,
      subtitle: _long,
      subtitleMaxLines: null,
      archivedLabel: 'مؤرشف',
      note: _long,
    ),
    trailing: const FqListTrailing(headline: '125,000,000', subHeadline: _long),
    footer: FqButton(label: _long, onPressed: () {}),
    onTap: () {},
  ),
  'list header': () => FqListHeader(
    countLabel: '214',
    filters: <Widget>[
      FqFilterChip(label: 'مفتوحة', selected: true, onSelected: (_) {}),
    ],
    clearLabel: 'مسح',
    onClearAll: () {},
  ),
  for (final tone in FqTone.values) ...<String, Widget Function()>{
    'pill ${tone.name}': () => FqPill(label: _long, tone: tone),
    'info box ${tone.name}': () =>
        FqInfoBox(title: 'عنوان:', text: _long, tone: tone),
    'action tile ${tone.name}': () => FqActionTile(
      label: _long,
      note: _long,
      icon: Icons.add,
      tone: tone,
      onTap: () {},
    ),
  },
  'section card': () => FqSectionCard(
    title: _long,
    caption: _long,
    action: FqButton(
      label: 'إضافة',
      variant: FqButtonVariant.text,
      onPressed: () {},
    ),
    child: const Text(_long),
  ),
  'settings group': () => FqSettingsGroup(
    title: _long,
    children: <Widget>[
      FqSettingsRow(
        icon: Icons.language,
        label: _long,
        value: _long,
        onTap: () {},
      ),
    ],
  ),
  'empty view': () => FqEmptyView(
    icon: Icons.inbox_outlined,
    title: _long,
    message: _long,
    actionLabel: _long,
    onAction: () {},
  ),
  'error view': () => FqErrorView(
    title: _long,
    message: _long,
    retryLabel: _long,
    onRetry: () {},
  ),
  'meter row': () => const FqMeterRow(
    label: _long,
    value: '125,000,000',
    share: 0.5,
    caption: _long,
  ),
  'split bar': () => FqSplitBar(
    parts: <FqSplitPart>[
      FqSplitPart(
        label: _long,
        value: '125,000,000',
        share: 1,
        hue: FqHue.primary,
        onTap: () {},
      ),
    ],
  ),
  'stat card': () => FqStatCard(
    label: 'العدد',
    value: '125',
    unit: 'kg',
    caption: 'اليوم',
    icon: Icons.tag,
    onTap: () {},
  ),
  'tile grid': () => FqTileGrid(
    children: <Widget>[
      for (var i = 0; i < 6; i++)
        FqPlaceTile(
          label: 'مكان باسم طويل',
          icon: Icons.place,
          selected: i == 0,
          badge: 120,
          onTap: () {},
        ),
    ],
  ),
  'two panes': () => const FqTwoPanes(
    start: FqInfoBox(text: _long),
    end: FqInfoBox(text: _long),
  ),
  'balanced text': () => const FqBalancedText(_long),
  'end row': () =>
      FqEndRow(content: const Text(_long), end: const Text('125,000,000')),
};

/// What a screen reader finds pressed without a name. It is moved as it was, and
/// leaves this list with its fix.
const Set<String> _unnamed = <String>{'combo box'};

void main() {
  for (final MapEntry(key: name, value: build) in _widgets.entries) {
    testWidgets('$name fits every screen, direction, theme and text size', (
      tester,
    ) async {
      for (final size in viewports) {
        for (final direction in TextDirection.values) {
          for (final scale in <double>[1, 2]) {
            for (final theme in <ThemeData>[lightTheme, darkTheme]) {
              final reason =
                  '$size ${direction.name} x$scale ${theme.brightness.name}';
              await pumpIn(
                tester,
                SingleChildScrollView(
                  padding: const EdgeInsets.all(FqSpacing.s4),
                  child: build(),
                ),
                size: size,
                direction: direction,
                scale: scale,
                theme: theme,
              );
              expect(tester.takeException(), isNull, reason: reason);
              expect(cutTexts(tester), isEmpty, reason: reason);
            }
          }
        }
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(
          tester,
          _unnamed.contains(name)
              ? doesNotMeetGuideline(labeledTapTargetGuideline)
              : meetsGuideline(labeledTapTargetGuideline),
        );
      }
    });
  }
}
