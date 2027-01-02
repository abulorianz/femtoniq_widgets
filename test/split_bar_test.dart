import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    List<FqSplitPart> parts, {
    double scale = 1,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: SizedBox(width: 320, child: FqSplitBar(parts: parts)),
        ),
      ),
    ),
  );

  /// The widths of the pieces drawn in the bar.
  List<double> pieces(WidgetTester tester) => <double>[
    for (final element
        in find
            .descendant(
              of: find.byType(ClipRRect).first,
              matching: find.byType(ColoredBox),
            )
            .evaluate())
      element.size!.width,
  ];

  testWidgets('the bar splits by share, and a small part is still seen', (
    tester,
  ) async {
    await show(tester, const <FqSplitPart>[
      FqSplitPart(
        label: 'Fuel',
        value: '7,500',
        share: 7500,
        hue: FqHue.warning,
      ),
      FqSplitPart(
        label: 'Repair',
        value: '2,500',
        share: 2500,
        hue: FqHue.primary,
      ),
      FqSplitPart(label: 'Ink', value: '1', share: 1, hue: FqHue.info),
      FqSplitPart(label: 'None', value: '0', share: 0, hue: FqHue.neutral),
    ]);
    final drawn = pieces(tester);
    expect(drawn, hasLength(3));
    expect(drawn[0] / drawn[1], closeTo(3, 0.05));
    expect(drawn[2], greaterThan(4));
    // Every part is named with its value, one that took nothing too.
    expect(find.text('None'), findsOneWidget);
    expect(find.text('7,500'), findsOneWidget);
  });

  testWidgets('nothing to split draws a plain bar', (tester) async {
    await show(tester, const <FqSplitPart>[
      FqSplitPart(label: 'Fuel', value: '0', share: 0, hue: FqHue.warning),
    ]);
    expect(pieces(tester), hasLength(1));
  });

  testWidgets('a part is pressed, read as a button, and fits a doubled '
      'text', (tester) async {
    var pressed = 0;
    final semantics = tester.ensureSemantics();
    await show(tester, scale: 2, <FqSplitPart>[
      FqSplitPart(
        label: 'Maintenance and repair',
        value: '12,350,000 IQD',
        share: 1,
        hue: FqHue.primary,
        selected: true,
        onTap: () => pressed++,
      ),
    ]);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('12,350,000 IQD'));
    expect(pressed, 1);
    expect(
      tester.getSize(find.byType(InkWell)).height,
      greaterThanOrEqualTo(FqSizes.touchMin),
    );
    semantics.dispose();
  });
}
