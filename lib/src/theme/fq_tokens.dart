import 'package:flutter/painting.dart';

/// Spaces, in logical pixels.
abstract final class FqSpacing {
  /// 2.
  static const double s0_5 = 2;

  /// 4.
  static const double s1 = 4;

  /// 8.
  static const double s2 = 8;

  /// 12.
  static const double s3 = 12;

  /// 16, the padding of a compact screen.
  static const double s4 = 16;

  /// 20.
  static const double s5 = 20;

  /// 24, the padding of a medium screen.
  static const double s6 = 24;

  /// 32, the padding of a large screen.
  static const double s8 = 32;

  /// 48.
  static const double s12 = 48;
}

/// Corner radii, in logical pixels.
abstract final class FqRadii {
  /// Keyboard hints and other small marks.
  static const double xs = 6;

  /// Items of the side navigation.
  static const double sm = 12;

  /// Fields and boxes.
  static const double md = 16;

  /// Small cards.
  static const double lg = 22;

  /// Main cards.
  static const double xl = 28;

  /// Buttons, chips and switches: always round.
  static const double pill = 999;

  /// [xs] on every corner.
  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));

  /// [sm] on every corner.
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));

  /// [md] on every corner.
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));

  /// [lg] on every corner.
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));

  /// [xl] on every corner.
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));

  /// [pill] on every corner.
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Sizes that do not change with the screen.
abstract final class FqSizes {
  /// The least height and width of anything that is pressed.
  static const double touchMin = 48;

  /// The height of the main button of a page.
  static const double buttonPrimary = 56;
}

/// How much room a page has, by its width.
enum FqSizeClass {
  /// Below 600: one column, navigation at the bottom.
  compact,

  /// From 600 and below 1200: navigation in a rail.
  medium,

  /// From 1200: navigation at the side, with its words.
  large;

  /// The width where [compact] ends.
  static const double compactBelow = 600;

  /// The width where [large] starts.
  static const double largeFrom = 1200;

  /// The class of a page that is [width] wide.
  static FqSizeClass fromWidth(double width) {
    if (width < compactBelow) {
      return FqSizeClass.compact;
    }
    return width < largeFrom ? FqSizeClass.medium : FqSizeClass.large;
  }

  /// The class of a page of [size].
  static FqSizeClass fromWidthOf(Size size) => fromWidth(size.width);

  /// The space between the page's edge and what is on it.
  double get screenPadding => switch (this) {
    FqSizeClass.compact => FqSpacing.s4,
    FqSizeClass.medium => FqSpacing.s6,
    FqSizeClass.large => FqSpacing.s8,
  };
}
