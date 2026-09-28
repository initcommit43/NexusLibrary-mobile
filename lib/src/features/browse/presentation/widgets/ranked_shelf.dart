import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/inset_card.dart';
import '../../../../core/ui/poster_card.dart';
import '../../../../routing/detail_routes.dart';
import '../../../catalog/domain/search_result.dart';
import '../../domain/browse_layout.dart';

/// A top-100 shelf: a rank, a small cover, and the facts a reader ranks by.
///
/// A different shape to a carousel on purpose. A ranked list is read down rather than across,
/// and the score and format that justify the order are the point of it — as a row of covers
/// it would say nothing about why anything is where it is.
class RankedShelf extends StatelessWidget {
  const RankedShelf({required this.label, required this.results, super.key});

  final String label;
  final List<SearchResult> results;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final shown = results.take(rankedPlaces).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: NexusType.headingMd.copyWith(color: colours.headingText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: NexusSpacing.sm),
          InsetCard(
            children: <Widget>[
              for (var i = 0; i < shown.length; i++) RankedRow(rank: i + 1, result: shown[i]),
            ],
          ),
        ],
      ),
    );
  }
}

class RankedRow extends StatelessWidget {
  const RankedRow({required this.rank, required this.result, super.key});

  final int rank;
  final SearchResult result;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final genres = rankedGenres(result);
    final facts = rankedFacts(result);

    return GestureDetector(
      onTap: () => openMedia(context, source: result.source, externalId: result.externalId),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md, vertical: NexusSpacing.sm),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 28,
              child: Text(
                '#$rank',
                style: NexusType.bodySm.copyWith(
                  color: colours.metaText,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(width: NexusSpacing.sm),
            // No status menu: this is a chart, read to see what is on it.
            PosterCover(coverUrl: result.coverUrl, width: 48, height: 64, showStatusMenu: false),
            const SizedBox(width: NexusSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    result.title,
                    style: NexusType.bodySm.copyWith(color: colours.headingText, height: 1.25),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (genres.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    // Clipped rather than wrapped: one line of genres, and a fourth that does
                    // not fit is simply not shown.
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const NeverScrollableScrollPhysics(),
                      child: Row(
                        children: <Widget>[
                          for (final genre in genres) ...<Widget>[
                            if (genre != genres.first) const SizedBox(width: NexusSpacing.xxs),
                            _GenreChip(genre),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (facts.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      facts,
                      style: NexusType.captionSm.copyWith(color: colours.metaText, height: 1.25),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  const _GenreChip(this.genre);

  final String genre;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.xs, vertical: 2),
      decoration: BoxDecoration(
        // A hairline, not a surface: the pill sits on a card, and no dark surface reads on one.
        color: colours.hairline,
        borderRadius: BorderRadius.circular(NexusRadius.full),
      ),
      child: Text(
        genre,
        style: NexusType.captionSm.copyWith(color: colours.metaText, height: 1.25),
      ),
    );
  }
}
