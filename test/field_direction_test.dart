import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Types [keys] one by one, as a keyboard does.
String _type(String keys) {
  var value = TextEditingValue.empty;
  for (final key in keys.split('')) {
    final text = '${value.text}$key';
    value = const FqIpv4Formatter().formatEditUpdate(
      value,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
  }
  return value.text;
}

Future<void> _pump(
  WidgetTester tester,
  TextDirection direction,
  Widget child,
) => tester.pumpWidget(
  MaterialApp(
    theme: lightTheme,
    home: Directionality(
      textDirection: direction,
      child: Scaffold(body: child),
    ),
  ),
);

TextField _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

// A phone and a computer: every widget test here runs on both.
const _platforms = TargetPlatformVariant(<TargetPlatform>{
  TargetPlatform.android,
  TargetPlatform.windows,
});

/// Pastes [text] over the field through the editor's own paste, which reads
/// the system clipboard.
Future<void> _paste(WidgetTester tester, String text) async {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async => call.method == 'Clipboard.getData'
        ? <String, dynamic>{'text': text}
        : null,
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  final editor = tester.state<EditableTextState>(find.byType(EditableText));
  editor.selectAll(SelectionChangedCause.toolbar);
  await editor.pasteText(SelectionChangedCause.toolbar);
  await tester.pump();
}

void main() {
  group('the address writes its own dots', () {
    test('once a part is full', () {
      expect(_type('192168150'), '192.168.150.');
      expect(_type('12701'), '127.0.1');
    });

    test('a short part takes the typed dot, never doubled', () {
      expect(_type('192.168.1.50'), '192.168.1.50');
      expect(_type('10.0.2.2'), '10.0.2.2');
    });

    test('no part passes 255', () {
      expect(_type('256'), '25');
      expect(FqIpv4Formatter.clean('999.300.256.260'), '99.30.25.26');
      expect(FqIpv4Formatter.clean('255.255.255.255'), '255.255.255.255');
    });

    test('leading zeros are dropped', () {
      expect(FqIpv4Formatter.clean('192.168.001.050'), '192.168.1.50');
    });

    test('a digit added to a full part leaves the others as they were', () {
      expect(FqIpv4Formatter.clean('1920.168.1.5'), '192.168.1.5');
    });

    test('Arabic digits and a comma are taken', () {
      expect(_type('١٠,٠'), '10.0.');
    });

    test('a deleted dot stays deleted, and a part never passes three', () {
      const before = TextEditingValue(
        text: '192.',
        selection: TextSelection.collapsed(offset: 4),
      );
      const after = TextEditingValue(
        text: '192',
        selection: TextSelection.collapsed(offset: 3),
      );
      expect(
        const FqIpv4Formatter().formatEditUpdate(before, after).text,
        '192',
      );
      expect(FqIpv4Formatter.clean('1921681'), '192.168.1');
      expect(FqIpv4Formatter.clean('1.2.3.4.5'), '1.2.3.45');
    });
  });

  for (final (direction, align) in <(TextDirection, TextAlign)>[
    (TextDirection.ltr, TextAlign.left),
    (TextDirection.rtl, TextAlign.right),
  ]) {
    testWidgets('digits sit where ${direction.name} starts', (tester) async {
      for (final kind in <FqFieldKind>[FqFieldKind.whole, FqFieldKind.ipv4]) {
        await _pump(
          tester,
          direction,
          FqField(
            key: ValueKey<FqFieldKind>(kind),
            label: 'l',
            kind: kind,
            onChanged: (_) {},
          ),
        );
        expect(_field(tester).textDirection, TextDirection.ltr);
        expect(_field(tester).textAlign, align);
      }
    }, variant: _platforms);
  }

  testWidgets('typed or pasted, no part of the field passes 255', (
    tester,
  ) async {
    await _pump(
      tester,
      TextDirection.ltr,
      FqField(label: 'l', kind: FqFieldKind.ipv4, onChanged: (_) {}),
    );
    await tester.showKeyboard(find.byType(TextField));
    String text() => _field(tester).controller!.text;
    Future<void> press(String key) async {
      final next = '${text()}$key';
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        ),
      );
      await tester.pump();
    }

    for (final key in '192168999999'.split('')) {
      await press(key);
    }
    expect(text(), '192.168.99.99');

    await _paste(tester, '999.999.999.999');
    expect(text(), '99.99.99.99');
  }, variant: _platforms);

  testWidgets('a text field reads in the direction of what is typed', (
    tester,
  ) async {
    for (final field in <Widget>[
      FqTextField(label: 'l', onChanged: (_) {}),
      FqField(label: 'l', onChanged: (_) {}),
    ]) {
      await _pump(tester, TextDirection.ltr, const SizedBox());
      await _pump(tester, TextDirection.ltr, field);
      expect(_field(tester).textDirection, isNull);

      await tester.enterText(find.byType(TextField), 'طابعة 2');
      await tester.pump();
      expect(_field(tester).textDirection, TextDirection.rtl);

      await tester.enterText(find.byType(TextField), '2 printer');
      await tester.pump();
      expect(_field(tester).textDirection, TextDirection.ltr);
    }
  }, variant: _platforms);
}
