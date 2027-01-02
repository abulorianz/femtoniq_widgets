import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

FqComboBox<int> _combo({
  bool enabled = true,
  String? errorText,
  bool mandatory = false,
}) => FqComboBox<int>(
  label: 'branch',
  options: const <(int, String)>[(1, 'first'), (2, 'second')],
  searchLabel: 'search',
  emptyLabel: 'nothing',
  value: 1,
  enabled: enabled,
  errorText: errorText,
  mandatory: mandatory,
  onChanged: (_) {},
);

FqDateField _date({
  ValueChanged<DateTime?>? onChanged,
  String? errorText,
  DateTime? value,
}) => FqDateField(
  label: 'day',
  value: value,
  format: (day) => '${day.year}-${day.month}-${day.day}',
  firstDate: DateTime(2026),
  lastDate: DateTime(2028),
  clearLabel: 'clear',
  errorText: errorText,
  onChanged: onChanged ?? (_) {},
);

FqAppShell _shell({
  int selected = 0,
  FqDestination? more,
  ValueChanged<int>? onSelected,
}) => FqAppShell(
  brand: 'name',
  brandIcon: Icons.storefront,
  destinations: const <FqDestination>[
    FqDestination(label: 'home', icon: Icons.home, inBottomBar: true),
    FqDestination(label: 'inbox', icon: Icons.inbox, inBottomBar: true),
    FqDestination(label: 'prices', icon: Icons.sell),
  ],
  selected: selected,
  onSelected: onSelected ?? (_) {},
  navigationLabel: 'menu',
  moreDestination: more,
  body: const SizedBox(),
);

Future<void> _pressByName(
  WidgetTester tester,
  FinderBase<SemanticsNode> node,
) async {
  tester.semantics.performAction(node, SemanticsAction.tap);
  await tester.pumpAndSettle();
}

