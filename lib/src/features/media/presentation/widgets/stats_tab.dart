import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../catalog/domain/detail_json.dart';
import '../../../catalog/domain/detail_view.dart';
import '../../../catalog/domain/media_facts.dart';
import 'detail_section.dart';

/// The Stats tab: where the title ranks, and how the people tracking it split.
class StatsTab extends StatelessWidget {
  const StatsTab({required this.rankings, required this.statuses, required this.scores, super.key});

  final List<Ranking> rankings;
  final List<Distribution> statuses;
  final List<Distribution> scores;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (rankings.isNotEmpty)
          DetailSection(
            title: 'Rankings',
            gap: NexusSpacing.xs,
            child: Column(
              children: <Widget>[
                for (final (index, ranking) in rankings.indexed) ...<Widget>[
                  if (index > 0) const SizedBox(height: NexusSpacing.xs),
                  _RankingRow(ranking: ranking),
                ],
              ],
            ),
          ),
        if (statuses.isNotEmpty) StatusDistribution(statuses: statuses),
        if (scores.isNotEmpty) ScoreDistribution(scores: scores),
      ],
    );
  }
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({required this.ranking});

  static const double _iconBox = 24;

  final Ranking ranking;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final rated = ranking.kind == RankingKind.rated;

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
      decoration: BoxDecoration(
        color: colours.cardSurface,
        borderRadius: BorderRadius.circular(NexusSpacing.sm),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: _iconBox,
            child: Icon(
              rated ? CupertinoIcons.star : CupertinoIcons.heart,
              size: 20,
              color: rated ? NexusPalette.premiumGoldMid : NexusPalette.warning,
            ),
          ),
          Expanded(
            child: Text(
              ranking.text,
              textAlign: TextAlign.center,
              style: NexusType.bodyMd.copyWith(color: colours.headingText, height: 1.2),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Balances the icon, so the text centres on the row rather than on what is left.
          const SizedBox(width: _iconBox),
        ],
      ),
    );
  }
}

/// How the people tracking a title split across the statuses.
///
/// The legend is one row that scrolls sideways past the screen edge, the way the stats strip
/// does, rather than wrapping: five statuses do not fit a phone's width, and a legend broken over
/// two lines stops lining up with the bar it explains.
class StatusDistribution extends StatelessWidget {
  const StatusDistribution({required this.statuses, super.key});

  final List<Distribution> statuses;

  /// As drawn. The design system has no chart palette, so these are the design's own values.
  static const Color _inProgress = Color(0xFF3D8BFD);

  static const Map<String, Color> colours = <String, Color>{
    'CURRENT': _inProgress,
    // The same shelf in another source's words: AniList calls it current, Open Library calls
    // it in progress, and a reader looking at the chart is owed the same colour either way.
    'IN_PROGRESS': _inProgress,
    'PLANNING': Color(0xFF5BC65B),
    'COMPLETED': Color(0xFFB34FE6),
    'DROPPED': Color(0xFFE5534B),
    'PAUSED': Color(0xFFF2C94C),
  };

  @override
  Widget build(BuildContext context) {
    final meta = NexusColors.of(context).metaText;
    final total = statuses.fold<int>(0, (sum, status) => sum + status.amount);
    Color colourOf(Distribution status) => colours[status.key] ?? meta;

    return Padding(
      padding: const EdgeInsets.only(top: NexusSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
            child: Text(
              'Status distribution',
              style: NexusType.headingMd.copyWith(color: NexusColors.of(context).headingText),
            ),
          ),
          const SizedBox(height: NexusSpacing.sm),
          SingleChildScrollView(
            key: const Key('status-legend'),
            scrollDirection: Axis.horizontal,
            // No right inset: the last status is meant to be cut by the edge.
            padding: const EdgeInsets.only(left: NexusSpacing.screenMargin),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final (index, status) in statuses.indexed) ...<Widget>[
                  if (index > 0) const SizedBox(width: NexusSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: NexusSpacing.xs,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colourOf(status),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          status.label,
                          style: NexusType.captionMd.copyWith(
                            color: NexusPalette.onPrimary,
                            fontWeight: FontWeight.w500,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: NexusSpacing.xxs),
                      Text(
                        groupThousands(status.amount),
                        style: NexusType.headingMd.copyWith(color: colourOf(status), height: 1.2),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: NexusSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(NexusRadius.full),
              child: SizedBox(
                height: 8,
                child: Row(
                  // A bare ColoredBox takes the least height it is allowed, which is none.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final status in statuses)
                      if (status.amount > 0 && total > 0)
                        Expanded(
                          flex: status.amount,
                          child: ColoredBox(color: colourOf(status)),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// How the scores given to a title spread, a bar to each tenth.
class ScoreDistribution extends StatelessWidget {
  const ScoreDistribution({required this.scores, super.key});

  static const double tallest = 160;

  /// A score nobody gave still draws a sliver, so the scale reads as ten steps.
  static const double shortest = 4;

  /// As drawn, from the lowest score to the highest.
  static const List<Color> _colours = <Color>[
    Color(0xFFE5534B),
    Color(0xFFE0703F),
    Color(0xFFDB8B36),
    Color(0xFFE0A83A),
    Color(0xFFE8C547),
    Color(0xFF9FB6C9),
    Color(0xFF5F8FB0),
    Color(0xFF5A9A8F),
    Color(0xFF6BAF8C),
    Color(0xFF9CC27A),
  ];

  final List<Distribution> scores;

  /// How tall a bar is: in proportion to the most-given score, never under [shortest].
  static double barHeight(int amount, int most) =>
      most <= 0 ? shortest : math.max(shortest, tallest * amount / most);

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final most = scores.fold<int>(0, (top, score) => math.max(top, score.amount));

    return DetailSection(
      title: 'Score distribution',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (final (index, score) in scores.indexed) ...<Widget>[
            if (index > 0) const SizedBox(width: 6),
            Expanded(
              child: Column(
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      groupThousands(score.amount),
                      style: NexusType.captionSm.copyWith(color: colours.headingText, height: 1.2),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: barHeight(score.amount, most),
                    decoration: BoxDecoration(
                      color: _colours[math.min(index, _colours.length - 1)],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    score.label,
                    style: NexusType.captionMd.copyWith(color: colours.metaText, height: 1.2),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
