import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/fq_tokens.dart';
import 'fq_app_bar.dart';

/// The head of a page inside an [FqAppShell]: its [FqAppBar], from plain texts.
class FqPageHeader extends StatelessWidget implements PreferredSizeWidget {
  /// A head that says [title].
  const FqPageHeader({
    required this.title,
    this.eyebrow,
    this.onBack,
    this.backTooltip,
    this.actions = const <Widget>[],
    this.menu = const <FqMenuItem>[],
    this.menuTooltip,
    this.search,
    this.onEyebrowTap,
    this.eyebrowTooltip,
    super.key,
  }) : assert(
         onBack == null || backTooltip != null,
         'A back button needs its screen-reader label.',
       );

  /// The name of the page.
  final String title;

  /// The small line above the title, such as the place it belongs to.
  final String? eyebrow;

  /// Shows a back button when set.
  final VoidCallback? onBack;

  /// The back button's label for a screen reader; give it with [onBack].
  final String? backTooltip;

  /// Icon buttons at the end of the bar, such as a filter.
  final List<Widget> actions;

  /// The page's other actions, each with its name, behind «more».
  final List<FqMenuItem> menu;

  /// The «more» button's label for a screen reader; give it with [menu].
  final String? menuTooltip;

  /// The page's search in the bar, when it searches.
  final FqAppBarSearch? search;

  /// Makes the heading a button, such as one that switches the place.
  final VoidCallback? onEyebrowTap;

  /// That button's label for a screen reader; give it with [onEyebrowTap].
  final String? eyebrowTooltip;

  @override
  Size get preferredSize => const Size.fromHeight(FqAppBar.height);

  @override
  Widget build(BuildContext context) => FqAppBar(
    title: Text(title),
    subtitle: eyebrow,
    onBack: onBack,
    backTooltip: backTooltip,
    actions: actions,
    menu: menu,
    menuTooltip: menuTooltip,
    search: search,
    onSubtitleTap: onEyebrowTap,
    subtitleTooltip: eyebrowTooltip,
  );
}

/// The main action of a page, the floating button.
final class FqPageAction {
  /// An action that says [label].
  const FqPageAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  /// What it does.
  final String label;

  /// Shown before the label.
  final IconData icon;

  /// `null` turns the button off.
  final VoidCallback? onPressed;
}

/// A page inside an [FqAppShell]: the [header] as its bar, the body under it,
/// and the page's main [action] floating at the bottom.
///
/// The body gets the page's [ScrollController]; give it to the body's main
/// scrolling list. Scrolling down hides the action and scrolling up brings it
/// back; past [backToTopFrom] a small «back to top» button shows above it.
/// Where the system asks for less motion, nothing slides.
class FqStandardPage extends StatefulWidget {
  /// A page under [header].
  const FqStandardPage({
    required this.header,
    required this.bodyBuilder,
    this.action,
    this.backToTopTooltip,
    super.key,
  }) : assert(
         action == null || backToTopTooltip != null,
         'The back-to-top button needs its screen-reader label.',
       );

  /// Usually a [FqPageHeader].
  final PreferredSizeWidget header;

  /// Builds the body, with the controller for its main list.
  final Widget Function(BuildContext context, ScrollController controller)
  bodyBuilder;

  /// The page's main action, or null for none.
  final FqPageAction? action;

  /// The «back to top» button's label for a screen reader. The button is there
  /// when this is given, and it has to be given with [action].
  final String? backToTopTooltip;

  /// Scrolled distance after which «back to top» shows.
  static const double backToTopFrom = 300;

  @override
  State<FqStandardPage> createState() => _FqStandardPageState();
}

class _FqStandardPageState extends State<FqStandardPage> {
  final ScrollController _controller = ScrollController();

  /// Listenables, so scrolling never rebuilds the page.
  final ValueNotifier<bool> _actionShown = ValueNotifier<bool>(true);
  final ValueNotifier<bool> _backToTopShown = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    _actionShown.dispose();
    _backToTopShown.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    _backToTopShown.value = position.pixels > FqStandardPage.backToTopFrom;
    if (position.pixels <= 0) {
      _actionShown.value = true;
      return;
    }
    switch (position.userScrollDirection) {
      case ScrollDirection.reverse:
        _actionShown.value = false;
      case ScrollDirection.forward:
        _actionShown.value = true;
      case ScrollDirection.idle:
        break;
    }
  }

  void _toTop(bool still) {
    if (!_controller.hasClients) return;
    if (still) {
      _controller.jumpTo(0);
    } else {
      _controller.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.fastOutSlowIn,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = FqSizeClass.fromWidthOf(MediaQuery.sizeOf(context));
    final gap = size == FqSizeClass.compact ? FqSpacing.s3 : FqSpacing.s4;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: widget.header,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _floating(context),
      // The whole width: a list fills it with cards, and a narrow body
      // centers itself.
      body: Padding(
        padding: EdgeInsetsDirectional.only(top: gap),
        child: SizedBox.expand(child: widget.bodyBuilder(context, _controller)),
      ),
    );
  }

  Widget? _floating(BuildContext context) {
    final action = widget.action;
    if (action == null && widget.backToTopTooltip == null) return null;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = still ? Duration.zero : const Duration(milliseconds: 200);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ValueListenableBuilder<bool>(
          valueListenable: _backToTopShown,
          builder: (context, shown, _) => _Fade(
            shown: shown,
            duration: duration,
            child: Padding(
              padding: const EdgeInsets.only(bottom: FqSpacing.s3),
              child: FloatingActionButton.small(
                heroTag: null,
                tooltip: widget.backToTopTooltip,
                onPressed: () => _toTop(still),
                child: const Icon(Icons.vertical_align_top_rounded),
              ),
            ),
          ),
        ),
        if (action != null)
          ValueListenableBuilder<bool>(
            valueListenable: _actionShown,
            builder: (context, shown, _) => _Fade(
              shown: shown,
              duration: duration,
              child: FloatingActionButton.extended(
                heroTag: null,
                onPressed: action.onPressed,
                icon: Icon(action.icon),
                label: Text(action.label),
              ),
            ),
          ),
      ],
    );
  }
}

/// Slides and fades a floating button out of the way, and keeps it from
/// taking taps or focus while hidden.
class _Fade extends StatelessWidget {
  const _Fade({
    required this.shown,
    required this.duration,
    required this.child,
  });

  final bool shown;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !shown,
      child: ExcludeFocus(
        excluding: !shown,
        child: ExcludeSemantics(
          excluding: !shown,
          child: AnimatedSlide(
            duration: duration,
            curve: Curves.easeOutCubic,
            offset: shown ? Offset.zero : const Offset(0, 0.6),
            child: AnimatedOpacity(
              duration: duration,
              opacity: shown ? 1 : 0,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