/// What the move found and left for its own change: each test fails without its
/// fix.
void main() {
  group('a screen reader', () {
    testWidgets('hears the name of a field, and its mark', (tester) async {
      await pumpIn(
        tester,
        FqField(label: 'phone', optionalLabel: 'optional', onChanged: (_) {}),
      );
      expect(
        tester.getSemantics(find.byType(EditableText)),
        isSemantics(label: 'phone optional', isTextField: true),
      );
    });

    testWidgets('hears a combo box as a button, with what is picked', (
      tester,
    ) async {
      await pumpIn(tester, _combo(errorText: 'pick one'));
      final box = find.semantics.byLabel('branch');
      expect(box, findsOne);
      expect(
        box.evaluate().single,
        isSemantics(
          label: 'branch',
          value: 'first',
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('pick one')),
        isSemantics(isLiveRegion: true),
      );
      await _pressByName(tester, box);
      expect(find.text('second'), findsOneWidget);
    });

    testWidgets('opens the calendar, clears the day and hears what is wrong', (
      tester,
    ) async {
      DateTime? day = DateTime(2027);
      await pumpIn(
        tester,
        _date(
          value: day,
          errorText: 'too early',
          onChanged: (picked) => day = picked,
        ),
      );
      expect(find.semantics.byLabel(RegExp('too early')), findsOne);
      tester.semantics.performAction(
        find.semantics.byPredicate((node) => node.tooltip == 'clear'),
        SemanticsAction.tap,
      );
      expect(day, isNull);
      final field = find.semantics.byValue('2027-1-1');
      expect(
        field.evaluate().single,
        isSemantics(label: 'day', isButton: true, hasTapAction: true),
      );
      await _pressByName(tester, field);
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('picks a color by its name', (tester) async {
      var picked = 0;
      await pumpIn(
        tester,
        FqSelectorDot.color(
          color: const Color(0xFF1F6FEB),
          label: 'blue',
          selected: false,
          onTap: () => picked++,
        ),
      );
      await _pressByName(
        tester,
        find.semantics.byPredicate((node) => node.tooltip == 'blue'),
      );
      expect(picked, 1);
    });

    final pressed = <String, Widget Function()>{
      'a row of a list': () => FqListItem(
        content: const FqListContent(title: 'name'),
        onTap: () {},
      ),
      'a setting': () =>
          FqSettingsRow(icon: Icons.language, label: 'name', onTap: () {}),
      'a figure': () => FqStatCard(label: 'name', value: '1', onTap: () {}),
      'a filter': () => FqFilterRow(
        title: 'name',
        value: 'all',
        icon: Icons.tune,
        onTap: () {},
      ),
    };
    for (final MapEntry(key: name, value: build) in pressed.entries) {
      testWidgets('hears $name as a button', (tester) async {
        await pumpIn(tester, build());
        expect(
          tester.getSemantics(find.text('name')),
          isSemantics(isButton: true, hasTapAction: true),
        );
      });
    }

    testWidgets('hears no button where a row or a figure opens nothing', (
      tester,
    ) async {
      await pumpIn(
        tester,
        const Column(
          children: <Widget>[
            FqListItem(content: FqListContent(title: 'row')),
            FqStatCard(label: 'figure', value: '1'),
          ],
        ),
      );
      for (final name in <String>['row', 'figure']) {
        expect(
          tester.getSemantics(find.text(name)),
          isSemantics(isButton: false),
        );
      }
    });

    for (final size in const <Size>[Size(1280, 800), Size(768, 1024)]) {
      testWidgets('hears the places as buttons at ${size.width}', (
        tester,
      ) async {
        await pumpIn(tester, _shell(), size: size);
        expect(
          tester.getSemantics(find.text('inbox')),
          isSemantics(isButton: true, hasTapAction: true),
        );
      });
    }

    testWidgets('is told at once what is wrong with a choice', (tester) async {
      await pumpIn(
        tester,
        FqSegmented<int>(
          label: 'kind',
          options: const <(int, String)>[(1, 'one'), (2, 'two')],
          selected: 1,
          errorText: 'not this one',
          onChanged: (_) {},
        ),
      );
      expect(
        tester.getSemantics(find.text('not this one')),
        isSemantics(isLiveRegion: true),
      );
    });
  });

  testWidgets('a combo box that is off does not open', (tester) async {
    await pumpIn(tester, _combo(enabled: false));
    await tester.tap(find.text('first'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('second'), findsNothing);
  });

  for (final (language, names) in <(String, String)>[
    ('ar', 'first، second'),
    ('en', 'first, second'),
  ]) {
    testWidgets('several choices are parted as $language writes it', (
      tester,
    ) async {
      await pumpIn(
        tester,
        Builder(
          builder: (context) => Localizations.override(
            context: context,
            locale: Locale(language),
            child: FqComboBox<int>.multi(
              label: 'branches',
              options: const <(int, String)>[(1, 'first'), (2, 'second')],
              values: const <int>{1, 2},
              searchLabel: 'search',
              emptyLabel: 'nothing',
              doneLabel: 'done',
              onChangedSet: (_) {},
            ),
          ),
        ),
      );
      expect(find.text(names), findsOneWidget);
    });
  }

  final wrong = <String, Widget Function()>{
    'text': () =>
        FqTextField(label: 'x', errorText: 'wrong', onChanged: (_) {}),
    'combo box': () => _combo(errorText: 'wrong'),
    'day': () => _date(errorText: 'wrong'),
    'passcode': () => FqPasscodeField(
      label: 'x',
      showLabel: 's',
      hideLabel: 'h',
      errorText: 'wrong',
      onChanged: (_) {},
    ),
    'choice': () => FqSegmented<int>(
      label: 'x',
      options: const <(int, String)>[(1, 'one'), (2, 'two')],
      selected: 1,
      errorText: 'wrong',
      onChanged: (_) {},
    ),
    'code': () => FqCodeField(
      label: 'x',
      length: 6,
      errorText: 'wrong',
      onChanged: (_) {},
    ),
  };
  for (final MapEntry(key: name, value: build) in wrong.entries) {
    testWidgets('a refused save reaches a wrong $name', (tester) async {
      final form = GlobalKey();
      await pumpIn(
        tester,
        SingleChildScrollView(
          child: Column(
            key: form,
            children: <Widget>[const SizedBox(height: 2000), build()],
          ),
        ),
      );
      // A field that takes the cursor has scrolled there by itself.
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await tester.pump();
      FqFormErrors.revealFirst(form.currentContext!);
      await tester.pumpAndSettle();
      expect(find.text('wrong').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('a figure is whole on a narrow card at twice the text size', (
    tester,
  ) async {
    await pumpIn(
      tester,
      const Align(
        child: SizedBox(
          width: 150,
          child: FqStatCard(label: 'sum', value: '125,000,000', unit: 'kg'),
        ),
      ),
      scale: 2,
      size: const Size(320, 640),
    );
    expect(cutTexts(tester), isEmpty);
    final figure = tester.getRect(
      find.text('125,000,000 kg', findRichText: true),
    );
    final card = tester.getRect(find.byType(FqStatCard));
    expect(figure.left, greaterThanOrEqualTo(card.left));
    expect(figure.right, lessThanOrEqualTo(card.right));
  });

  testWidgets('a keyboard keeps nothing of a secret, hidden or shown', (
    tester,
  ) async {
    void expectForgets() {
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.enableSuggestions, isFalse);
      expect(field.autocorrect, isFalse);
      expect(field.enableIMEPersonalizedLearning, isFalse);
    }

    await pumpIn(
      tester,
      FqPasscodeField(
        label: 'x',
        showLabel: 'show',
        hideLabel: 'hide',
        onChanged: (_) {},
      ),
    );
    expectForgets();
    await tester.tap(find.byTooltip('show'));
    await tester.pumpAndSettle();
    expectForgets();
    await pumpIn(
      tester,
      FqTextField(
        label: 'x',
        onToggleObscure: () {},
        showLabel: 'show',
        hideLabel: 'hide',
        onChanged: (_) {},
      ),
    );
    expectForgets();
    // An ordinary field still helps.
    await pumpIn(tester, FqTextField(label: 'x', onChanged: (_) {}));
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).enableSuggestions,
      isTrue,
    );
  });

  testWidgets('the bottom bar marks no place where none of its own is shown', (
    tester,
  ) async {
    final picked = <int>[];
    for (final selected in <int>[-1, 2]) {
      await pumpIn(tester, _shell(selected: selected, onSelected: picked.add));
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.indicatorColor, Colors.transparent);
      final home = find.semantics.byLabel('home');
      expect(
        home.evaluate().single,
        isSemantics(label: 'home', isButton: true, isSelected: false),
      );
      await _pressByName(tester, home);
      await tester.tap(find.text('inbox').hitTestable());
    }
    expect(picked, <int>[0, 1, 0, 1]);
  });

  testWidgets('a page without an action has its way back to the top', (
    tester,
  ) async {
    await pumpIn(
      tester,
      FqStandardPage(
        header: const FqPageHeader(title: 'name'),
        backToTopTooltip: 'top',
        bodyBuilder: (_, controller) => ListView.builder(
          controller: controller,
          itemCount: 100,
          itemBuilder: (_, index) =>
              SizedBox(height: 60, child: Text('row $index')),
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('row 0'), findsNothing);
    await tester.tap(find.byTooltip('top'));
    await tester.pumpAndSettle();
    expect(find.text('row 0'), findsOneWidget);
  });

  group('a list of several choices', () {
    Widget many(int count, {ValueChanged<Set<int>>? onDone}) =>
        FqComboBox<int>.multi(
          label: 'branches',
          options: <(int, String)>[
            for (var i = 0; i < count; i++) (i, 'option $i'),
          ],
          values: const <int>{1},
          searchLabel: 'search',
          emptyLabel: 'nothing',
          doneLabel: 'done',
          allLabel: 'all',
          onChangedSet: onDone ?? (_) {},
        );

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.expand_more));
      await tester.pumpAndSettle();
    }

    testWidgets('builds only the rows that are seen', (tester) async {
      await pumpIn(tester, many(3000));
      await open(tester);
      expect(
        find.byType(CheckboxListTile, skipOffstage: false).evaluate().length,
        lessThan(40),
      );
    });

    testWidgets('has its button in reach, however long it is', (tester) async {
      Set<int>? done;
      await pumpIn(tester, many(60, onDone: (values) => done = values));
      await open(tester);
      await tester.tap(find.text('option 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('done').hitTestable());
      await tester.pumpAndSettle();
      expect(done, <int>{1, 2});
    });

    testWidgets('forgets what was ticked and left without its button', (
      tester,
    ) async {
      Set<int>? done;
      await pumpIn(tester, many(5, onDone: (values) => done = values));
      await open(tester);
      await tester.tap(find.text('option 2'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 800));
      await tester.pumpAndSettle();
      expect(find.text('done'), findsNothing);
      await open(tester);
      await tester.tap(find.text('done'));
      await tester.pumpAndSettle();
      expect(done, <int>{1});
    });
  });

  for (final theme in <ThemeData>[lightTheme, darkTheme]) {
    testWidgets('the mark that removes a filter is seen in '
        '${theme.brightness.name}', (tester) async {
      await pumpIn(
        tester,
        Column(
          children: <Widget>[
            for (final selected in <bool>[true, false])
              FqFilterChip(
                label: '$selected',
                selected: selected,
                onSelected: (_) {},
                onDeleted: () {},
                deleteTooltip: 'remove',
              ),
          ],
        ),
        theme: theme,
      );
      final colors = theme.extension<FqColors>()!;
      for (final (index, ground) in <Color>[
        colors.soft,
        colors.surface,
      ].indexed) {
        final mark = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.byIcon(Icons.close).at(index),
            matching: find.byType(RichText),
          ),
        );
        final a = mark.text.style!.color!.computeLuminance();
        final b = ground.computeLuminance();
        final contrast =
            (a > b ? a + .05 : b + .05) / (a > b ? b + .05 : a + .05);
        expect(contrast, greaterThan(3));
      }
    });
  }

  testWidgets('a share without an end does not stop the page', (tester) async {
    for (final share in <double>[double.infinity, double.nan, -1]) {
      await pumpIn(
        tester,
        FqSplitBar(
          parts: <FqSplitPart>[
            FqSplitPart(
              label: 'odd',
              value: '?',
              share: share,
              hue: FqHue.warning,
            ),
            const FqSplitPart(
              label: 'even',
              value: '1',
              share: 1,
              hue: FqHue.info,
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('odd'), findsOneWidget);
    }
  });

  testWidgets('a name may start with an emoji or a joined letter', (
    tester,
  ) async {
    expect(FqAvatar.initials('😀 علي'), '😀ع');
    expect(FqAvatar.initials('👨‍👩‍👧 home'), '👨‍👩‍👧h');
    await pumpIn(tester, const FqAvatar.text('😀 علي'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a phone with one place or none has no bar, and no fault', (
    tester,
  ) async {
    for (final places in <List<FqDestination>>[
      const <FqDestination>[],
      const <FqDestination>[
        FqDestination(label: 'home', icon: Icons.home, inBottomBar: true),
      ],
    ]) {
      await pumpIn(
        tester,
        FqAppShell(
          brand: 'name',
          brandIcon: Icons.storefront,
          destinations: places,
          selected: 0,
          onSelected: (_) {},
          navigationLabel: 'menu',
          body: const Text('page'),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('page'), findsOneWidget);
    }
  });

  testWidgets('what waits in a place stands apart from its key', (
    tester,
  ) async {
    await pumpIn(
      tester,
      FqAppShell(
        brand: 'name',
        brandIcon: Icons.storefront,
        destinations: const <FqDestination>[
          FqDestination(
            label: 'orders',
            icon: Icons.inbox,
            badge: 120,
            shortcut: 'F2',
          ),
        ],
        selected: 0,
        onSelected: (_) {},
        navigationLabel: 'menu',
        body: const SizedBox(),
      ),
      size: const Size(1280, 800),
      direction: TextDirection.ltr,
    );
    final badge = tester.getRect(find.byType(Badge));
    expect(
      tester.getRect(find.text('F2')).left - badge.right,
      greaterThanOrEqualTo(FqSpacing.s2),
    );
  });

  testWidgets('a message with nowhere to be shown says so to the developer', (
    tester,
  ) async {
    late BuildContext bare;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          bare = context;
          return const SizedBox();
        },
      ),
    );
    expect(() => FqSnack.error(bare, 'lost'), throwsAssertionError);
  });

  testWidgets('the calendar keeps its days whole at twice the text size', (
    tester,
  ) async {
    await pumpIn(tester, _date(), scale: 2, size: const Size(320, 640));
    await tester.tap(find.byType(FqDateField));
    await tester.pumpAndSettle();
    final day = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text('17'), matching: find.byType(RichText)),
    );
    // Past this, a day of two digits loses its second one on a small phone.
    expect(day.textScaler.scale(10), lessThanOrEqualTo(13));
  });

  for (final text in <String>[
    'short',
    List<String>.filled(60, 'word').join(' '),
  ]) {
    testWidgets('a note beside a card is as tall as its words need, '
        '${text.length} letters', (tester) async {
      await pumpIn(
        tester,
        SingleChildScrollView(
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: FqInfoBox(text: text)),
                Expanded(
                  child: FqSectionCard(
                    title: 'group',
                    caption: text,
                    child: const Text('inside'),
                  ),
                ),
              ],
            ),
          ),
        ),
        size: const Size(1900, 800),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a form without groups yet is an empty one', (tester) async {
    await pumpIn(tester, const FqFormColumns(groups: <List<Widget>>[]));
    expect(tester.takeException(), isNull);
  });

  testWidgets('what a field starts with is written as what is typed', (
    tester,
  ) async {
    for (final (field, shown) in <(Widget, String)>[
      (
        FqField(
          label: 'x',
          kind: FqFieldKind.whole,
          initialValue: '٢٥',
          onChanged: (_) {},
        ),
        '25',
      ),
      (
        FqField(label: 'x', initialValue: 'شارع ٢٥', onChanged: (_) {}),
        'شارع 25',
      ),
      (
        FqTextField(
          label: 'x',
          number: FqNumberKind.decimal,
          initialValue: '1,500.5',
          onChanged: (_) {},
        ),
        '1500.5',
      ),
      (FqTextField(label: 'x', initialValue: '٢٥', onChanged: (_) {}), '25'),
    ]) {
      await pumpIn(tester, KeyedSubtree(key: UniqueKey(), child: field));
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        shown,
      );
    }
  });

  testWidgets('an amount below zero is not shown as one above it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Material(
          child: FqMoneyField(
            label: 'x',
            unit: 'IQD',
            initialValue: '-500',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('choices that arrive while the list is open are shown', (
    tester,
  ) async {
    final options = ValueNotifier<List<(int, String)>>(const <(int, String)>[]);
    addTearDown(options.dispose);
    await pumpIn(
      tester,
      ValueListenableBuilder<List<(int, String)>>(
        valueListenable: options,
        builder: (_, options, _) => FqComboBox<int>(
          label: 'x',
          options: options,
          searchLabel: 'search',
          emptyLabel: 'nothing',
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(find.text('nothing'), findsOneWidget);
    options.value = const <(int, String)>[(1, 'first'), (2, 'second')];
    await tester.pumpAndSettle();
    expect(find.text('first'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'sec');
    await tester.pumpAndSettle();
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
  });

  testWidgets('a dialog leaves nothing behind it', (tester) async {
    final left = <Object>{};
    void listen(ObjectEvent event) {
      if (event.object is! CurvedAnimation) return;
      if (event is ObjectCreated) left.add(event.object);
      if (event is ObjectDisposed) left.remove(event.object);
    }

    await pumpIn(tester, const SizedBox.shrink());
    FlutterMemoryAllocations.instance.addListener(listen);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(listen));
    final closed = FqDialogs.notice(
      tester.element(find.byType(Scaffold)),
      title: 'title',
      message: 'message',
      closeLabel: 'close',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    await closed;
    expect(left, isEmpty);
  });

  for (final platform in <TargetPlatform>[
    TargetPlatform.android,
    TargetPlatform.windows,
  ]) {
    testWidgets('without a font of its own, an app has one font on '
        '${platform.name}', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      final theme = FqTheme.from(
        brightness: Brightness.light,
        colors: lightColors,
      );
      final family = theme.textTheme.bodyMedium!.fontFamily;
      debugDefaultTargetPlatformOverride = null;
      expect(family, isNotNull);
      expect(
        theme.filledButtonTheme.style!.textStyle!
            .resolve(const <WidgetState>{})!
            .fontFamily,
        family,
      );
      expect(theme.appBarTheme.titleTextStyle!.fontFamily, family);
      expect(theme.datePickerTheme.headerHeadlineStyle!.fontFamily, family);
    });
  }
}
