import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/source.dart';
import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/poster_card.dart';
import '../../../../routing/detail_routes.dart';
import '../../../catalog/domain/detail_view.dart';
import '../../../catalog/domain/media_facts.dart';
import '../../../library/application/tracked_status.dart';
import 'detail_section.dart';

/// The Related tab: the rest of the work, and titles merely like it. Each cover opens its own
/// page, from the same source this one came from.
class RelatedTab extends StatelessWidget {
  const RelatedTab({
    required this.source,
    required this.relations,
    required this.recommendations,
    super.key,
  });

  final Source source;
  final List<RelatedTitle> relations;
  final List<RelatedTitle> recommendations;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (relations.isNotEmpty)
          DetailSection(
            title: 'Related',
            gap: NexusSpacing.md,
            inset: false,
            child: SizedBox(
              height: RelatedCard.coverHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: NexusSpacing.screenMargin),
                itemCount: relations.length,
                separatorBuilder: (context, index) => const SizedBox(width: NexusSpacing.lg),
                itemBuilder: (context, index) =>
                    RelatedCard(source: source, related: relations[index]),
              ),
            ),
          ),
        if (recommendations.isNotEmpty)
          DetailSection(
            title: 'Recommendations',
            gap: NexusSpacing.md,
            inset: false,
            child: SizedBox(
              height: RecommendationCard.height,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: NexusSpacing.screenMargin),
                itemCount: recommendations.length,
                separatorBuilder: (context, index) => const SizedBox(width: NexusSpacing.sm),
                itemBuilder: (context, index) =>
                    RecommendationCard(source: source, related: recommendations[index]),
              ),
            ),
          ),
      ],
    );
  }
}

/// A related title: its cover, and beside it what it is to this one.
class RelatedCard extends ConsumerWidget {
  const RelatedCard({required this.source, required this.related, super.key});

  static const double coverWidth = 100;
  static const double coverHeight = 140;
  static const double _textWidth = 190;

  final Source source;
  final RelatedTitle related;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colours = NexusColors.of(context);

    return GestureDetector(
      onTap: () => openMedia(context, source: source, externalId: related.id),
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: <Widget>[
          PosterCover(
            coverUrl: related.cover,
            status: ref.watch(trackedStatusProvider(source, related.id)),
            width: coverWidth,
            height: coverHeight,
            showStatusMenu: false,
          ),
          const SizedBox(width: NexusSpacing.md),
          SizedBox(
            width: _textWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  related.title,
                  style: NexusType.bodyMd.copyWith(color: colours.headingText, height: 1.3),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  relationCaption(related),
                  style: NexusType.bodySm.copyWith(color: colours.metaText, height: 1.2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A recommended title: a cover and its name, the shape a shelf card has without a caption.
class RecommendationCard extends ConsumerWidget {
  const RecommendationCard({required this.source, required this.related, super.key});

  static const double width = 112;
  static const double coverHeight = 160;

  /// Cover, gap, and two lines of 15pt at 1.5.
  static const double height = coverHeight + NexusSpacing.xs + 45;

  final Source source;
  final RelatedTitle related;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => openMedia(context, source: source, externalId: related.id),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PosterCover(
              coverUrl: related.cover,
              status: ref.watch(trackedStatusProvider(source, related.id)),
              width: width,
              height: coverHeight,
              showStatusMenu: false,
            ),
            const SizedBox(height: NexusSpacing.xs),
            Text(
              related.title,
              style: NexusType.bodySm.copyWith(color: NexusColors.of(context).headingText),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
