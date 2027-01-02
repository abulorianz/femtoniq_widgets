import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'src/colors.dart';
import 'src/home.dart';
import 'src/settings.dart';

void main() => runApp(const ExampleApp());

/// The theme is made once from the app's own colors. Add `fontFamily` for the
/// app's own font.
final ThemeData lightTheme = FqTheme.from(
  brightness: Brightness.light,
  colors: lightColors,
);
final ThemeData darkTheme = FqTheme.from(
  brightness: Brightness.dark,
  colors: darkColors,
);

class ExampleApp extends StatefulWidget {
  const ExampleApp({
    this.initial = const Settings(),
    this.initialPlace = 0,
    super.key,
  });

  final Settings initial;
  final int initialPlace;

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  late final ValueNotifier<Settings> _settings = ValueNotifier<Settings>(
    widget.initial,
  );

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Settings>(
    valueListenable: _settings,
    builder: (context, settings, _) => MaterialApp(
      title: 'femtoniq_widgets',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: settings.isDark ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(settings.isArabic ? 'ar' : 'en'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => settings.isLarge
          ? MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            )
          : child!,
      home: Home(
        settings: settings,
        initialPlace: widget.initialPlace,
        onSettings: (changed) => _settings.value = changed,
      ),
    ),
  );
}
