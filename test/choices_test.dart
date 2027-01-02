import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget _host(Widget child, {ThemeData? theme, bool reduceMotion = false}) =>
    MaterialApp(
      theme: theme ?? lightTheme,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );

void main() {
  testWidgets('a filter chip selects, and a removable one removes', (
    tester,
  ) async {
    bool? selected;
    var removed = 0;
    await tester.pumpWidget(
      _host(
        FqFilterChip(
          label: 'مفتوحة · 31',
          selected: false,
          onSelected: (value) => selected = value,
          onDeleted: () => removed++,
          deleteTooltip: 'إزالة الفلتر',
        ),
      ),
    );
    await tester.tap(find.text('مفتوحة · 31'));
    expect(selected, isTrue);
    await tester.tap(find.byTooltip('إزالة الفلتر'));
    expect(removed, 1);
  });

  testWidgets('the whole switch card toggles it', (tester) async {
    bool? value;
    await tester.pumpWidget(
      _host(
        FqSwitchCard(
          title: 'نفس النموذج للكل',
          value: false,
          onChanged: (next) => value = next,
        ),
      ),
    );
    await tester.tap(find.text('نفس النموذج للكل'));
    expect(value, isTrue);
  });

  testWidgets('a choice tile checks the current choice and reports a tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        Column(
          children: <Widget>[
            FqChoiceTile(label: 'بالاسم', selected: true, onTap: () => taps++),
            FqChoiceTile(
              label: 'بالمسار',
              selected: false,
              onTap: () => taps++,
            ),
          ],
        ),
      ),
    );
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.text('بالمسار'));
    expect(taps, 1);
  });

  testWidgets('a segmented choice reports the tapped option', (tester) async {
    int? picked;
    await tester.pumpWidget(
      _host(
        FqSegmented<int>(
          label: 'الخصم',
          options: const <(int, String)>[(0, 'بدون'), (1, 'مبلغ'), (2, 'نسبة')],
          selected: 0,
          onChanged: (value) => picked = value,
        ),
      ),
    );
    expect(find.text('الخصم'), findsOneWidget);
    await tester.tap(find.text('نسبة'));
    expect(picked, 2);
  });

  for (final (scale, stacked) in <(double, bool)>[(1, false), (2, true)]) {
    testWidgets('a segmented choice keeps its words whole at text x$scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final picked = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          theme: lightTheme,
          home: Scaffold(
            body: FqSegmented<int>(
              label: 'مصدر البيانات',
              options: const <(int, String)>[
                (1, 'نسخة احتياطية'),
                (2, 'Excel أو CSV'),
              ],
              selected: 1,
              onChanged: picked.add,
            ),
          ),
        ),
      );
      final first = tester.getRect(find.text('نسخة احتياطية'));
      final second = tester.getRect(find.text('Excel أو CSV'));
      expect(second.top >= first.bottom, stacked);
      // The test font is far wider than ours, so side by side it is the
      // layout alone that is checked.
      for (final label in <String>[
        if (stacked) ...<String>['نسخة احتياطية', 'Excel أو CSV'],
      ]) {
        final drawn = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        );
        expect(drawn.didExceedMaxLines, isFalse, reason: label);
      }
      await tester.tap(find.text('Excel أو CSV'));
      expect(picked, <int>[2]);
    });
  }

  testWidgets('options stand beside each other while each has room, and one '
      'above the other once a word has none', (tester) async {
    for (final (scale, isStacked) in <(double, bool)>[(1, false), (3, true)]) {
      await pumpIn(
        tester,
        scale: scale,
        Scaffold(
          body: Center(
            child: FqSegmented<int>(
              label: 'الخصم',
              options: const <(int, String)>[
                (0, 'بدون'),
                (1, 'مبلغ'),
                (2, 'بالنسبة'),
              ],
              selected: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final first = tester.getCenter(find.text('بدون'));
      final last = tester.getCenter(find.text('بالنسبة'));
      expect(first.dy != last.dy, isStacked, reason: 'at $scale');
      expect(first.dx == last.dx, isStacked, reason: 'at $scale');
      expect(tester.takeException(), isNull);
    }
  });
}
