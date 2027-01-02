import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The screens every widget is checked on.
const List<Size> viewports = <Size>[
  Size(320, 640),
  Size(360, 800),
  Size(390, 844),
  Size(768, 1024),
  Size(1280, 800),
  Size(1920, 1080),
];

/// Colors of the tests, each with a value of its own, so that a swapped one shows.
const FqColors lightColors = FqColors(
  bg: Color(0xFFF5F6F9),
  surface: Color(0xFFFFFFFF),
  line: Color(0xFFE1E4EC),
  ink: Color(0xFF141826),
  muted: Color(0xFF525A6E),
  primary: Color(0xFF2B4FC4),
  onPrimary: Color(0xFFFFFFFE),
  accent: Color(0xFF8A4B12),
  soft: Color(0xFFE6ECFF),
  hero: Color(0xFF1C2F73),
  heroInk: Color(0xFFF4F6FF),
  successInk: Color(0xFF1B6B3A),
  successBg: Color(0xFFE2F3E8),
  dangerInk: Color(0xFFA3241A),
  dangerBg: Color(0xFFFBE6E3),
  warningInk: Color(0xFF85480A),
  warningBg: Color(0xFFFBEBD5),
  infoInk: Color(0xFF155A8A),
  infoBg: Color(0xFFE0EEF8),
  shadow: Color(0xFF10131C),
  barStart: Color(0xFF2347B5),
  barEnd: Color(0xFF2B50C6),
  barInk: Color(0xFFFFFFFD),
  barMuted: Color(0xFFE9EEFF),
  barEdge: Color(0xFF1A3990),
  buttonFill: Color(0xFF2A4EC2),
  buttonInk: Color(0xFFFFFFFC),
);

/// The same for the dark theme.
const FqColors darkColors = FqColors(
  bg: Color(0xFF0B0E16),
  surface: Color(0xFF131826),
  line: Color(0xFF26304A),
  ink: Color(0xFFF1F4FB),
  muted: Color(0xFF9DA8C2),
  primary: Color(0xFF9DB4FF),
  onPrimary: Color(0xFF0B0E17),
  accent: Color(0xFFE0A06A),
  soft: Color(0xFF1B2647),
  hero: Color(0xFF1D2E66),
  heroInk: Color(0xFFF1F4FC),
  successInk: Color(0xFF7FD3A0),
  successBg: Color(0xFF14302A),
  dangerInk: Color(0xFFFFB0A3),
  dangerBg: Color(0xFF3A1C18),
  warningInk: Color(0xFFF0B27A),
  warningBg: Color(0xFF33230F),
  infoInk: Color(0xFF9CC9F0),
  infoBg: Color(0xFF142B3D),
  shadow: Color(0xFF000000),
  barStart: Color(0xFF0F1730),
  barEnd: Color(0xFF16224A),
  barInk: Color(0xFFF1F4FD),
  barMuted: Color(0xFFA9BBF0),
  barEdge: Color(0xFF3B5BC0),
  buttonFill: Color(0xFF2F55D0),
  buttonInk: Color(0xFFFFFFFF),
);

/// The theme of [lightColors].
final ThemeData lightTheme = FqTheme.from(
  brightness: Brightness.light,
  colors: lightColors,
);

/// The theme of [darkColors].
final ThemeData darkTheme = FqTheme.from(
  brightness: Brightness.dark,
  colors: darkColors,
);

/// Shows [child] on a page of [size], right to left unless told otherwise.
Future<void> pumpIn(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
  double scale = 1,
  TextDirection direction = TextDirection.rtl,
  ThemeData? theme,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? lightTheme,
      home: Directionality(
        textDirection: direction,
        child: child is Scaffold ? child : Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Every text on the page that is drawn without its end.
List<String> cutTexts(WidgetTester tester) => <String>[
  for (final text in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  ))
    if (text.didExceedMaxLines) text.text.toPlainText(),
];
