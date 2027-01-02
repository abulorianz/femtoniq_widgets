import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

FqPasscodeField _field(
  FqPasscodeLook look, {
  ValueChanged<String>? onChanged,
  ValueChanged<String>? onSubmitted,
  String? errorText,
}) => FqPasscodeField(
  label: 'passcode',
  showLabel: 'show',
  hideLabel: 'hide',
  look: look,
  errorText: errorText,
  onSubmitted: onSubmitted,
  onChanged: onChanged ?? (_) {},
);

/// The two looks take, hide and report the same secret.
void main() {
  for (final look in FqPasscodeLook.values) {
    group('the look of ${look.name}', () {
      testWidgets('takes digits only, in Latin, and no more than its length', (
        tester,
      ) async {
        final typed = <String>[];
        String? sent;
        await pumpIn(
          tester,
          _field(
            look,
            onChanged: typed.add,
            onSubmitted: (value) => sent = value,
          ),
        );
        await tester.enterText(find.byType(EditableText), '١٢a٣٤٥٦٧٨');
        expect(typed.last, '123456');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        expect(sent, '123456');
      });

      testWidgets('draws no digit until its eye is pressed, and keeps what is '
          'typed when it is', (tester) async {
        await pumpIn(tester, _field(look));
        await tester.enterText(find.byType(EditableText), '482');
        await tester.pump();
        String drawn() => <String>[
          for (final text in tester.renderObjectList<RenderParagraph>(
            find.byType(RichText),
          ))
            text.text.toPlainText(),
        ].join();
        expect(drawn(), isNot(contains('4')));
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).obscureText,
          isTrue,
        );
        await tester.tap(find.byTooltip('show'));
        await tester.pumpAndSettle();
        final field = tester.widget<EditableText>(find.byType(EditableText));
        expect(field.obscureText, isFalse);
        expect(field.controller.text, '482');
        expect(find.byTooltip('hide'), findsOneWidget);
      });

      testWidgets('has its name for a screen reader, and says what is wrong', (
        tester,
      ) async {
        await pumpIn(tester, _field(look, errorText: 'not this one'));
        expect(
          tester.getSemantics(find.byType(EditableText)),
          isSemantics(label: 'passcode', isTextField: true, isObscured: true),
        );
        expect(find.text('not this one'), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    });
  }

  testWidgets('a field unless told otherwise, with the ground and the corners '
      'of the others', (tester) async {
    await pumpIn(
      tester,
      Column(
        children: <Widget>[
          FqTextField(label: 'name', onChanged: (_) {}),
          FqPasscodeField(
            label: 'passcode',
            showLabel: 'show',
            hideLabel: 'hide',
            onChanged: (_) {},
          ),
        ],
      ),
    );
    final [name, passcode] = tester
        .widgetList<TextField>(find.byType(TextField))
        .map((field) => field.decoration!)
        .toList();
    expect(passcode.fillColor, name.fillColor);
    expect(passcode.enabledBorder, name.enabledBorder);
    expect(passcode.focusedBorder, name.focusedBorder);
    expect(passcode.errorBorder, name.errorBorder);
  });

  testWidgets(
    'boxes: a dot for each digit, the next box marked, and a touch on '
    'any box types',
    (tester) async {
      await pumpIn(tester, _field(FqPasscodeLook.boxes));
      final boxes = tester.getRect(
        find
            .ancestor(
              of: find.byType(EditableText),
              matching: find.byType(Stack),
            )
            .first,
      );
      for (final x in <double>[boxes.left + 6, boxes.right - 6]) {
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump();
        for (final y in <double>[boxes.top + 4, boxes.bottom - 4]) {
          await tester.tapAt(Offset(x, y));
          await tester.pump();
          expect(tester.testTextInput.isVisible, isTrue, reason: '$x $y');
        }
      }
      await tester.enterText(find.byType(EditableText), '482');
      await tester.pump();
      expect(find.text('\u2022'), findsNWidgets(3));
      await tester.tap(find.byTooltip('show'));
      await tester.pumpAndSettle();
      expect(find.text('\u2022'), findsNothing);
      expect(find.text('4'), findsOneWidget);
    },
  );
}
