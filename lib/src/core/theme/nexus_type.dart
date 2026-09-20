import 'package:flutter/painting.dart';

/// The type scale from `tokens/typography.css`, rescaled to iOS.
///
/// The design system was authored for desktop: its body tier is 18px and its largest display
/// tier 54px. Those are carried over here at the sizes Apple's Human Interface Guidelines
/// define for the default (Large) text size, because a phone reading at arm's length is not the
/// same instrument as a monitor. Weights, line-height ratios and letter-spacing are the design
/// system's own and are unchanged — only the sizes move.
///
///     tier          desktop   iOS role        size
///     displayXl       54px    Large Title     34
///     displayLg       44px    Title 1         28
///     displayMd       35px    Title 2         22
///     headingXl       28px    Title 3         20
///     headingLg       22px    Headline        17
///     headingMd       18px    Headline        17
///     bodyMd          18px    Body            17
///     bodyStrong      18px    Body            17
///     bodySm          16px    Subheadline     15
///     captionMd       14px    Footnote        13
///     captionSm       12px    Caption 2       11
///     linkMd          18px    Body            17
///     buttonLg        18px    Body            17
///     buttonMd        14px    Footnote        13
///
/// The system has six tiers above body and iOS has five sizes for them, so exactly one pair has
/// to share. [headingLg] and [headingMd] both land on Headline and stay apart by weight, which
/// is how iOS itself separates Headline from Body at 17pt.
abstract final class NexusType {
  /// Bundled under `assets/fonts` and declared in `pubspec.yaml`, weights 300–700. The design
  /// system fetches Inter from a CDN; a shipped app cannot.
  static const String fontFamily = 'Inter';

  static const TextStyle displayXl = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w300,
    height: 1.25,
    letterSpacing: -0.1,
  );

  /// The title at the head of a page.
  ///
  /// Heavier than [displayXl], which is a brand decision rather than a text tier, and the one
  /// place the scale is overridden rather than used as declared.
  ///
  /// Tracking is -3% of the size, as the design system states it. It was -3 *pixels* here and
  /// in Figma until 2026-09-20, which at 34px is nearly -9% and closed the gaps between words:
  /// single-word titles survived it and "Terms of Service" did not.
  static const TextStyle pageTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -1.02,
  );

  static const TextStyle displayLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w300,
    height: 1.25,
    letterSpacing: 0.1,
  );

  static const TextStyle displayMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w300,
    height: 1.25,
    letterSpacing: 0,
  );

  static const TextStyle headingXl = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w300,
    height: 1.25,
    letterSpacing: 0.1,
  );

  static const TextStyle headingLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w300,
    height: 1.25,
    letterSpacing: 0.1,
  );

  static const TextStyle headingMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1,
    letterSpacing: 0,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.1,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w500,
    height: 1.25,
    letterSpacing: 0.4,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0,
  );

  static const TextStyle captionMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0,
  );

  static const TextStyle captionSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.5,
    letterSpacing: 0,
  );

  /// Identical to [bodyMd] but for its letter-spacing; the system lists it separately because a
  /// link carries its own colour.
  static const TextStyle linkMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0,
  );

  static const TextStyle buttonLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: 0.45,
  );

  static const TextStyle buttonMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: 0.324,
  );
}
