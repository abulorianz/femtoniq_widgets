import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget _host(Widget child, {ThemeData? theme, bool reduceMotion = false}) =>
    MaterialApp(
      theme: theme ?? lightTheme,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Directionality(textDirection: TextDirection.rtl, child: child),
      ),
    );

Widget _page({VoidCallback? onBack, VoidCallback? onAdd}) => FqStandardPage(
  header: FqPageHeader(
    eyebrow: 'فرع حي الجامعة — الشارع التجاري الطويل جدًا',
    title: 'الطلبات في هذا المكان وما حوله',
    onBack: onBack,
    backTooltip: 'رجوع',
    actions: <Widget>[
      FqBarAction(
        icon: Icons.receipt_long_outlined,
        tooltip: 'الإرسال',
        onPressed: () {},
      ),
    ],
  ),
  action: FqPageAction(
    label: 'إضافة طلب',
    icon: Icons.person_add_alt,
    onPressed: onAdd,
  ),
  backToTopTooltip: 'العودة إلى الأعلى',
  bodyBuilder: (context, controller) => ListView.builder(
    controller: controller,
    itemCount: 100,
    itemBuilder: (_, index) => SizedBox(height: 60, child: Text('صف $index')),
  ),
);

double _opacityOf(WidgetTester tester, Finder child) => tester
    .widget<AnimatedOpacity>(
      find.ancestor(of: child, matching: find.byType(AnimatedOpacity)).first,
    )
    .opacity;

void main() {
  group('the page header', () {
    testWidgets('shows the line above the title, the title and the back', (
      tester,
    ) async {
      var backs = 0;
      await tester.pumpWidget(_host(_page(onBack: () => backs++)));

      expect(find.textContaining('فرع حي الجامعة'), findsOneWidget);
      expect(find.textContaining('الطلبات'), findsOneWidget);
      await tester.tap(find.byTooltip('رجوع'));
      expect(backs, 1);
      expect(find.byTooltip('الإرسال'), findsOneWidget);
    });

    testWidgets('has no back button without one', (tester) async {
      await tester.pumpWidget(_host(_page()));
      expect(find.byTooltip('رجوع'), findsNothing);
    });

    testWidgets('is the app bar, with the other actions by name behind '
        '«more»', (tester) async {
      var forms = 0;
      await tester.pumpWidget(
        _host(
          FqStandardPage(
            header: FqPageHeader(
              eyebrow: 'فرع حي الجامعة',
              title: 'الطلبات',
              menuTooltip: 'المزيد',
              menu: <FqMenuItem>[
                FqMenuItem(
                  label: 'التقرير الشهري',
                  icon: Icons.price_change_outlined,
                  onPressed: () => forms++,
                ),
                const FqMenuItem(
                  label: 'إرسال الطلبات',
                  icon: Icons.receipt_long_outlined,
                  onPressed: null,
                ),
              ],
            ),
            bodyBuilder: (context, controller) => const SizedBox.shrink(),
          ),
        ),
      );
      expect(find.byType(FqAppBar), findsOneWidget);
      expect(find.text('التقرير الشهري'), findsNothing);
      await tester.tap(find.byTooltip('المزيد'));
      await tester.pumpAndSettle();
      expect(find.text('إرسال الطلبات'), findsOneWidget);
      await tester.tap(find.text('التقرير الشهري'));
      await tester.pumpAndSettle();
      expect(forms, 1);
    });

    testWidgets('searches in the bar: the button opens a field in place of '
        'the title, and the close mark hides it', (tester) async {
      final typed = <String>[];
      var opens = 0;
      var closes = 0;
      Widget page({required bool open}) => _host(
        FqStandardPage(
          header: FqPageHeader(
            title: 'الطلبات',
            actions: <Widget>[
              FqBarAction(
                icon: Icons.tune_rounded,
                tooltip: 'تصفية',
                marked: true,
                onPressed: () {},
              ),
            ],
            search: FqAppBarSearch(
              open: open,
              text: open ? '12' : '',
              hintText: 'اسم أو شارع',
              openTooltip: 'بحث',
              closeTooltip: 'إغلاق البحث',
              onOpen: () => opens++,
              onClose: () => closes++,
              onChanged: typed.add,
            ),
          ),
          bodyBuilder: (context, controller) => const SizedBox.shrink(),
        ),
      );

      await tester.pumpWidget(page(open: false));
      expect(find.text('الطلبات'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      // A filter other than the default marks its button.
      expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isTrue);
      await tester.tap(find.byTooltip('بحث'));
      expect(opens, 1);

      await tester.pumpWidget(page(open: true));
      await tester.pump();
      expect(find.text('الطلبات'), findsNothing);
      expect(find.byTooltip('تصفية'), findsNothing);
      expect(find.text('12'), findsOneWidget);
      // An Arabic keyboard's digits come out 0–9.
      await tester.enterText(find.byType(TextField), '١٣');
      expect(typed, <String>['13']);
      expect(find.text('13'), findsOneWidget);
      await tester.tap(find.byTooltip('إغلاق البحث'));
      expect(closes, 1);

      await tester.pumpWidget(page(open: false));
      expect(find.byType(TextField), findsNothing);
      expect(find.byTooltip('تصفية'), findsOneWidget);
    });
  });

  group('the floating action', () {
    testWidgets('hides scrolling down and comes back scrolling up', (
      tester,
    ) async {
      var adds = 0;
      await tester.pumpWidget(_host(_page(onAdd: () => adds++)));
      final action = find.text('إضافة طلب');
      expect(_opacityOf(tester, action), 1);

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, action), 0);

      await tester.drag(find.byType(ListView), const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, action), 1);
      await tester.tap(action);
      expect(adds, 1);
    });

    testWidgets('back to top shows after scrolling far and goes up', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_page()));
      final toTop = find.byTooltip('العودة إلى الأعلى');
      expect(_opacityOf(tester, toTop), 0);

      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();
      expect(find.text('صف 0'), findsNothing);
      expect(_opacityOf(tester, toTop), 1);

      await tester.tap(toTop);
      await tester.pumpAndSettle();
      expect(find.text('صف 0'), findsOneWidget);
      expect(_opacityOf(tester, toTop), 0);
      expect(_opacityOf(tester, find.text('إضافة طلب')), 1);
    });

    testWidgets('moves without animation under reduced motion', (tester) async {
      await tester.pumpWidget(_host(_page(), reduceMotion: true));
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pump();
      expect(_opacityOf(tester, find.text('إضافة طلب')), 0);
      await tester.tap(find.byTooltip('العودة إلى الأعلى'));
      await tester.pump();
      expect(find.text('صف 0'), findsOneWidget);
    });
  });

  for (final (name, theme) in <(String, ThemeData)>[
    ('light', lightTheme),
    ('dark', darkTheme),
  ]) {
    for (final viewport in viewports) {
      testWidgets('renders cleanly $name at '
          '${viewport.width.toInt()}x${viewport.height.toInt()}', (
        tester,
      ) async {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_host(_page(onBack: () {}), theme: theme));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
