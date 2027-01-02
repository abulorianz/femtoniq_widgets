import 'dart:async';

import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'demo.dart';
import 'pages/buttons.dart';
import 'pages/cards.dart';
import 'pages/choices.dart';
import 'pages/dialogs.dart';
import 'pages/fields.dart';
import 'pages/layouts.dart';
import 'pages/lists.dart';
import 'pages/states.dart';
import 'settings.dart';

typedef _Place = ({
  String arabic,
  String english,
  IconData icon,
  List<Demo> Function(BuildContext context) demos,
});

const List<_Place> _places = <_Place>[
  (
    arabic: 'الأزرار',
    english: 'Buttons',
    icon: Icons.smart_button_outlined,
    demos: buttonDemos,
  ),
  (
    arabic: 'الحقول',
    english: 'Fields',
    icon: Icons.edit_outlined,
    demos: fieldDemos,
  ),
  (
    arabic: 'الحوارات',
    english: 'Dialogs',
    icon: Icons.chat_bubble_outline,
    demos: dialogDemos,
  ),
  (
    arabic: 'الاختيارات',
    english: 'Choices',
    icon: Icons.checklist_rounded,
    demos: choiceDemos,
  ),
  (
    arabic: 'القوائم',
    english: 'Lists',
    icon: Icons.view_list_outlined,
    demos: listDemos,
  ),
  (
    arabic: 'البطاقات',
    english: 'Cards',
    icon: Icons.dashboard_outlined,
    demos: cardDemos,
  ),
  (
    arabic: 'الحالات',
    english: 'States',
    icon: Icons.hourglass_empty_rounded,
    demos: stateDemos,
  ),
  (
    arabic: 'التوزيع',
    english: 'Layouts',
    icon: Icons.grid_view_outlined,
    demos: layoutDemos,
  ),
];

/// The frame of the example: [FqAppShell] with a page for each group.
class Home extends StatelessWidget {
  const Home({
    required this.settings,
    required this.onSettings,
    this.initialPlace = 0,
    super.key,
  });

  final Settings settings;
  final ValueChanged<Settings> onSettings;
  final int initialPlace;

  /// How many pages there are.
  static final int places = _places.length;

  /// How many of the places stand in the bar of a phone.
  static const int _inBar = 3;

  Future<void> _more(
    BuildContext context,
    int selected,
    ValueChanged<int> go,
  ) async {
    final picked = await FqDialogs.sheet<int>(
      context,
      title: tr(context, 'كل الأقسام', 'All places'),
      child: Builder(
        builder: (sheet) => FqTileGrid(
          children: <Widget>[
            for (final (index, place) in _places.indexed)
              FqPlaceTile(
                label: tr(context, place.arabic, place.english),
                icon: place.icon,
                selected: index == selected,
                onTap: () => Navigator.of(sheet).pop(index),
              ),
          ],
        ),
      ),
    );
    if (picked != null) go(picked);
  }

  @override
  Widget build(BuildContext context) => Live<int>(
    initialPlace,
    (selected, go) => FqAppShell(
      brand: 'femtoniq_widgets',
      brandIcon: Icons.widgets_outlined,
      navigationLabel: tr(context, 'الأقسام', 'Places'),
      destinations: <FqDestination>[
        for (final (index, place) in _places.indexed)
          FqDestination(
            label: tr(context, place.arabic, place.english),
            icon: place.icon,
            inBottomBar: index < _inBar,
            barSlot: index,
          ),
      ],
      moreDestination: FqDestination(
        label: tr(context, 'المزيد', 'More'),
        icon: Icons.more_horiz,
      ),
      selected: selected,
      onSelected: (index) =>
          index < 0 ? unawaited(_more(context, selected, go)) : go(index),
      body: _Page(
        key: ValueKey<int>(selected),
        place: _places[selected],
        settings: settings,
        onSettings: onSettings,
      ),
    ),
  );
}

class _Page extends StatelessWidget {
  const _Page({
    required this.place,
    required this.settings,
    required this.onSettings,
    super.key,
  });

  final _Place place;
  final Settings settings;
  final ValueChanged<Settings> onSettings;

  @override
  Widget build(BuildContext context) => FqStandardPage(
    header: FqPageHeader(
      eyebrow: 'femtoniq_widgets',
      title: tr(context, place.arabic, place.english),
      actions: <Widget>[
        FqBarAction(
          icon: settings.isDark
              ? Icons.light_mode_outlined
              : Icons.dark_mode_outlined,
          tooltip: tr(context, 'ليل أو نهار', 'Light or dark'),
          onPressed: () =>
              onSettings(settings.copyWith(isDark: !settings.isDark)),
        ),
      ],
      menuTooltip: tr(context, 'المزيد', 'More'),
      menu: <FqMenuItem>[
        FqMenuItem(
          label: tr(context, 'English', 'العربية'),
          icon: Icons.language,
          onPressed: () =>
              onSettings(settings.copyWith(isArabic: !settings.isArabic)),
        ),
        FqMenuItem(
          label: settings.isLarge
              ? tr(context, 'خط عادي', 'Usual text')
              : tr(context, 'خط كبير', 'Large text'),
          icon: Icons.format_size,
          hue: FqHue.info,
          onPressed: () =>
              onSettings(settings.copyWith(isLarge: !settings.isLarge)),
        ),
      ],
    ),
    backToTopTooltip: tr(context, 'إلى الأعلى', 'To the top'),
    bodyBuilder: (context, controller) => ListView(
      controller: controller,
      padding: const EdgeInsets.all(FqSpacing.s4),
      children: place.demos(context),
    ),
  );
}
