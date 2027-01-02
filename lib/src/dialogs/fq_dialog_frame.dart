import 'package:material_ui/material_ui.dart';

import '../text/fq_balanced_text.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';

/// Opens a dialog. The ground around it closes it if it [closesOutside], and it
/// scales in from 90% with a fade. Where the system asks for less motion it
/// simply appears.
Future<T?> fqOpenDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool closesOutside = true,
}) {
  final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: closesOutside,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    // The same black in both themes.
    barrierColor: Colors.black54,
    transitionDuration: still ? Duration.zero : _openDuration,
    transitionBuilder: (_, animation, _, child) =>
        still ? child : _Opening(animation: animation, child: child),
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
  );
}

const Duration _openDuration = Duration(milliseconds: 200);

/// Scales and fades a dialog in. The curve is made once and let go with the
/// dialog, where the builder of the route would make one for every frame.
class _Opening extends StatefulWidget {
  const _Opening({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_Opening> createState() => _OpeningState();
}

class _OpeningState extends State<_Opening> {
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeOutBack,
    reverseCurve: Curves.easeIn,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.9,
    end: 1,
  ).animate(_curve);

  @override
  void dispose() {
    _curve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: widget.animation,
    child: ScaleTransition(scale: _scale, child: widget.child),
  );
}

/// The look of every dialog: the tone's icon in a circle, a bold centred
/// title, and the buttons stacked full width.
class FqDialogFrame extends StatelessWidget {
  /// A dialog around [content].
  const FqDialogFrame({
    required this.title,
    required this.tone,
    required this.content,
    required this.actions,
    this.icon,
    super.key,
  });

  /// What it is about.
  final String? title;

  /// The color of its mark.
  final FqTone tone;

  /// Shown in place of the [tone]'s own.
  final IconData? icon;

  /// What stands between the title and the buttons.
  final Widget content;

  /// Stacked full width, the main one first.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final (:ink, :ground) = fqToneColors(context, tone);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Dialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        insetPadding: const EdgeInsets.all(FqSpacing.s6),
        shape: const RoundedRectangleBorder(borderRadius: FqRadii.xlAll),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              FqSpacing.s6,
              FqSpacing.s6,
              FqSpacing.s6,
              FqSpacing.s5,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: ExcludeSemantics(
                    child: Container(
                      padding: const EdgeInsets.all(FqSpacing.s4),
                      decoration: BoxDecoration(
                        color: ground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon ?? fqToneIcon(tone),
                        size: 36,
                        color: ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: FqSpacing.s4),
                if (title case final title?) ...<Widget>[
                  Semantics(
                    header: true,
                    child: FqBalancedText(
                      title,
                      textAlign: TextAlign.center,
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: FqSpacing.s3),
                ],
                content,
                const SizedBox(height: FqSpacing.s6),
                for (final (index, action) in actions.indexed) ...<Widget>[
                  if (index > 0) const SizedBox(height: FqSpacing.s2),
                  action,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A dialog is a short question, not a page.
  static const double _maxWidth = 400;
}
