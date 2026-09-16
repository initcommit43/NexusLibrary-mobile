import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/poster_card.dart';
import '../../../../core/ui/rating_tag.dart';

/// One tracked title, as a row.
///
/// Every row is the same height whatever its title does, for the reason every card is the
/// same size: a list whose rows each end somewhere different reads as a bug rather than as a
/// layout. Both the two-line title box and the progress track are held even when there is
/// nothing to put in them.
class LibraryRow extends StatelessWidget {
  const LibraryRow({
    required this.title,
    required this.caption,
    this.coverUrl,
    this.progress,
    this.rating,
    this.onPressed,
    super.key,
  });

  static const double _coverWidth = 80;
  static const double _coverHeight = 120;

  /// Two lines of [NexusType.bodySm], the same box a card reserves.
  static const double _titleHeight = 45;

  static const double _barHeight = 3;

  /// How tall every row comes out.
  static const double height = _coverHeight + NexusSpacing.md * 2;

  /// Where the rule between rows starts: beside the text rather than under the cover, so it
  /// begins where the content does.
  static const double separatorInset = _coverWidth + NexusSpacing.sm;

  final String title;
  final String caption;
  final String? coverUrl;

  /// How far through, 0 to 1, or null for a title with no known length.
  final double? progress;

  /// Nought to a hundred, or null to leave the end of the progress line empty.
  final int? rating;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NexusSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              // No status menu here: the row has room to say where the reader is in words,
              // which is the whole reason for the list.
              PosterCover(
                coverUrl: coverUrl,
                width: _coverWidth,
                height: _coverHeight,
                showStatusMenu: false,
              ),
              const SizedBox(width: NexusSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      height: _titleHeight,
                      child: Text(
                        title,
                        style: NexusType.bodySm.copyWith(color: colours.headingText),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: NexusSpacing.xs),
                    Row(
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
                    const SizedBox(height: NexusSpacing.xs),
                    _ProgressBar(ratio: progress),
                  ],
                ),
              ),
              const SizedBox(width: NexusSpacing.sm),
              Icon(CupertinoIcons.chevron_forward, size: 14, color: colours.metaText),
            ],
          ),
        ),
      ),
    );
  }
}

/// The track and how much of it is behind them.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({this.ratio});

  final double? ratio;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SizedBox(
      height: LibraryRow._barHeight,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: colours.hairline,
                borderRadius: BorderRadius.circular(NexusRadius.full),
              ),
              child: const SizedBox(width: double.infinity, height: double.infinity),
            ),
            if (ratio != null && ratio! > 0)
              SizedBox(
                width: constraints.maxWidth * ratio!,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: NexusPalette.primary,
                    borderRadius: BorderRadius.circular(NexusRadius.full),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
