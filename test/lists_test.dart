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
  testWidgets('a swipe asks the caller and the row stays until the state '
      'drops it', (tester) async {
    var deletes = 0;
    await tester.pumpWidget(
      _host(
        FqListItem(
          content: const FqListContent(title: 'زينب'),
          swipe: FqSwipeActions(
            key: const ValueKey<String>('s-1'),
            end: FqSwipeAction(
              label: 'حذف',
              icon: Icons.delete_outline,
              tone: FqTone.danger,
              onTriggered: () => deletes++,
            ),
          ),
        ),
        scroll: false,
      ),
    );
    // Right to left: «end to start» is a swipe towards the left edge.
    await tester.fling(find.text('زينب'), const Offset(400, 0), 1500);
    await tester.pumpAndSettle();
    expect(deletes, 1);
    expect(find.text('زينب'), findsOneWidget);
  });

  testWidgets('both sides of a swipe call their own action', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      _host(
        FqListItem(
          content: const FqListContent(title: 'زينب'),
          swipe: FqSwipeActions(
            key: const ValueKey<String>('s-3'),
            start: FqSwipeAction(
              label: 'تعديل',
              icon: Icons.edit_outlined,
              onTriggered: () => calls.add('start'),
            ),
            end: FqSwipeAction(
              label: 'تسديد',
              icon: Icons.payments_outlined,
              onTriggered: () => calls.add('end'),
            ),
          ),
        ),
        scroll: false,
      ),
    );
    // RTL: towards the left edge is the reading direction, the start.
    await tester.fling(find.text('زينب'), const Offset(-400, 0), 1500);
    await tester.pumpAndSettle();
    await tester.fling(find.text('زينب'), const Offset(400, 0), 1500);
    await tester.pumpAndSettle();
    expect(calls, <String>['start', 'end']);
    expect(find.text('زينب'), findsOneWidget);
  });

  testWidgets('a header clears its filters only while one is on', (
    tester,
  ) async {
    var cleared = 0;
    Widget header(List<Widget> filters) => _host(
      FqListHeader(
        countLabel: '214',
        filters: filters,
        clearLabel: 'clear',
        onClearAll: () => cleared++,
      ),
    );
    await tester.pumpWidget(header(const <Widget>[]));
    expect(find.text('clear'), findsNothing);
    await tester.pumpWidget(header(const <Widget>[Text('open')]));
    await tester.tap(find.text('clear'));
    expect(cleared, 1);
  });

  testWidgets('a long amount is whole, under the row where it has no room '
      'beside it', (tester) async {
    for (final (scale, isBelow) in <(double, bool)>[(1, false), (2, true)]) {
      await pumpIn(
        tester,
        const FqListItem(
          content: FqListContent(title: 'name'),
          trailing: FqListTrailing(headline: '125,000'),
        ),
        scale: scale,
        size: const Size(360, 800),
      );
      expect(cutTexts(tester), isEmpty);
      expect(
        tester.getTopLeft(find.text('125,000')).dy >
            tester.getBottomLeft(find.text('name')).dy - 1,
        isBelow,
      );
    }
  });
}
