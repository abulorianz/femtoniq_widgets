import 'package:material_ui/material_ui.dart';

import '../buttons/fq_button.dart';
import '../text/fq_balanced_text.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// An empty list or page: what is missing and the first thing to do. It rises
/// in gently, unless the system asks for less motion.
class FqEmptyView extends StatelessWidget {
  /// Says that [title] is missing.
  const FqEmptyView({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// What is missing.
  final IconData icon;

  /// What is missing, in a few words.
  final String title;

  /// What to do about it.
  final String message;

  /// Shown with [onAction] only.
  final String? actionLabel;

  /// The first thing to do.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final label = actionLabel;
    final action = onAction;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _Badge(icon: icon, ink: colors.primary, ground: colors.soft),
        const SizedBox(height: FqSpacing.s6),
        FqBalancedText(
          title,
          style: text.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: FqSpacing.s2),
        FqBalancedText(
          message,
          style: text.bodyMedium?.copyWith(color: colors.muted, height: 1.6),
          textAlign: TextAlign.center,
        ),
        if (label != null && action != null) ...<Widget>[
          const SizedBox(height: FqSpacing.s6),
          FqButton(label: label, onPressed: action),
        ],
      ],
    );
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(FqSpacing.s8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: still
              ? content
              : TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 360),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 16 * (1 - value)),
                      child: child,
                    ),
                  ),
                  child: content,
                ),
        ),
      ),
    );
  }
}

/// A page that could not load: what happened, and trying again.
class FqErrorView extends StatelessWidget {
  /// Says that [title] happened.
  const FqErrorView({
    required this.title,
    required this.message,
    this.retryLabel,
    this.onRetry,
    this.icon = Icons.cloud_off_rounded,
    this.compact = false,
    super.key,
  });

  /// What happened, in a few words.
  final String title;

  /// What to do about it.
  final String message;

  /// Shown with [onRetry] only.
  final String? retryLabel;

  /// Tries again.
  final VoidCallback? onRetry;

  /// What went wrong.
  final IconData icon;

  /// Smaller, for a part of a page.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final label = retryLabel;
    final retry = onRetry;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(FqSpacing.s6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _Badge(
                icon: icon,
                ink: colors.dangerInk,
                ground: colors.dangerBg,
                small: compact,
              ),
              const SizedBox(height: FqSpacing.s5),
              FqBalancedText(
                title,
                style: compact ? text.titleMedium : text.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: FqSpacing.s2),
              FqBalancedText(
                message,
                style: text.bodyMedium?.copyWith(
                  color: colors.muted,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              if (label != null && retry != null) ...<Widget>[
                const SizedBox(height: FqSpacing.s6),
                FqButton(
                  label: label,
                  onPressed: retry,
                  icon: Icons.refresh_rounded,
                  variant: FqButtonVariant.outlined,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.ink,
    required this.ground,
    this.small = false,
  });

  final IconData icon;
  final Color ink;
  final Color ground;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final size = small ? 64.0 : 96.0;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: ground, shape: BoxShape.circle),
        child: Icon(icon, size: size * 0.45, color: ink),
      ),
    );
  }
}
