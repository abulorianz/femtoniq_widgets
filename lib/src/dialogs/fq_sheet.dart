import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// The inside of every sheet: the title, a button that closes it, a line, and
/// the [child] that scrolls under them.
///
/// It is as tall as its content. On a phone, content longer than [_phoneShare]
/// of the height starts there and the sheet grows as it is dragged up; on a
/// wider screen, where a mouse scrolls it, it takes up to [_wideShare] at once.
class FqSheetFrame extends StatefulWidget {
  /// A sheet around [child].
  const FqSheetFrame({required this.title, required this.child, super.key});

  /// What it is about.
  final String title;

  /// The content, which scrolls.
  final Widget child;

  static const double _phoneShare = 0.7;
  static const double _wideShare = 0.9;

  /// Dragged under this share, it closes.
  static const double _closeShare = 0.35;

  @override
  State<FqSheetFrame> createState() => _FqSheetFrameState();
}

class _FqSheetFrameState extends State<FqSheetFrame> {
  /// The content is longer than what the sheet starts with, so it grows.
  final ValueNotifier<bool> _grows = ValueNotifier<bool>(false);

  /// Keeps the content's own state when the sheet begins to grow.
  final GlobalKey _content = GlobalKey();

  @override
  void dispose() {
    _grows.dispose();
    super.dispose();
  }

  bool _onMetrics(ScrollMetricsNotification notice) {
    if (notice.depth == 0 && notice.metrics.maxScrollExtent > 0) {
      _grows.value = true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final phone =
        FqSizeClass.fromWidthOf(MediaQuery.sizeOf(context)) ==
        FqSizeClass.compact;
    final share = phone ? FqSheetFrame._phoneShare : FqSheetFrame._wideShare;
    return Padding(
      // Above the phone's own buttons, or above the keyboard while that
      // covers them.
      padding: EdgeInsets.only(
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: LayoutBuilder(
        builder: (context, box) => ValueListenableBuilder<bool>(
          valueListenable: _grows,
          builder: (context, grows, _) => phone && grows
              ? DraggableScrollableSheet(
                  expand: false,
                  initialChildSize: share,
                  minChildSize: FqSheetFrame._closeShare,
                  maxChildSize: 1,
                  snap: true,
                  snapSizes: <double>[share],
                  builder: (context, controller) => _scroll(controller),
                )
              : ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight * share),
                  child: NotificationListener<ScrollMetricsNotification>(
                    onNotification: _onMetrics,
                    child: _scroll(null),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _scroll(ScrollController? controller) => CustomScrollView(
    controller: controller,
    shrinkWrap: controller == null,
    slivers: <Widget>[
      PinnedHeaderSliver(child: _SheetHeader(title: widget.title)),
      SliverPadding(
        padding: const EdgeInsets.all(FqSpacing.s5),
        sliver: SliverToBoxAdapter(
          child: KeyedSubtree(key: _content, child: widget.child),
        ),
      ),
    ],
  );
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          FqSpacing.s5,
          0,
          FqSpacing.s3,
          FqSpacing.s2,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: const Icon(Icons.close_rounded),
              color: colors.muted,
              constraints: const BoxConstraints.tightFor(
                width: FqSizes.touchMin,
                height: FqSizes.touchMin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
