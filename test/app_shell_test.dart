import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget _host(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? lightTheme,
  home: Directionality(textDirection: TextDirection.rtl, child: child),
);

const _places = <FqDestination>[
  FqDestination(
    label: 'الرئيسية',
    icon: Icons.home_outlined,
    shortcut: 'F1',
    inBottomBar: true,
  ),
  FqDestination(
    label: 'الطلبات',
    icon: Icons.people_outline,
    inBottomBar: true,
  ),
  FqDestination(label: 'الأسعار', icon: Icons.sell_outlined),
];

Widget _shell(ValueChanged<int> onSelected, {int selected = 0}) => FqAppShell(
  brand: 'الاسم',
  brandIcon: Icons.storefront,
  destinations: _places,
  selected: selected,
  onSelected: onSelected,
  navigationLabel: 'القائمة الرئيسية',
  switcher: const Text('فرع الصناعة'),
  footer: const Text('علي حسين'),
  moreDestination: const FqDestination(label: 'المزيد', icon: Icons.more_horiz),
  body: const Center(child: Text('المحتوى')),
);

Future<void> _size(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(390, 844),
    double scale = 1,
    TextDirection direction = TextDirection.rtl,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Directionality(textDirection: direction, child: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('the shell follows the approved design per width', () {
    testWidgets('side menu with site and shortcuts at 1280', (tester) async {
      await _size(tester, const Size(1280, 800));
      int? picked;
      await tester.pumpWidget(_host(_shell((i) => picked = i)));
      expect(find.text('فرع الصناعة'), findsOneWidget);
      expect(find.text('علي حسين'), findsOneWidget);
      expect(find.text('F1'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      await tester.tap(find.text('الأسعار'));
      expect(picked, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('rail without the side menu at 768', (tester) async {
      await _size(tester, const Size(768, 1024));
      int? picked;
      await tester.pumpWidget(_host(_shell((i) => picked = i)));
      expect(find.text('فرع الصناعة'), findsNothing);
      expect(find.byIcon(Icons.sell_outlined), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      await tester.tap(find.byIcon(Icons.people_outline));
      expect(picked, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom bar with «المزيد» on phones', (tester) async {
      await _size(tester, const Size(360, 800));
      int? picked;
      await tester.pumpWidget(
        _host(_shell((i) => picked = i), theme: darkTheme),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('الأسعار'), findsNothing);
      await tester.tap(find.text('الطلبات').first);
      expect(picked, 1);
      await tester.tap(find.text('المزيد').first);
      expect(picked, -1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a place off the bar selects «المزيد»', (tester) async {
      await _size(tester, const Size(390, 844));
      await tester.pumpWidget(_host(_shell((_) {}, selected: 2)));
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 2);
    });
  });

  group('large enough for a finger', () {
    testWidgets('the bar: its whole heading changes the site', (tester) async {
      var pressed = 0;
      await pump(
        tester,
        Scaffold(
          appBar: FqAppBar(
            title: const Text('الطلبات'),
            subtitle: 'فرع النور',
            onSubtitleTap: () => pressed++,
            subtitleTooltip: 'بدّل الفرع',
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.tap(find.text('الطلبات'));
      await tester.tap(find.text('فرع النور'));
      expect(pressed, 2);
      expect(tester.takeException(), isNull);
    });

    for (final size in <Size>[const Size(1280, 800), const Size(768, 1024)]) {
      testWidgets('the menu beside the page at ${size.width}', (tester) async {
        await pump(
          tester,
          FqAppShell(
            brand: 'الاسم',
            brandIcon: Icons.storefront,
            destinations: const <FqDestination>[
              FqDestination(label: 'الرئيسية', icon: Icons.home_outlined),
              FqDestination(label: 'الأسعار', icon: Icons.sell_outlined),
            ],
            selected: 0,
            onSelected: (_) {},
            navigationLabel: 'القائمة',
            body: const SizedBox(),
          ),
          size: size,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    }
  });

  testWidgets('the mark of the app is the one it gives', (tester) async {
    for (final size in const <Size>[Size(1280, 800), Size(768, 1024)]) {
      await _size(tester, size);
      await tester.pumpWidget(_host(_shell((_) {})));
      expect(find.byIcon(Icons.storefront), findsOneWidget, reason: '$size');
    }
  });

  testWidgets('what waits in a place is said on it, and never past 99', (
    tester,
  ) async {
    for (final size in const <Size>[
      Size(1280, 800),
      Size(768, 1024),
      Size(390, 844),
    ]) {
      await _size(tester, size);
      await tester.pumpWidget(
        _host(
          FqAppShell(
            brand: 'name',
            brandIcon: Icons.storefront,
            destinations: const <FqDestination>[
              FqDestination(
                label: 'first',
                icon: Icons.home,
                inBottomBar: true,
                badge: 3,
              ),
              FqDestination(
                label: 'second',
                icon: Icons.inbox,
                inBottomBar: true,
                badge: 250,
              ),
            ],
            selected: 0,
            onSelected: (_) {},
            navigationLabel: 'menu',
            body: const SizedBox(),
          ),
        ),
      );
      expect(find.text('3').hitTestable(), findsOneWidget, reason: '$size');
      expect(find.text('99+').hitTestable(), findsOneWidget, reason: '$size');
    }
  });

  testWidgets('a grid of places has three to five across', (tester) async {
    for (final (width, across) in <(double, int)>[
      (200, 3),
      (360, 4),
      (1280, 5),
    ]) {
      var picked = -1;
      await pumpIn(
        tester,
        FqTileGrid(
          children: <Widget>[
            for (var i = 0; i < 6; i++)
              FqPlaceTile(
                label: 'place $i',
                icon: Icons.place,
                selected: i == 0,
                onTap: () => picked = i,
              ),
          ],
        ),
        size: Size(width, 800),
      );
      final first = tester.getRect(find.byType(FqPlaceTile).first).top;
      final row = <int>[
        for (var i = 0; i < 6; i++)
          if (tester.getRect(find.byType(FqPlaceTile).at(i)).top == first) i,
      ];
      expect(row, hasLength(across), reason: '$width');
      await tester.tap(find.text('place 5'));
      expect(picked, 5);
    }
  });
}
