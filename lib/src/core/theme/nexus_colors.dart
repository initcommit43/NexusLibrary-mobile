import 'package:flutter/material.dart';

import 'nexus_palette.dart';

/// The design system's semantic colour aliases, per brightness.
///
/// These exist because Material's [ColorScheme] has no slot for most of them: the system
/// distinguishes a page canvas from a card surface, and heading from body from meta from
/// disabled text, where Material offers `surface` and `onSurface`. Reading tokens by their own
/// names also keeps a screen traceable back to `tokens/colors.css`.
@immutable
class NexusColors extends ThemeExtension<NexusColors> {
  const NexusColors({
    required this.pageSurface,
    required this.cardSurface,
    required this.elevatedSurface,
    required this.filterSurface,
    required this.hairline,
    required this.headingText,
    required this.bodyText,
    required this.metaText,
    required this.disabledText,
    required this.link,
  });

  /// Mirrors the `--surface-*` and `--text-*` aliases the system publishes for light.
  ///
  /// Two fields have no published light alias: [elevatedSurface] and [filterSurface] take
  /// `--color-surface-soft` and `--color-surface-filter`, which are existing light-surface
  /// tokens rather than new values.
  ///
  /// [pageSurface] and [cardSurface] read against their token names on purpose. The design
  /// grounds a screen in `--color-surface-card` and raises cards off it with the lighter
  /// `--color-canvas-light`, which is the arrangement the mockups use: a cool grey page with
  /// near-white cards on it. Taking the names literally would put the lighter value behind the
  /// darker one and leave every card invisible.
  factory NexusColors.light() => const NexusColors(
    pageSurface: NexusPalette.surfaceCard,
    cardSurface: NexusPalette.canvasLight,
    elevatedSurface: NexusPalette.surfaceSoft,
    filterSurface: NexusPalette.surfaceFilter,
    hairline: NexusPalette.hairlineLight,
    headingText: NexusPalette.ink,
    bodyText: NexusPalette.bodyLight,
    metaText: NexusPalette.muteLight,
    disabledText: NexusPalette.ashLight,
    link: NexusPalette.linkLight,
  );

  /// Mirrors the `--*-dark` aliases.
  ///
  /// The system publishes no dark disabled-text alias; [disabledText] takes
  /// `--color-ash-dark`, which is the dark counterpart of the light disabled token by the
  /// system's own naming.
  factory NexusColors.dark() => const NexusColors(
    pageSurface: NexusPalette.canvasDark,
    cardSurface: NexusPalette.surfaceDarkCard,
    elevatedSurface: NexusPalette.surfaceDarkElevated,
    filterSurface: NexusPalette.surfaceFilter,
    hairline: NexusPalette.hairlineDark,
    headingText: NexusPalette.onDark,
    bodyText: NexusPalette.bodyDark,
    metaText: NexusPalette.muteDark,
    disabledText: NexusPalette.ashDark,
    link: NexusPalette.linkDark,
  );

  final Color pageSurface;
  final Color cardSurface;
  final Color elevatedSurface;
  final Color filterSurface;
  final Color hairline;
  final Color headingText;
  final Color bodyText;
  final Color metaText;
  final Color disabledText;
  final Color link;

  /// Shorthand for the lookup every widget would otherwise spell out.
  static NexusColors of(BuildContext context) =>
      Theme.of(context).extension<NexusColors>()!;

  @override
  NexusColors copyWith({
    Color? pageSurface,
    Color? cardSurface,
    Color? elevatedSurface,
    Color? filterSurface,
    Color? hairline,
    Color? headingText,
    Color? bodyText,
    Color? metaText,
    Color? disabledText,
    Color? link,
  }) {
    return NexusColors(
      pageSurface: pageSurface ?? this.pageSurface,
      cardSurface: cardSurface ?? this.cardSurface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      filterSurface: filterSurface ?? this.filterSurface,
      hairline: hairline ?? this.hairline,
      headingText: headingText ?? this.headingText,
      bodyText: bodyText ?? this.bodyText,
      metaText: metaText ?? this.metaText,
      disabledText: disabledText ?? this.disabledText,
      link: link ?? this.link,
    );
  }

  @override
  NexusColors lerp(ThemeExtension<NexusColors>? other, double t) {
    if (other is! NexusColors) return this;
    return NexusColors(
      pageSurface: Color.lerp(pageSurface, other.pageSurface, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      filterSurface: Color.lerp(filterSurface, other.filterSurface, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      headingText: Color.lerp(headingText, other.headingText, t)!,
      bodyText: Color.lerp(bodyText, other.bodyText, t)!,
      metaText: Color.lerp(metaText, other.metaText, t)!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      link: Color.lerp(link, other.link, t)!,
    );
  }
}
