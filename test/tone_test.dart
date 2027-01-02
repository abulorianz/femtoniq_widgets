import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  for (final (theme, c) in <(ThemeData, FqColors)>[
    (lightTheme, lightColors),
    (darkTheme, darkColors),
  ]) {
    testWidgets('each tone and hue has its ink and ground, '
        '${theme.brightness.name}', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (found) {
              context = found;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      final colors = <({Color ink, Color ground})>[
        for (final tone in FqTone.values) fqToneColors(context, tone),
      ];
      expect(colors, <({Color ink, Color ground})>[
        (ink: c.muted, ground: c.bg),
        (ink: c.primary, ground: c.soft),
        (ink: c.successInk, ground: c.successBg),
        (ink: c.warningInk, ground: c.warningBg),
        (ink: c.dangerInk, ground: c.dangerBg),
      ]);
      expect(
        <({Color ink, Color ground})>[
          for (final hue in FqHue.values) hue.colorsOf(context),
        ],
        <({Color ink, Color ground})>[
          (ink: c.primary, ground: c.soft),
          (ink: c.successInk, ground: c.successBg),
          (ink: c.infoInk, ground: c.infoBg),
          (ink: c.warningInk, ground: c.warningBg),
          (ink: c.dangerInk, ground: c.dangerBg),
          (ink: c.muted, ground: c.bg),
        ],
      );
    });
  }

  test('a warning and a danger do not share an icon with a note', () {
    final icons = <IconData>{
      for (final tone in FqTone.values) fqToneIcon(tone),
    };
    expect(icons, hasLength(4));
  });

  test('the direction follows the first letter', () {
    expect(fqTextDirection('12 مرحبا abc'), TextDirection.rtl);
    expect(fqTextDirection('(a) مرحبا'), TextDirection.ltr);
    expect(fqTextDirection('שלום'), TextDirection.rtl);
    expect(fqTextDirection('123 +-'), isNull);
    expect(fqTextDirection(''), isNull);
  });
}
