import 'package:material_ui/material_ui.dart';

import '../buttons/fq_button.dart';
import '../text/fq_digits.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import 'fq_form_errors.dart';
import 'fq_text_field.dart';

/// An action under a combo box's list, drawn as a button so it is not
/// taken for one more choice.
@immutable
final class FqComboAction {
  /// A button that says [label].
  const FqComboAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  /// What it does.
  final String label;

  /// Shown before the label.
  final IconData icon;

  /// Called once the list has closed.
  final VoidCallback onPressed;
}

/// A field that opens a list with a search box right under it. One choice with
/// [FqComboBox.new], several with [FqComboBox.multi], with a first row that
/// picks all when [allLabel] is set. The app holds the choice; the field shows
/// it and reports a new one.
class FqComboBox<T> extends StatelessWidget {
  /// Picks one of [options].
  const FqComboBox({
    required this.label,
    required this.options,
    required this.searchLabel,
    required this.emptyLabel,
    required ValueChanged<T?> this.onChanged,
    this.value,
    this.hint,
    this.errorText,
    this.clearLabel,
    this.action,
    this.enabled = true,
    this.mandatory = false,
    super.key,
  }) : multi = false,
       values = const <Never>{},
       onChangedSet = null,
       doneLabel = null,
       allLabel = null;

  /// Picks any number of [options].
  const FqComboBox.multi({
    required this.label,
    required this.options,
    required this.searchLabel,
    required this.emptyLabel,
    required ValueChanged<Set<T>> this.onChangedSet,
    required String this.doneLabel,
    this.values = const <Never>{},
    this.hint,
    this.errorText,
    this.allLabel,
    this.enabled = true,
    this.mandatory = false,
    super.key,
  }) : multi = true,
       value = null,
       onChanged = null,
       clearLabel = null,
       action = null;

  /// What is filled in, in a word or two.
  final String label;

  /// Each value with its words.
  final List<(T, String)> options;

  /// The search box's label in the list.
  final String searchLabel;

  /// Shown when the search finds nothing.
  final String emptyLabel;

  /// Shown in place of the value while there is none.
  final String? hint;

  /// What is wrong with it, said whole. Null while nothing is.
  final String? errorText;

  /// Whether several can be picked.
  final bool multi;

  /// The value picked, where one is.
  final T? value;

  /// Told the new value, or null for none.
  final ValueChanged<T?>? onChanged;

  /// Offers none at the top of a single list when set.
  final String? clearLabel;

  /// A button kept under a single list while it scrolls and searches.
  final FqComboAction? action;

  /// The values picked, where several are.
  final Set<T> values;

  /// Told the new values when [doneLabel] is pressed.
  final ValueChanged<Set<T>>? onChangedSet;

  /// The button that ends picking several.
  final String? doneLabel;

  /// A first row that ticks or clears every option the search shows.
  final String? allLabel;

  /// `false` while saving: the field shows its choice and does not open.
  final bool enabled;

  /// Whether it has to be filled: a red mark after [label].
  final bool mandatory;

  /// Between the names of several choices, as the app's language writes it.
  static String _comma(BuildContext context) =>
      switch (Localizations.maybeLocaleOf(context)?.languageCode) {
        'ar' || 'ckb' || 'fa' || 'ps' || 'sd' || 'ug' || 'ur' => '، ',
        _ => ', ',
      };

