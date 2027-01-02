import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget _host({required bool reduceMotion, TextDirection? direction}) {
  return MaterialApp(
    theme: lightTheme,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: const FqShimmer(
          child: Column(
            children: <Widget>[
              FqSkeletonBlock(height: 24, width: 160),
              FqSkeletonBlock(height: 56),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the skeleton sweeps a light across its blocks', (tester) async {
    await tester.pumpWidget(_host(reduceMotion: false));
    await tester.pump(FqShimmer.period ~/ 2);
    expect(find.byType(ShaderMask), findsOneWidget);
    expect(find.byType(FqSkeletonBlock), findsNWidgets(2));
  });

  testWidgets('the skeleton stays still when motion is reduced', (
    tester,
  ) async {
    await tester.pumpWidget(_host(reduceMotion: true));
    await tester.pump(FqShimmer.period);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(FqSkeletonBlock), findsNWidgets(2));
    // Nothing keeps animating, so the frame settles.
    await tester.pumpAndSettle();
  });

  testWidgets('the sweep runs in a right-to-left layout too', (tester) async {
    await tester.pumpWidget(
      _host(reduceMotion: false, direction: TextDirection.rtl),
    );
    await tester.pump(FqShimmer.period);
    expect(tester.takeException(), isNull);
    expect(find.byType(ShaderMask), findsOneWidget);
  });
}
