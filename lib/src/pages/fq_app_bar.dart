import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../marks/fq_avatar.dart';
import '../text/fq_digits.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';

/// One labelled entry of a [FqAppBar]'s «more» menu.
final class FqMenuItem {
  /// An entry that says [label].
  const FqMenuItem({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.hue = FqHue.primary,
  });

  /// What it does.
  final String label;

  /// Its mark.
  final IconData icon;

  /// The color of its mark.
  final FqHue hue;

  /// `null` shows the entry turned off.
  final VoidCallback? onPressed;
}

/// The search of an [FqAppBar]: a button that turns the title into a field, and
/// a close mark that clears it. The page holds whether it is [open], and its
/// [text].
final class FqAppBarSearch {
  /// A search that is [open] or not.
  const FqAppBarSearch({
    required this.open,
    required this.text,
    required this.hintText,
    required this.openTooltip,
    required this.closeTooltip,
    required this.onOpen,
    required this.onClose,
    required this.onChanged,
    this.onSubmitted,
  });

  /// Whether the field is shown.
  final bool open;

  /// The text the field opens with.
  final String text;

  /// Shown while the field is empty.
  final String hintText;

  /// The search button's label for a screen reader.
  final String openTooltip;

  /// The close mark's label for a screen reader.
  final String closeTooltip;

  /// The search button was pressed.
  final VoidCallback onOpen;

  /// Closes and clears: the page searches nothing again.
  final VoidCallback onClose;

  /// Called with the text as it is typed.
  final ValueChanged<String> onChanged;

  /// Called when the keyboard's search key is pressed.
  final ValueChanged<String>? onSubmitted;
}

/// The bar of a page: a gradient with rounded lower corners, the title in the
/// middle with an optional small line above it, a few icon [actions], and the
/// other actions by name in a «more» [menu], so that the bar never crowds the
/// title. With [search], a search button comes first among the actions; open,
/// the field takes the place of the title, and a close mark the place of the
/// actions.
class FqAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// A bar that shows [title].
  const FqAppBar({
    required this.title,
    this.subtitle,
    this.onBack,
    this.backTooltip,
    this.actions = const <Widget>[],
    this.menu = const <FqMenuItem>[],
    this.menuTooltip,
    this.search,
    this.onSubtitleTap,
    this.subtitleTooltip,
    super.key,
  }) : assert(
         onSubtitleTap == null || subtitleTooltip != null,
         'A tappable subtitle needs its screen-reader label.',
       ),
       assert(
         onBack == null || backTooltip != null,
         'A back button needs its screen-reader label.',
       );

  /// The bar's height.
  static const double height = 70;

  /// The rounding of the lower corners.
  static const Radius corner = Radius.circular(15);

  /// The name of the page.
  final Widget title;

  /// The small line above the title, such as the place it belongs to.
  final String? subtitle;

  /// A back button that does this; without it, a pushed page gets the
  /// usual back button.
  final VoidCallback? onBack;

  /// The back button's label for a screen reader; give it with [onBack].
  final String? backTooltip;

  /// Icon buttons at the end of the bar; keep them few.
  final List<Widget> actions;

  /// The page's other actions, each with its name, behind «more».
  final List<FqMenuItem> menu;

  /// The «more» button's label for a screen reader; give it with [menu].
  final String? menuTooltip;

  /// The page's search in the bar, when it searches.
  final FqAppBarSearch? search;

  /// Makes the heading a button with a down mark, such as one that switches the
  /// place.
  final VoidCallback? onSubtitleTap;

  /// That button's label for a screen reader; give it with [onSubtitleTap].
  final String? subtitleTooltip;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final ink = colors.barInk;
    final back = onBack;
    final find = search;
    final open = find != null && find.open ? find : null;
    final Widget? leading = back != null
        ? IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: backTooltip,
            onPressed: back,
          )
        : (ModalRoute.of(context)?.impliesAppBarDismissal ?? false)
        ? const BackButton()
        : null;
    const shape = BorderRadius.only(bottomLeft: corner, bottomRight: corner);
    // Painted by hand, not by AppBar: its own background stayed pale. The
    // gradient runs under the status bar too, whose icons follow the bar's
    // color.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (ThemeData.estimateBrightnessForColor(colors.barStart) ==
                      Brightness.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent),
      // The edge is the ground showing under the bar, so it follows the
      // rounded corners; a solid line, no glow.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          color: colors.barEdge,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: colors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Container(
          margin: EdgeInsets.only(bottom: colors.barEdge.a == 0 ? 0 : 2),
          decoration: BoxDecoration(
            borderRadius: shape,
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[colors.barStart, colors.barEnd],
            ),
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: ink),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: ink),
              child: SafeArea(
                bottom: false,
                // The bar keeps its height, so its text grows only as far as
                // it fits, as Flutter's own bar does.
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.34,
                  child: SizedBox(
                    height: height,
                    child: NavigationToolbar(
                      leading: leading,
                      centerMiddle: open == null,
                      middle: open != null
                          ? _SearchField(search: open)
                          : _Heading(
                              title: title,
                              subtitle: subtitle,
                              onTap: onSubtitleTap,
                              tooltip: subtitleTooltip,
                            ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (open != null)
                            IconButton(
                              icon: const Icon(Icons.close_rounded),
                              tooltip: open.closeTooltip,
                              onPressed: open.onClose,
                            )
                          else ...<Widget>[
                            if (find != null)
                              IconButton(
                                icon: const Icon(Icons.search_rounded),
                                tooltip: find.openTooltip,
                                onPressed: find.onOpen,
                              ),
                            ...actions,
                            if (menu.isNotEmpty)
                              _MoreMenu(items: menu, tooltip: menuTooltip),
                          ],
                          const SizedBox(width: FqSpacing.s1),
                        ],
                      ),
                      middleSpacing: FqSpacing.s3,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The title, and the small line above it. With [onTap] both are one button,
/// with a down mark: the line alone is too low for a finger.
class _Heading extends StatelessWidget {
  const _Heading({
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.tooltip,
  });

  final Widget title;
  final String? subtitle;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final line = subtitle;
    final tap = onTap;
    final words = Semantics(
      header: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (line != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: Text(
                    line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: colors.barMuted),
                  ),
                ),
                if (tap != null)
                  Icon(Icons.expand_more, size: 16, color: colors.barMuted),
              ],
            ),
          DefaultTextStyle.merge(
            style: text.titleLarge?.copyWith(
              color: colors.barInk,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: title,
          ),
        ],
      ),
    );
    if (tap == null) return words;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        // The bar paints its own ground over the page's: the press shows on
        // this one.
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: tap,
            borderRadius: FqRadii.mdAll,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: FqSizes.touchMin),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: FqSpacing.s2),
                child: words,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An icon action of an [FqAppBar], with a dot when it is [marked], such as a
