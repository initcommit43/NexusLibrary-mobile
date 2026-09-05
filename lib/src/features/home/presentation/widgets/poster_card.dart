import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../domain/home_shelf.dart';

/// One cover on a shelf.
///
/// Every card is the same size whatever its title does. A two-line box is reserved even for a
/// one-line title, because a shelf of cards that each end at a different height reads as a bug
/// rather than as a layout.
class PosterCard extends StatelessWidget {
  const PosterCard({required this.poster, super.key});

  /// The design's card geometry, in points.
  static const double width = 112;
  static const double _coverHeight = 160;

  /// Two lines of [NexusType.bodySm]: 15pt on a 1.5 ratio.
  static const double _titleHeight = 45;

  final HomePoster poster;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _Cover(coverUrl: poster.coverUrl),
          const SizedBox(height: NexusSpacing.xs),
          SizedBox(
            height: _titleHeight,
            child: Text(
              poster.title,
              style: NexusType.bodySm.copyWith(color: colours.headingText),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: NexusSpacing.xs),
          Text(
            poster.caption,
            style: NexusType.captionSm.copyWith(color: colours.metaText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({this.coverUrl});

  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final radius = BorderRadius.circular(NexusRadius.md);

    return SizedBox(
      width: PosterCard.width,
      height: PosterCard._coverHeight,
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
          const Positioned(top: 6, right: 6, child: _StatusMenu()),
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
