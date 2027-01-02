import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// The dark theme's ink is light: a shadow made from it would glow around the
/// bar.
void main() {
  for (final entry in <String, FqColors>{
    'light': lightColors,
    'dark': darkColors,
  }.entries) {
    testWidgets('the app bar casts a dark shadow (${entry.key})', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: <ThemeExtension<dynamic>>[entry.value]),
          home: const Scaffold(appBar: FqAppBar(title: Text('الاسم'))),
        ),
      );
      final shadows = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(FqAppBar),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .expand((decoration) => decoration.boxShadow ?? <BoxShadow>[])
          .toList();
      expect(shadows, isNotEmpty);
      for (final shadow in shadows) {
        expect(shadow.color.computeLuminance(), lessThan(0.05));
      }
    });
  }
}