  String? _shown(BuildContext context) {
    if (multi) {
      final names = <String>[
        for (final (option, name) in options)
          if (values.contains(option)) name,
      ];
      return names.isEmpty ? null : names.join(_comma(context));
    }
    for (final (option, name) in options) {
      if (option == value) return name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => _ComboField<T>(combo: this);
}

/// The field and its anchored list. The search controller and, for several
/// choices, the ticked options live here, in listenables.
class _ComboField<T> extends StatefulWidget {
  const _ComboField({required this.combo, super.key});

  final FqComboBox<T> combo;

  @override
  State<_ComboField<T>> createState() => _ComboFieldState<T>();
}

class _ComboFieldState<T> extends State<_ComboField<T>> {
  final SearchController _search = SearchController();
  final FocusNode _field = FocusNode();
  late final ValueNotifier<Set<T>> _ticked = ValueNotifier<Set<T>>(
    Set<T>.of(widget.combo.values),
  );

  /// What the open list shows: it stands on a page of its own, which does not
  /// hear of a change here by itself.
  late final ValueNotifier<FqComboBox<T>> _shownCombo =
      ValueNotifier<FqComboBox<T>>(widget.combo);

  @override
  void didUpdateWidget(covariant _ComboField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _shownCombo.value = widget.combo;
    });
    // A new choice from the app; ticks in progress stay otherwise.
    final now = widget.combo.values;
    if (now.length != oldWidget.combo.values.length ||
        !now.containsAll(oldWidget.combo.values)) {
      _ticked.value = Set<T>.of(now);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _field.dispose();
    _ticked.dispose();
    _shownCombo.dispose();
    super.dispose();
  }

  /// The page's focus comes here first, so coming back to it from the action
  /// stays at this field and does not scroll up to the one typed in before.
  void _open() {
    _field.requestFocus();
    _search.openView();
  }

  void _close() {
    // An empty search next time it opens.
    _search.closeView('');
    FocusManager.instance.primaryFocus?.unfocus();
  }

  List<(T, String)> _found(String typed) {
    final query = FqDigitsFormatter.normalize(typed).trim().toLowerCase();
    return <(T, String)>[
      for (final option in widget.combo.options)
        if (query.isEmpty || option.$2.toLowerCase().contains(query)) option,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final combo = widget.combo;
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final shown = combo._shown(context);
    final error = combo.errorText;
    return FqErrorAnchor(
      hasError: error != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Said by the field itself.
          ExcludeSemantics(
            child: DefaultTextStyle.merge(
              style: text.labelLarge,
              child: FqFieldLabel(combo.label, mandatory: combo.mandatory),
            ),
          ),
          const SizedBox(height: FqSpacing.s1 + FqSpacing.s0_5),
          Semantics(
            container: true,
            button: true,
            enabled: combo.enabled,
            isRequired: combo.mandatory ? true : null,
            label: combo.label,
            value: shown ?? combo.hint,
            // The anchor opens by a press of its own, which knows nothing of
            // [FqComboBox.enabled].
            child: IgnorePointer(
              ignoring: !combo.enabled,
              child: SearchAnchor(
                searchController: _search,
                isFullScreen: false,
                viewConstraints: const BoxConstraints(maxHeight: 320),
                viewBackgroundColor: colors.surface,
                viewHintText: combo.searchLabel,
                viewLeading: const Icon(Icons.search),
                viewShape: const RoundedRectangleBorder(
                  borderRadius: FqRadii.mdAll,
                ),
                viewBuilder: (_) => _list(),
                // Ticks left without the button are not a choice.
                viewOnClose: () =>
                    _ticked.value = Set<T>.of(widget.combo.values),
                builder: (context, controller) => Material(
                  color: colors.soft,
                  shape: RoundedRectangleBorder(
                    borderRadius: FqRadii.mdAll,
                    side: BorderSide(
                      color: error == null ? colors.line : colors.dangerInk,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: FqRadii.mdAll,
                    focusNode: _field,
                    // The anchor says the press, for this and for its own.
                    excludeFromSemantics: true,
                    onTap: combo.enabled ? _open : null,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: FqSizes.touchMin,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: FqSpacing.s4,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: ExcludeSemantics(
                                child: Text(
                                  shown ?? combo.hint ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodyLarge?.copyWith(
                                    color: shown == null
                                        ? colors.muted
                                        : colors.ink,
                                  ),
                                ),
                              ),
                            ),
                            Icon(Icons.expand_more, color: colors.muted),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // The list is drawn by [_list], which hears of more than the search.
                suggestionsBuilder: (_, _) => const <Widget>[],
              ),
            ),
          ),
          if (error != null) ...<Widget>[
            const SizedBox(height: FqSpacing.s1 + 2),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: text.bodySmall?.copyWith(color: colors.dangerInk),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The choices found, and under them a button that stays in reach while they
  /// scroll: the end of several choices, or the action of a single one.
  Widget _list() => ListenableBuilder(
    listenable: Listenable.merge(<Listenable>[_search, _shownCombo]),
    builder: (context, _) {
      final combo = widget.combo;
      final list = ListView(
        padding: EdgeInsets.zero,
        children: combo.multi
            ? _multiRows(_search.text)
            : _singleRows(_search.text),
      );
      if (combo.action == null && !combo.multi) return list;
      return Column(
        children: <Widget>[
          Expanded(child: list),
          Divider(height: 1, color: FqColors.of(context).line),
          Padding(
            padding: const EdgeInsets.all(FqSpacing.s3),
            child: _button(),
          ),
        ],
      );
    },
  );

  Widget _button() {
    final combo = widget.combo;
    if (combo.action case final action?) {
      return FqButton(
        label: action.label,
        icon: action.icon,
        variant: FqButtonVariant.outlined,
        expand: true,
        onPressed: () {
          _close();
          action.onPressed();
        },
      );
    }
    return FqButton(
      label: combo.doneLabel!,
      expand: true,
      onPressed: () {
        combo.onChangedSet?.call(Set<T>.of(_ticked.value));
        _close();
      },
    );
  }

  Widget _empty() => Builder(
    builder: (context) => Padding(
      padding: const EdgeInsets.all(FqSpacing.s6),
      child: Text(
        widget.combo.emptyLabel,
        textAlign: TextAlign.center,
        style: TextStyle(color: FqColors.of(context).muted),
      ),
    ),
  );

  List<Widget> _singleRows(String typed) {
    final combo = widget.combo;
    final found = _found(typed);
    final clear = combo.clearLabel;
    return <Widget>[
      if (clear != null && typed.trim().isEmpty)
        ListTile(
          title: Text(clear),
          selected: combo.value == null,
          onTap: () {
            combo.onChanged?.call(null);
            _close();
          },
        ),
      if (found.isEmpty) _empty(),
      for (final (value, name) in found)
        Builder(
          builder: (context) {
            final picked = combo.value == value;
            return ListTile(
              title: Text(name),
              selected: picked,
              trailing: picked
                  ? Icon(Icons.check, color: FqColors.of(context).primary)
                  : null,
              onTap: () {
                combo.onChanged?.call(value);
                _close();
              },
            );
          },
        ),
    ];
  }

  /// Each row listens by itself, so that only the rows seen are built.
  List<Widget> _multiRows(String typed) {
    final found = _found(typed);
    final all = widget.combo.allLabel;
    return <Widget>[
      if (all != null && found.isNotEmpty)
        ValueListenableBuilder<Set<T>>(
          valueListenable: _ticked,
          builder: (context, ticked, _) {
            final count = found.where((o) => ticked.contains(o.$1)).length;
            final shown = <T>{for (final (value, _) in found) value};
            return CheckboxListTile(
              tristate: true,
              value: count == 0 ? false : (count == found.length ? true : null),
              title: Text(all),
              onChanged: (_) => _ticked.value = count == found.length
                  ? ticked.difference(shown)
                  : ticked.union(shown),
            );
          },
        ),
      if (found.isEmpty) _empty(),
      for (final (value, name) in found)
        ValueListenableBuilder<Set<T>>(
          valueListenable: _ticked,
          builder: (context, ticked, _) => CheckboxListTile(
            value: ticked.contains(value),
            title: Text(name),
            onChanged: (on) => _ticked.value = on ?? false
                ? <T>{...ticked, value}
                : ticked.difference(<T>{value}),
          ),
        ),
    ];
  }
}
