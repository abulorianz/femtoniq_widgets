import 'package:material_ui/material_ui.dart';

import '../marks/fq_badged_icon.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// One place of the app's navigation.
final class FqDestination {
  /// A place named [label].
  const FqDestination({
    required this.label,
    required this.icon,
    this.shortcut,
    this.inBottomBar = false,
    this.barSlot = 0,
    this.badge = 0,
  });

  /// The name of the place.
  final String label;

  /// Its mark.
  final IconData icon;

  /// Shown beside the label in the wide side menu, such as «F3».
  final String? shortcut;

  /// One of the places of a phone's bottom bar; the others are behind
  /// [FqAppShell.moreDestination] there.
  final bool inBottomBar;

  /// Its place in the bottom bar, from the start; the side menu and the rail
  /// keep the list's order.
  final int barSlot;

  /// What waits there, shown as a number on the place when above zero.
  final int badge;
}

/// The frame of every page: a full side menu on a large window, a rail on a
/// medium one, and a bottom bar on a phone. The body takes the rest of the
/// window and scrolls itself.
class FqAppShell extends StatelessWidget {
  /// A frame around [body].
  const FqAppShell({
    required this.brand,
    required this.brandIcon,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.body,
    required this.navigationLabel,
    this.switcher,
    this.footer,
    this.moreDestination,
    this.floatingActionButton,
    super.key,
  });

  /// The app's name at the top of the side menu.
  final String brand;

  /// The app's mark, beside its name in the side menu and alone on the rail.
  final IconData brandIcon;

  /// The places, in the order of the side menu.
  final List<FqDestination> destinations;

  /// Index into [destinations]; `-1` when none is current.
  final int selected;

  /// Called with the index of the picked place, or `-1` for [moreDestination].
  final ValueChanged<int> onSelected;

  /// The page shown now.
  final Widget body;

  /// The navigation's label for a screen reader.
  final String navigationLabel;

  /// Under the brand in the side menu, such as what switches the branch.
  final Widget? switcher;

  /// At the bottom of the side menu, such as the name of who is signed in.
  final Widget? footer;

  /// Last in the bottom bar, for the places that are not in it.
  final FqDestination? moreDestination;

  /// Floats over the body.
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final size = FqSizeClass.fromWidthOf(MediaQuery.sizeOf(context));
    final inBar =
        destinations.where((place) => place.inBottomBar).length +
        (moreDestination == null ? 0 : 1);
    return Scaffold(
      backgroundColor: colors.bg,
      floatingActionButton: floatingActionButton,
      // A bar is a choice between two places at least.
      bottomNavigationBar: size == FqSizeClass.compact && inBar > 1
          ? _BottomBar(
              destinations: destinations,
              selected: selected,
              onSelected: onSelected,
              more: moreDestination,
              label: navigationLabel,
            )
          : null,
      // Each page's own bar runs under the status bar and keeps its icons
      // clear of it.
      body: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (size == FqSizeClass.large)
              SafeArea(
                bottom: false,
                child: _SideMenu(
                  brand: brand,
                  brandIcon: brandIcon,
                  destinations: destinations,
                  selected: selected,
                  onSelected: onSelected,
                  switcher: switcher,
                  footer: footer,
                  label: navigationLabel,
                ),
              )
            else if (size == FqSizeClass.medium)
              SafeArea(
                bottom: false,
                child: _Rail(
                  brandIcon: brandIcon,
                  destinations: destinations,
                  selected: selected,
                  onSelected: onSelected,
                  label: navigationLabel,
                ),
              ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.icon, this.size = 36});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.hero,
          borderRadius: FqRadii.smAll,
        ),
        child: Icon(icon, size: size * 0.55, color: colors.heroInk),
      ),
    );
  }
}

class _SideMenu extends StatelessWidget {
  const _SideMenu({
    required this.brand,
    required this.brandIcon,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.label,
    this.switcher,
    this.footer,
  });

  final String brand;

  /// The app's mark, beside its name in the side menu and alone on the rail.
  final IconData brandIcon;

