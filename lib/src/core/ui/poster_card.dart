import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../domain/tracking_status.dart';
import '../theme/nexus_colors.dart';
import '../theme/nexus_spacing.dart';
import '../theme/nexus_type.dart';
import 'rating_tag.dart';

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
    this.status,
    this.rating,
    this.footer,
    this.onStatusPressed,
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

  /// The reader's own status for the title, drawn as a badge on the cover. Null where it is
  /// not in their library — and on the library itself, which is already split by status.
  final TrackingStatus? status;

  /// The reader's rating, nought to a hundred, set at the end of the caption line. Null draws
  /// nothing there.
  final int? rating;

  /// A row under the caption, [footerHeight] tall. A shelf gives it to every card or to none,
  /// so the cards in one row stay the same size.
  final Widget? footer;

  /// Passed through to the cover's status menu. See [PosterCover.onStatusPressed].
  final VoidCallback? onStatusPressed;

  final double width;

  static const double footerHeight = 28;

  /// Covers across a grid. The count is what sets the card width rather than the other way
  /// round, so every grid of covers — the library, home's own shelves — fits the screen flush.
  static const int gridColumns = 3;
  static const double gridColumnGap = NexusSpacing.sm;
  static const double gridRowGap = NexusSpacing.md;

  /// The card width that puts [gridColumns] across a screen this wide, inside its margins.
  static double gridWidthFor(double screenWidth) =>
      (screenWidth - NexusSpacing.screenMargin * 2 - gridColumnGap * (gridColumns - 1)) /
      gridColumns;

  /// How tall a card of this width comes out, for a row that has to be sized before it builds.
  static double heightFor(double width, {bool withFooter = false}) =>
      width * _coverRatio +
      NexusSpacing.xs +
      _titleHeight +
      NexusSpacing.xs +
      _captionHeight +
      (withFooter ? NexusSpacing.xs + footerHeight : 0);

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
            status: status,
            width: width,
            height: width * _coverRatio,
            onStatusPressed: onStatusPressed,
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
          // A film has nothing to say on this line — no unit, so no progress and no rating —
          // and an empty line reserved under every cover reads as a missing one.
          if (caption.isNotEmpty || rating != null) ...<Widget>[
            const SizedBox(height: NexusSpacing.xs),
            SizedBox(
              height: _captionHeight,
              width: width,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      caption,
                      style: NexusType.captionSm.copyWith(color: colours.metaText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (rating != null) RatingTag(rating: rating!),
                ],
              ),
            ),
          ],
          if (footer != null) ...<Widget>[
            const SizedBox(height: NexusSpacing.xs),
            SizedBox(height: footerHeight, width: width, child: footer),
          ],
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
    this.status,
    this.showStatusMenu = true,
    this.onStatusPressed,
    super.key,
  });

  final double width;
  final double height;
  final String? coverUrl;
  final TrackingStatus? status;
  final bool showStatusMenu;

  /// What the status menu opens. Null leaves the menu drawn but inert, which is what a cover
  /// of a title the reader does not track can offer: there is no entry to edit yet.
  final VoidCallback? onStatusPressed;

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
          if (showStatusMenu)
            Positioned(top: 2, right: 2, child: _StatusMenu(onPressed: onStatusPressed)),
          if (status != null) Positioned(bottom: 6, right: 6, child: StatusBadge(status: status!)),
        ],
      ),
    );
  }
}

/// The status affordance a card carries.
///
/// Deliberately not a Track button: that was removed on the web, and a card offers the status
/// menu instead. A cover whose caller has nothing for it to open still draws it, unchanged.
class _StatusMenu extends StatelessWidget {
  const _StatusMenu({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return GestureDetector(
      onTap: onPressed,
      // The disc is 28 across and a finger is not. Opaque so the press lands here rather than
      // on the cover behind it, which opens the title.
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(NexusSpacing.xs),
        child: Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colours.pageSurface, shape: BoxShape.circle),
          child: Icon(CupertinoIcons.ellipsis, size: 16, color: colours.headingText),
        ),
      ),
    );
  }
}

/// The reader's status for a title, as a glyph on a dark disc.
///
/// A glyph rather than a word: the cover is the only room there is, and the five shapes are
/// few enough to learn. Draws nothing for a status this build does not know.
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  static const double size = 28;

  /// Dark enough to hold a white glyph on any artwork, light or dark.
  static const Color _disc = Color.fromRGBO(0, 0, 0, 0.55);

  final TrackingStatus status;

  static IconData? iconFor(TrackingStatus status) => switch (status) {
    TrackingStatus.inProgress => CupertinoIcons.play_fill,
    TrackingStatus.planning => CupertinoIcons.clock,
    TrackingStatus.completed => CupertinoIcons.checkmark,
    TrackingStatus.paused => CupertinoIcons.pause_fill,
    TrackingStatus.dropped => CupertinoIcons.xmark,
    TrackingStatus.unknown => null,
  };

  @override
  Widget build(BuildContext context) {
    final icon = iconFor(status);
    if (icon == null) return const SizedBox.shrink();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: _disc, shape: BoxShape.circle),
      child: Icon(icon, size: 14, color: Colors.white),
    );
  }
}
