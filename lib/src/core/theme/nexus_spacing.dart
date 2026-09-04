/// Spacing, radii and layout metrics from `tokens/spacing.css`, adjusted for iOS.
///
/// The step scale [xxs] through [xxl] is already the 4/8pt grid iOS lays out on, so it carries
/// over from the design system unchanged. Only the two desktop-only measurements move: a 96px
/// gap between sections and a 1280px container describe a monitor, not a phone.
abstract final class NexusSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// The gap between major sections of a screen. 96px on desktop, which collapses onto the top
  /// of the step scale once the viewport is a phone rather than a page.
  static const double section = 48;

  /// Apple's standard content inset from the edge of the screen. Replaces the design system's
  /// `--container-max` and `--content-col`, which bound a desktop column and mean nothing here.
  static const double screenMargin = 16;

  /// The smallest square iOS expects to be tappable. Not a design-system value — a platform
  /// floor that any control has to clear regardless of how it is styled.
  static const double minimumTapTarget = 44;
}

/// Corner radii from `tokens/spacing.css`, unchanged: the scale is already phone-appropriate.
abstract final class NexusRadius {
  static const double none = 0;
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 16;

  /// The pill radius. Any value past half the shorter side gives the same shape.
  static const double full = 9999;
}