  final List<FqDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;
  final String label;
  final Widget? switcher;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final site = switcher;
    final bottom = footer;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: BorderDirectional(end: BorderSide(color: colors.line)),
      ),
      child: SizedBox(
        width: 248,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FqSpacing.s4,
            vertical: FqSpacing.s6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const SizedBox(width: FqSpacing.s2),
                  _BrandMark(icon: brandIcon),
                  const SizedBox(width: FqSpacing.s3),
                  // A long name shrinks to the menu rather than overflowing.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(brand, maxLines: 1, style: text.titleLarge),
                    ),
                  ),
                ],
              ),
              if (site != null) ...<Widget>[
                const SizedBox(height: FqSpacing.s5),
                site,
              ],
              const SizedBox(height: FqSpacing.s5),
              Expanded(
                child: Semantics(
                  label: label,
                  container: true,
                  child: ListView(
                    children: <Widget>[
                      for (final (index, place) in destinations.indexed)
                        _SideItem(
                          place: place,
                          selected: index == selected,
                          onTap: () => onSelected(index),
                        ),
                    ],
                  ),
                ),
              ),
              if (bottom != null) ...<Widget>[
                Divider(color: colors.line, height: FqSpacing.s6),
                bottom,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.place,
    required this.selected,
    required this.onTap,
  });

  final FqDestination place;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final key = place.shortcut;
    return Padding(
      padding: const EdgeInsets.only(bottom: FqSpacing.s0_5),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? colors.soft : Colors.transparent,
          borderRadius: FqRadii.smAll,
          child: InkWell(
            borderRadius: FqRadii.smAll,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: FqSizes.touchMin),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FqSpacing.s3,
                  vertical: FqSpacing.s1,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        place.label,
                        style: text.bodyMedium?.copyWith(
                          color: selected ? colors.primary : colors.ink,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (place.badge > 0)
                      Badge(
                        backgroundColor: colors.dangerInk,
                        label: Text(
                          place.badge > 99 ? '99+' : '${place.badge}',
                        ),
                      ),
                    if (place.badge > 0 && key != null)
                      const SizedBox(width: FqSpacing.s2),
                    if (key != null)
                      Text(
                        key,
                        style: text.labelSmall?.copyWith(color: colors.muted),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.brandIcon,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.label,
  });

  /// Room for the longest name of a place, with air beside it.
  static const double _width = 104;

  final IconData brandIcon;
  final List<FqDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: BorderDirectional(end: BorderSide(color: colors.line)),
      ),
      child: SizedBox(
        width: _width,
        child: Semantics(
          label: label,
          container: true,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: FqSpacing.s5),
            children: <Widget>[
              Center(child: _BrandMark(icon: brandIcon, size: 40)),
              const SizedBox(height: FqSpacing.s5),
              for (final (index, place) in destinations.indexed)
                _RailItem(
                  place: place,
                  selected: index == selected,
                  onTap: () => onSelected(index),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.place,
    required this.selected,
    required this.onTap,
  });

  final FqDestination place;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final ink = selected ? colors.primary : colors.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FqSpacing.s2,
        vertical: FqSpacing.s1,
      ),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? colors.soft : Colors.transparent,
          borderRadius: FqRadii.mdAll,
          child: InkWell(
            borderRadius: FqRadii.mdAll,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FqSpacing.s2,
                  vertical: FqSpacing.s1,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    FqBadgedIcon(
                      icon: place.icon,
                      count: place.badge,
                      size: 22,
                      color: ink,
                    ),
                    const SizedBox(height: FqSpacing.s1),
                    Text(
                      place.label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: ink,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.label,
    this.more,
  });

  final List<FqDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;
  final String label;
  final FqDestination? more;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final shown = <(int, FqDestination)>[
      for (final (index, place) in destinations.indexed)
        if (place.inBottomBar) (index, place),
    ]..sort((a, b) => a.$2.barSlot.compareTo(b.$2.barSlot));
    final extra = more;
    final current = shown.indexWhere((entry) => entry.$1 == selected);
    final moreIndex = shown.length;
    final isNone = current < 0 && extra == null;
    bool isCurrent(Set<WidgetState> states) =>
        !isNone && states.contains(WidgetState.selected);
    NavigationDestination item(FqDestination place) => NavigationDestination(
      icon: FqBadgedIcon(
        icon: place.icon,
        count: place.badge,
        color: colors.muted,
      ),
      selectedIcon: FqBadgedIcon(
        icon: place.icon,
        count: place.badge,
        color: colors.onPrimary,
      ),
      label: place.label,
    );
    // A clear surface over a thin line and a soft shadow, the current place
    // on a filled pill, every label always shown.
    return Semantics(
      label: label,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.line)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => text.labelMedium?.copyWith(
                color: isCurrent(states) ? colors.primary : colors.muted,
                fontWeight: isCurrent(states)
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ),
          child: NavigationBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            elevation: 0,
            indicatorColor: isNone ? Colors.transparent : colors.primary,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            // The bar asks for one even where none is the current place: the
            // first then looks like the others.
            selectedIndex: isNone ? 0 : (current < 0 ? moreIndex : current),
            onDestinationSelected: (index) {
              if (index < shown.length) {
                onSelected(shown[index].$1);
              } else {
                onSelected(-1);
              }
            },
            destinations: <Widget>[
              for (final (index, place) in shown)
                if (isNone)
                  // Said without «selected», which the bar says of its first.
                  Semantics(
                    container: true,
                    button: true,
                    label: place.label,
                    onTap: () => onSelected(index),
                    excludeSemantics: true,
                    child: item(place),
                  )
                else
                  item(place),
              if (extra != null) item(extra),
            ],
          ),
        ),
      ),
    );
  }
}
