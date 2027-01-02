import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// A placeholder shape of a page that is still loading. Lay blocks out where
/// the real content will be, inside an [FqShimmer].
class FqSkeletonBlock extends StatelessWidget {
  /// A block that is [height] high.
  const FqSkeletonBlock({
    required this.height,
    this.width,
    this.radius = FqRadii.smAll,
    super.key,
  });

  /// Its height.
  final double height;

  /// `null` fills the available width.
  final double? width;

  /// Its corners.
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: FqColors.of(context).line,
        borderRadius: radius,
      ),
    );
  }
}

/// A light that sweeps across [child] in the reading direction. It stays still
/// when the system asks for less motion.
class FqShimmer extends StatefulWidget {
  /// A light over [child].
  const FqShimmer({required this.child, super.key});

  /// What the light goes over.
  final Widget child;

  /// One sweep across the child.
  static const Duration period = Duration(milliseconds: 1400);

  @override
  State<FqShimmer> createState() => _FqShimmerState();
}

class _FqShimmerState extends State<FqShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: FqShimmer.period,
  );

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_still) {
      return widget.child;
    }
    final colors = FqColors.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: _sweep,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          colors: <Color>[colors.line, colors.surface, colors.line],
          stops: const <double>[0.35, 0.5, 0.65],
          transform: _Sweep(_sweep.value, rtl: rtl),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

/// Moves the gradient from one side of the bounds to the other.
final class _Sweep extends GradientTransform {
  const _Sweep(this.progress, {required this.rtl});

  final double progress;
  final bool rtl;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final offset = bounds.width * (progress * 2 - 1);
    return Matrix4.translationValues(rtl ? -offset : offset, 0, 0);
  }
}
