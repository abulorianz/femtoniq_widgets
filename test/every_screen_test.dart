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
  'balanced text': () => const FqBalancedText(_long),
  'end row': () =>
      FqEndRow(content: const Text(_long), end: const Text('125,000,000')),
};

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
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
    });
  }
}
