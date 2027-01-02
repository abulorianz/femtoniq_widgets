import 'package:femtoniq_widgets/femtoniq_widgets.dart';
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
  group('a shake', () {
    Widget at(int trigger) =>
        FqShake(trigger: trigger, child: const Text('الرمز'));

    /// How far from its place it goes while it plays.
    Future<double> reach(WidgetTester tester, double rest) async {
      var most = 0.0;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        final off = (tester.getTopLeft(find.text('الرمز')).dx - rest).abs();
        if (off > most) most = off;
      }
      return most;
    }

    testWidgets('plays once for each failure, and ends where it began', (
      tester,
    ) async {
      await tester.pumpWidget(_host(at(0)));
      final rest = tester.getTopLeft(find.text('الرمز')).dx;
      await tester.pumpWidget(_host(at(1)));
      expect(await reach(tester, rest), greaterThan(3));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('الرمز')).dx, rest);
      // Typing clears the failure, and that shakes nothing.
      await tester.pumpWidget(_host(at(0)));
      expect(await reach(tester, rest), 0);
      await tester.pumpWidget(_host(at(2)));
      expect(await reach(tester, rest), greaterThan(3));
      await tester.pumpAndSettle();
    });

    testWidgets('stays still where less motion is asked for', (tester) async {
      await tester.pumpWidget(_host(at(0), reduceMotion: true));
      final rest = tester.getTopLeft(find.text('الرمز')).dx;
      await tester.pumpWidget(_host(at(1), reduceMotion: true));
      expect(await reach(tester, rest), 0);
    });
  });
}
