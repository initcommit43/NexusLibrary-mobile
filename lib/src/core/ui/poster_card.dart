import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../theme/nexus_colors.dart';
import '../theme/nexus_spacing.dart';
import '../theme/nexus_type.dart';

/// One cover, wherever covers are shown.
///
/// Every card is the same size whatever its title does. A two-line box is reserved even for a
/// one-line title, because a shelf of cards that each end at a different height reads as a bug
/// rather than as a layout.
class PosterCard extends StatelessWidget {
  const PosterCard({
    required this.title,
    required this.caption,
    this.coverUrl,
    this.width = defaultWidth,
    super.key,
  });

  /// What a carousel uses. A grid passes its own width so three fit the screen flush.
  static const double defaultWidth = 112;

  /// The design draws covers at 112 x 160, and every other width keeps that shape.
  static const double _coverRatio = 160 / 112;

  /// Two lines of [NexusType.bodySm]: 15pt on a 1.5 ratio.
  static const double _titleHeight = 45;

  /// One line of [NexusType.captionSm].
  static const double _captionHeight = 17;

  final String title;
  final String caption;
  final String? coverUrl;
  final double width;

  /// How tall a card of this width comes out, for a row that has to be sized before it builds.
  static double heightFor(double width) =>
      width * _coverRatio + NexusSpacing.xs + _titleHeight + NexusSpacing.xs + _captionHeight;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PosterCover(
            coverUrl: coverUrl,
            width: width,
            height: width * _coverRatio,
          ),
          const SizedBox(height: NexusSpacing.xs),
          SizedBox(
            height: _titleHeight,
            width: width,
            child: Text(
              title,
              style: NexusType.bodySm.copyWith(color: colours.headingText),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: NexusSpacing.xs),
          SizedBox(
            height: _captionHeight,
            width: width,
            child: Text(
              caption,
              style: NexusType.captionSm.copyWith(color: colours.metaText),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// The cover itself, at whatever size the caller needs it.
///
/// Shared with the library's list rows, which draw the same artwork at a different shape and
/// without the status menu — a row has room to say the same thing in words.
class PosterCover extends StatelessWidget {
  const PosterCover({
    required this.width,
    required this.height,
    this.coverUrl,
    this.showStatusMenu = true,
    super.key,
  });

  final double width;
  final double height;
  final String? coverUrl;
  final bool showStatusMenu;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final radius = BorderRadius.circular(NexusRadius.md);

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colours.cardSurface,
                borderRadius: radius,
                border: Border.all(color: colours.hairline),
              ),
              // The surface shows through until the cover arrives, and stays if it never
              // does: a source that has no art for a title is ordinary, not an error.
              child: coverUrl == null
                  ? null
                  : ClipRRect(
                      borderRadius: radius,
                      child: Image.network(
                        coverUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                      ),
                    ),
            ),
          ),
          if (showStatusMenu) const Positioned(top: 6, right: 6, child: _StatusMenu()),
        ],
      ),
    );
  }
}

/// The status affordance a card carries.
///
/// Deliberately not a Track button: that was removed on the web, and a card offers the status
/// menu instead. Drawn but not yet wired — the picker it opens is its own piece of work.
class _StatusMenu extends StatelessWidget {
  const _StatusMenu();

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colours.pageSurface, shape: BoxShape.circle),
      child: Icon(CupertinoIcons.ellipsis, size: 16, color: colours.headingText),
    );
  }
}