/// filter that is on.
class FqBarAction extends StatelessWidget {
  /// A button that shows [icon].
  const FqBarAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.marked = false,
    super.key,
  });

  /// What it does.
  final IconData icon;

  /// Its label, also for a screen reader.
  final String tooltip;

  /// `null` turns it off.
  final VoidCallback? onPressed;

  /// Whether a dot is shown on it.
  final bool marked;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Badge(
      isLabelVisible: marked,
      smallSize: 9,
      backgroundColor: FqColors.of(context).accent,
      child: Icon(icon),
    ),
  );
}

/// The field of an open search. It owns its controller only; the text goes to
/// the page.
class _SearchField extends StatefulWidget {
  const _SearchField({required this.search});

  final FqAppBarSearch search;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.search.text,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final search = widget.search;
    return TextField(
      controller: _controller,
      autofocus: true,
      cursorColor: colors.barInk,
      textInputAction: TextInputAction.search,
      // Digits are always 0–9, as in every Fq field.
      inputFormatters: const <TextInputFormatter>[FqDigitsFormatter()],
      style: text.titleMedium?.copyWith(color: colors.barInk),
      decoration: InputDecoration(
        hintText: search.hintText,
        hintStyle: text.titleMedium?.copyWith(color: colors.barMuted),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
      onChanged: search.onChanged,
      onSubmitted: search.onSubmitted,
    );
  }
}

class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.items, required this.tooltip});

  final List<FqMenuItem> items;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    return PopupMenuButton<int>(
      tooltip: tooltip,
      icon: const Icon(Icons.more_vert_rounded),
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shadowColor: colors.shadow.withValues(alpha: 0.18),
      position: PopupMenuPosition.under,
      menuPadding: const EdgeInsets.symmetric(vertical: FqSpacing.s2),
      shape: RoundedRectangleBorder(
        borderRadius: FqRadii.lgAll,
        side: BorderSide(color: colors.line),
      ),
      onSelected: (index) => items[index].onPressed?.call(),
      itemBuilder: (context) => <PopupMenuEntry<int>>[
        for (final (index, item) in items.indexed)
          PopupMenuItem<int>(
            value: index,
            enabled: item.onPressed != null,
            height: FqSizes.touchMin + FqSpacing.s2,
            padding: const EdgeInsets.symmetric(horizontal: FqSpacing.s4),
            child: Row(
              children: <Widget>[
                FqAvatar.icon(
                  item.icon,
                  size: 36,
                  hue: item.hue,
                  archived: item.onPressed == null,
                ),
                const SizedBox(width: FqSpacing.s3),
                Flexible(
                  child: Text(
                    item.label,
                    style: text.titleSmall?.copyWith(
                      color: item.onPressed == null ? colors.muted : colors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
