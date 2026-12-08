import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/tracking_status.dart';
import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/poster_card.dart';
import '../../../../routing/detail_routes.dart';
import '../../../library/application/library_controller.dart';
import '../../../library/application/tracked_status.dart';
import '../../../library/domain/entry_update.dart';
import '../../../library/presentation/widgets/edit_entry_sheet.dart';
import '../../domain/home_shelf.dart';

/// One shelf: its heading, and the covers under it.
///
/// A catalogue shelf scrolls sideways and is allowed to run off the right edge. A row that
/// stopped short of the edge would look finished when it is not — the bleed is what says there
/// is more. A [HomeShelf.twoRows] shelf runs two rows deep instead of one.
class ShelfCarousel extends StatelessWidget {
  const ShelfCarousel({required this.shelf, this.onSeeAll, super.key});

  final HomeShelf shelf;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
          child: _SectionHead(label: shelf.label, onSeeAll: onSeeAll),
        ),
        const SizedBox(height: NexusSpacing.sm),
        if (shelf.twoRows) _ShelfTwoRows(shelf: shelf) else _ShelfRow(shelf: shelf),
      ],
    );
  }
}

class _ShelfRow extends StatelessWidget {
  const _ShelfRow({required this.shelf});

  final HomeShelf shelf;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: PosterCard.heightFor(PosterCard.defaultWidth, withFooter: shelf.hasFooters),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        // No right inset: the last card is meant to be cut by the edge.
        padding: const EdgeInsets.only(left: NexusSpacing.screenMargin),
        itemCount: shelf.posters.length,
        separatorBuilder: (context, index) => const SizedBox(width: NexusSpacing.sm),
        itemBuilder: (context, index) {
          final poster = shelf.posters[index];
          return _ShelfCard(key: ValueKey<String>(poster.key), poster: poster);
        },
      ),
    );
  }
}

/// The page's lead shelf: two rows that scroll sideways together, filled a column at a time.
///
/// Two rather than all of them so a long list cannot push the rest of the page down. Same
/// cards and same bleed as any other row — only the depth differs.
class _ShelfTwoRows extends StatelessWidget {
  const _ShelfTwoRows({required this.shelf});

  final HomeShelf shelf;

  static const int _rows = 2;

  @override
  Widget build(BuildContext context) {
    final posters = shelf.posters;
    final rows = posters.length < _rows ? posters.length : _rows;
    final cardHeight = PosterCard.heightFor(PosterCard.defaultWidth, withFooter: shelf.hasFooters);

    return SizedBox(
      height: rows * cardHeight + (rows - 1) * PosterCard.gridRowGap,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: NexusSpacing.screenMargin),
        itemCount: (posters.length + _rows - 1) ~/ _rows,
        separatorBuilder: (context, index) => const SizedBox(width: NexusSpacing.sm),
        itemBuilder: (context, column) {
          final first = column * _rows;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (var i = first; i < first + _rows && i < posters.length; i++) ...<Widget>[
                if (i > first) const SizedBox(height: PosterCard.gridRowGap),
                _ShelfCard(key: ValueKey<String>(posters[i].key), poster: posters[i]),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ShelfCard extends ConsumerWidget {
  const _ShelfCard({required this.poster, super.key});

  final HomePoster poster;

  /// What sits under the caption. A title with something to count gets its step and its
  /// figure; a film counts nothing, so the one thing left to say about it is that it has been
  /// watched. Anything else — a catalogue cover, a game with no playtime — gets no footer.
  Widget? _footer() {
    final progress = poster.progress;
    if (progress != null) return _ProgressFooter(progress: progress);

    final entryId = poster.entryId;
    return entryId == null || !poster.marksWatched ? null : _WatchedMark(entryId: entryId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => openMedia(context, source: poster.source, externalId: poster.externalId),
      behavior: HitTestBehavior.opaque,
      child: PosterCard(
        title: poster.title,
        caption: poster.caption,
        coverUrl: poster.coverUrl,
        width: PosterCard.defaultWidth,
        status: poster.showsStatus
            ? ref.watch(trackedStatusProvider(poster.source, poster.externalId))
            : null,
        onStatusPressed: () => showEditSheetForTitle(
          context,
          ref,
          source: poster.source,
          externalId: poster.externalId,
        ),
        rating: poster.rating,
        footer: _footer(),
      ),
    );
  }
}

/// The one thing there is to say about a film on a shelf: that it has been watched.
///
/// A film has no unit and so no progress to step. Completing it is the only move the card can
/// offer, and it is the move a reader on a "Watching" shelf actually wants.
class _WatchedMark extends ConsumerStatefulWidget {
  const _WatchedMark({required this.entryId});

  final int entryId;

  @override
  ConsumerState<_WatchedMark> createState() => _WatchedMarkState();
}

class _WatchedMarkState extends ConsumerState<_WatchedMark> {
  bool _saving = false;

  Future<void> _complete() async {
    if (_saving) return;
    _saving = true;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await ref
          .read(libraryProvider.notifier)
          .edit(widget.entryId, const EntryUpdate(status: TrackingStatus.completed));
    } on Object {
      messenger?.showSnackBar(const SnackBar(content: Text('Could not save that. Try again.')));
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: _complete,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: PosterCard.footerHeight,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: NexusPalette.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(NexusRadius.full),
          ),
          child: Text(
            'Watched',
            style: NexusType.captionMd.copyWith(
              color: NexusPalette.primary,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

/// The step button and the count it moves.
///
/// Stateful only to drop a second tap while the first is still saving. The write sends the new
/// count rather than "one more", so two quick taps would both send the same number and the
/// reader would see one step for two.
class _ProgressFooter extends ConsumerStatefulWidget {
  const _ProgressFooter({required this.progress});

  final PosterProgress progress;

  @override
  ConsumerState<_ProgressFooter> createState() => _ProgressFooterState();
}

class _ProgressFooterState extends ConsumerState<_ProgressFooter> {
  bool _saving = false;

  Future<void> _step() async {
    if (_saving) return;
    _saving = true;
    final progress = widget.progress;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await ref
          .read(libraryProvider.notifier)
          .edit(progress.entryId, EntryUpdate(progressCurrent: progress.current + 1));
    } on Object {
      messenger?.showSnackBar(const SnackBar(content: Text('Could not save that. Try again.')));
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final step = widget.progress.stepLabel;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        if (step == null)
          const SizedBox.shrink()
        else
          GestureDetector(
            onTap: _step,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: PosterCard.footerHeight,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: NexusPalette.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(NexusRadius.full),
              ),
              child: Text(
                '+ $step',
                style: NexusType.captionMd.copyWith(
                  color: NexusPalette.primary,
                  fontWeight: FontWeight.w600,
                  height: 1,
                ),
              ),
            ),
          ),
        // Gives way before the button does: a long-running series can carry a four-figure
        // count, and the card's width is fixed.
        Flexible(
          child: Text(
            widget.progress.figure,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: NexusType.captionMd.copyWith(
              color: colours.headingText,
              fontWeight: FontWeight.w500,
              height: 1,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.label, this.onSeeAll});

  final String label;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Flexible(
          child: Text(
            label,
            style: NexusType.headingMd.copyWith(color: colours.headingText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('See all', style: NexusType.buttonMd.copyWith(color: colours.link)),
                const SizedBox(width: 2),
                Icon(CupertinoIcons.chevron_forward, size: 14, color: colours.link),
              ],
            ),
          ),
      ],
    );
  }
}
