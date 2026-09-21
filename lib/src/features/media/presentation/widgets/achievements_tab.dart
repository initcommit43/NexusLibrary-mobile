import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/inset_card.dart';
import '../../../catalog/domain/achievement.dart';
import '../../../catalog/domain/detail_json.dart';
import 'detail_section.dart';

/// What the reader has unlocked, and — only if they ask — what they have not.
///
/// Locked achievements are hidden by default because their names give the game away: a list of
/// everything still to do is a list of what happens later. How much of the list is shown and
/// whether it includes locked ones are separate choices, since wanting to see more of your own
/// progress is not the same as wanting to be told the rest.
class AchievementsTab extends StatefulWidget {
  const AchievementsTab({required this.catalogue, required this.progress, super.key});

  /// How many rows are shown before "show all" is needed.
  static const int preview = 6;

  final List<Achievement> catalogue;

  /// Null on a game the reader does not track, where nothing is unlocked and the panel is a
  /// count and a way to ask for the rest.
  final AchievementProgress? progress;

  @override
  State<AchievementsTab> createState() => _AchievementsTabState();
}

class _AchievementsTabState extends State<AchievementsTab> {
  bool _all = false;
  bool _locked = false;

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress;
    final unlocked = progress?.unlocked ?? const <String>{};

    final visible = _locked
        ? widget.catalogue
        : widget.catalogue.where((one) => unlocked.contains(one.id)).toList();
    final shown = _all ? visible : visible.take(AchievementsTab.preview).toList();
    final lockedCount = widget.catalogue.length - unlocked.length;
    final expandable = visible.length > AchievementsTab.preview;

    return DetailSection(
      title: 'Achievements',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Summary(catalogue: widget.catalogue.length, progress: progress),
          if (shown.isNotEmpty) ...<Widget>[
            const SizedBox(height: NexusSpacing.sm),
            InsetCard(
              separatorInset: _AchievementRow.iconSize + NexusSpacing.md * 2,
              children: <Widget>[
                for (final achievement in shown)
                  _AchievementRow(
                    key: ValueKey<String>(achievement.id),
                    achievement: achievement,
                    unlocked: unlocked.contains(achievement.id),
                    at: progress?.unlockedAt[achievement.id],
                  ),
              ],
            ),
          ],
          if (expandable || lockedCount > 0) ...<Widget>[
            const SizedBox(height: NexusSpacing.sm),
            Row(
              children: <Widget>[
                if (expandable)
                  DetailLink(
                    label: _all ? 'Show ${AchievementsTab.preview}' : 'Show all ${visible.length}',
                    onTap: () => setState(() => _all = !_all),
                  ),
                if (expandable && lockedCount > 0) const SizedBox(width: NexusSpacing.md),
                if (lockedCount > 0)
                  DetailLink(
                    label: _locked ? 'Hide locked' : 'Show $lockedCount locked',
                    onTap: () => setState(() => _locked = !_locked),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// How much of the list is theirs, and how far along that is.
class _Summary extends StatelessWidget {
  const _Summary({required this.catalogue, required this.progress});

  final int catalogue;
  final AchievementProgress? progress;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final progress = this.progress;

    return InsetCard(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(NexusSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    progress == null
                        ? '$catalogue achievements'
                        : '${progress.unlocked.length} of ${progress.total}',
                    style: NexusType.headingMd.copyWith(color: colours.headingText),
                  ),
                  const SizedBox(width: NexusSpacing.sm),
                  // Gives way first: the count is the figure, and the line beside it is a
                  // remark that can afford to be cut.
                  Flexible(
                    child: Text(
                      progress == null
                          ? 'Add this to your list to track them'
                          : '${progress.percent}% complete',
                      style: NexusType.bodySm.copyWith(color: colours.metaText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              if (progress != null) ...<Widget>[
                const SizedBox(height: NexusSpacing.sm),
                _CompletionBar(percent: progress.percent),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CompletionBar extends StatelessWidget {
  const _CompletionBar({required this.percent});

  static const double _height = 8;

  final int percent;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(NexusRadius.full),
      child: SizedBox(
        height: _height,
        child: Stack(
          children: <Widget>[
            ColoredBox(color: colours.hairline, child: const SizedBox.expand()),
            FractionallySizedBox(
              widthFactor: percent / 100,
              child: const ColoredBox(color: NexusPalette.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({
    required this.achievement,
    required this.unlocked,
    required this.at,
    super.key,
  });

  /// Steam's icons are square, and the design draws them at a small thumbnail's size.
  static const double iconSize = 40;

  final Achievement achievement;
  final bool unlocked;

  /// Seconds since the epoch, as Steam reports an unlock.
  final int? at;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final icon = achievement.iconFor(unlocked: unlocked);
    // A hidden achievement's description is a spoiler until it has been earned.
    final blurb = achievement.hidden && !unlocked ? 'Hidden achievement' : achievement.description;
    final at = this.at;

    return Padding(
      padding: const EdgeInsets.all(NexusSpacing.md),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(NexusRadius.sm),
            child: SizedBox(
              width: iconSize,
              height: iconSize,
              child: icon == null
                  ? ColoredBox(color: colours.elevatedSurface)
                  : Image.network(
                      icon,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) =>
                          ColoredBox(color: colours.elevatedSurface),
                    ),
            ),
          ),
          const SizedBox(width: NexusSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  achievement.title,
                  style: NexusType.bodyMd.copyWith(color: colours.headingText, height: 1.2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (blurb != null)
                  Text(
                    blurb,
                    style: NexusType.bodySm.copyWith(color: colours.metaText, height: 1.2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (unlocked && at != null) ...<Widget>[
            const SizedBox(width: NexusSpacing.sm),
            Text(
              shortDate(DateTime.fromMillisecondsSinceEpoch(at * 1000)),
              style: NexusType.bodySm.copyWith(color: colours.metaText),
            ),
          ],
        ],
      ),
    );
  }
}
