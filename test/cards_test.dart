import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget _host(Widget child, {bool scroll = true, bool reduceMotion = false}) =>
    MaterialApp(
      theme: lightTheme,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Scaffold(
            body: scroll ? SingleChildScrollView(child: child) : child,
          ),
        ),
      ),
    );

void main() {
  test('avatar initials take the first letter of two words', () {
    expect(FqAvatar.initials('علي حسين كاظم'), 'عح');
    expect(FqAvatar.initials('  سعد '), 'س');
    expect(FqAvatar.initials(''), '');
  });

  testWidgets('stat card reads value, unit and caption', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        Center(
          child: SizedBox(
            width: 160,
            child: FqStatCard(
              label: 'عدد الطلبات',
              value: '18',
              unit: 'kg',
              caption: 'من 6 أشخاص',
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    );
    expect(find.text('18 kg', findRichText: true), findsOneWidget);
    expect(find.text('من 6 أشخاص'), findsOneWidget);
    await tester.tap(find.text('عدد الطلبات'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('avatar shows an icon when given one', (tester) async {
    await tester.pumpWidget(
      _host(
        const Center(
          child: Row(
            children: <Widget>[
              FqAvatar.text('علي حسين'),
              FqAvatar.icon(Icons.bolt, archived: true),
            ],
          ),
        ),
      ),
    );
    expect(find.text('عح'), findsOneWidget);
    expect(find.byIcon(Icons.bolt), findsOneWidget);
  });

  testWidgets('an info box shows its title before its text', (tester) async {
    await tester.pumpWidget(
      _host(const FqInfoBox(title: 'تنبيه:', text: 'نص الملاحظة')),
    );
    expect(find.text('تنبيه: نص الملاحظة', findRichText: true), findsOneWidget);
  });

  testWidgets('the empty view keeps still when motion is reduced', (
    tester,
  ) async {
    var acted = 0;
    await tester.pumpWidget(
      _host(
        FqEmptyView(
          icon: Icons.people_outline,
          title: 'لا توجد عناصر',
          message: 'أضف أول عنصر.',
          actionLabel: 'إضافة عنصر',
          onAction: () => acted++,
        ),
        reduceMotion: true,
      ),
    );
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
    await tester.tap(find.text('إضافة عنصر'));
    expect(acted, 1);
  });

  testWidgets('the error view retries', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      _host(
        FqErrorView(
          title: 'تعذّر التحميل',
          message: 'حاول مرة أخرى.',
          retryLabel: 'إعادة المحاولة',
          onRetry: () => retried++,
        ),
      ),
    );
    await tester.tap(find.text('إعادة المحاولة'));
    expect(retried, 1);
  });

  testWidgets('a section card names its group as a heading, and goes on with '
      'its action below it where both do not fit', (tester) async {
    for (final (width, isBelow) in <(double, bool)>[
      (600, false),
      (320, true),
    ]) {
      await pumpIn(
        tester,
        FqSectionCard(
          title: 'the name of this group',
          action: const SizedBox(width: 160, height: 20, key: Key('action')),
          child: const SizedBox(height: 40),
        ),
        size: Size(width, 800),
        direction: TextDirection.ltr,
      );
      final title = tester.getRect(find.text('the name of this group'));
      final action = tester.getRect(find.byKey(const Key('action')));
      expect(action.top >= title.bottom, isBelow, reason: '$width');
    }
    expect(
      tester.getSemantics(find.text('the name of this group')),
      isSemantics(isHeader: true),
    );
  });

  testWidgets('a settings row opens, and says what is kept', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        FqSettingsGroup(
          title: 'group',
          children: <Widget>[
            FqSettingsRow(
              icon: Icons.language,
              label: 'language',
              value: 'kept',
              onTap: () => taps++,
            ),
            const FqSettingsRow(icon: Icons.lock, label: 'off', onTap: null),
          ],
        ),
      ),
    );
    expect(find.byType(Divider), findsOneWidget);
    await tester.tap(find.text('kept'));
    await tester.tap(find.text('off'));
    expect(taps, 1);
  });

  testWidgets('a meter is as long as its share, and never longer than the '
      'whole', (tester) async {
    for (final (share, part) in <(double, double)>[
      (-1, 0),
      (0.25, 0.25),
      (7, 1),
    ]) {
      await pumpIn(
        tester,
        FqMeterRow(label: 'name', value: '1', share: share),
        size: const Size(400, 800),
      );
      final bar = tester.getRect(find.byType(FractionallySizedBox));
      final fill = tester.getRect(
        find.descendant(
          of: find.byType(FractionallySizedBox),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(fill.width, closeTo(bar.width * part, 0.5));
      // It grows from where the line starts.
      expect(fill.right, bar.right);
    }
  });

  testWidgets('a message over a wide box keeps its lines short', (
    tester,
  ) async {
    final words = List<String>.filled(60, 'sentence').join(' ');
    await pumpIn(tester, FqInfoBox(text: words), size: const Size(1900, 800));
    expect(tester.getSize(find.byType(FqInfoBox)).width, 1900);
    expect(tester.getSize(find.text(words)).width, lessThan(560));
  });
}
