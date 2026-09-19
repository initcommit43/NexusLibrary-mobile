import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/source.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/detail_view.dart';
import '../../catalog/domain/media_detail.dart';
import '../../catalog/domain/media_facts.dart';
import '../../home/domain/nexus_module.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../../library/application/library_controller.dart';
import '../../library/domain/entry_update.dart';
import '../../library/domain/tracked_item.dart';
import '../../library/presentation/widgets/edit_entry_sheet.dart';
import 'widgets/detail_head.dart';
import 'widgets/info_tab.dart';
import 'widgets/people_tab.dart';
import 'widgets/related_tab.dart';
import 'widgets/stats_tab.dart';

/// One title's own page, tracked or not.
class MediaDetailScreen extends ConsumerStatefulWidget {
  const MediaDetailScreen({required this.source, required this.externalId, super.key});

  final Source source;
  final String externalId;

  @override
  ConsumerState<MediaDetailScreen> createState() => _MediaDetailScreenState();
}

class _MediaDetailScreenState extends ConsumerState<MediaDetailScreen> {
  /// Room at the foot of the page, as the design leaves it: enough to scroll the last section
  /// clear of the home indicator.
  static const double _footRoom = 120;

  DetailTab _tab = DetailTab.info;

  /// The same sheet a cover's status menu opens: on an entry where there is one, and on the
  /// bare title where there is not, since saving that is what puts it in the library.
  void _openEditSheet(MediaDetail media, TrackedItem? entry) {
    if (entry != null) {
      showEditEntrySheet(context, entry: entry);
      return;
    }
    showEditSheetForTitle(
      context,
      ref,
      source: media.source,
      externalId: media.externalId,
      mediaType: media.mediaType,
    );
  }

  /// The reader's entry for this title.
  ///
  /// Read from the library where it is loaded rather than only from the detail response: an
  /// edit made on this page lands in the library, and the status button and heart should show
  /// it without refetching the title.
  TrackedItem? _entryFor(MediaDetail media) {
    final library = ref.watch(libraryProvider).value;
    if (library == null) return media.entry;
    for (final entry in library) {
      if (entry.source == media.source && entry.externalId == media.externalId) return entry;
    }
    return null;
  }

  Future<void> _toggleFavourite(TrackedItem entry) async {
    try {
      await ref
          .read(libraryProvider.notifier)
          .edit(entry.id, EntryUpdate(isFavourite: !entry.isFavourite));
    } on ApiFailure {
      // The library only changes once the server has saved the write, so a refusal leaves the
      // heart showing what is actually stored — there is nothing further to undo.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final detail = ref.watch(mediaDetailProvider(widget.source, widget.externalId));
    final media = detail.value;
    final entry = media == null ? null : _entryFor(media);
    final top = MediaQuery.paddingOf(context).top;

    final Widget body;
    if (media != null) {
      body = _page(media, entry, top: top);
    } else if (detail.hasError) {
      body = _Message('${detail.error}');
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: Stack(
        children: <Widget>[
          Positioned.fill(child: body),
          // The controls float over the page rather than scrolling away with it, so the way
          // back is always where the thumb expects it.
          Positioned(
            top: top,
            left: NexusSpacing.screenMargin,
            right: NexusSpacing.screenMargin,
            child: Padding(
              padding: const EdgeInsets.only(top: NexusSpacing.xs),
              child: Row(
                children: <Widget>[
                  GlassButton(icon: CupertinoIcons.chevron_back, onPressed: () => context.pop()),
                  const Spacer(),
                  // Only a tracked title can be a favourite: the flag lives on the entry.
                  if (entry != null)
                    GlassButton(
                      key: const Key('favourite'),
                      icon: entry.isFavourite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                      onPressed: () => _toggleFavourite(entry),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _page(MediaDetail media, TrackedItem? entry, {required double top}) {
    final view = readDetail(media.source, detailOf(media));
    final stats = headlineStats(media, view);
    final synopsis = synopsisOf(media);

    return RefreshIndicator(
      edgeOffset: top + glassHeaderHeight,
      onRefresh: () async =>
          ref.refresh(mediaDetailProvider(widget.source, widget.externalId).future),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: top + glassHeaderHeight, bottom: _footRoom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            DetailBanner(image: view.banner),
            DetailHero(
              title: media.title,
              coverUrl: media.coverUrl,
              format: formatOf(media),
              statusLabel: entry == null ? null : statusLabel(media.mediaType, entry.status),
              onStatusPressed: () => _openEditSheet(media, entry),
            ),
            if (stats.isNotEmpty) StatsStrip(stats: stats),
            if (synopsis != null)
              DetailSynopsis(text: synopsis)
            else
              const SizedBox(height: NexusSpacing.lg),
            SectionSwitch(
              selected: _tab,
              onSelected: (tab) => setState(() => _tab = tab),
              onEdit: () => _openEditSheet(media, entry),
            ),
            switch (_tab) {
              DetailTab.info => InfoTab(source: media.source, facts: infoFacts(media), view: view),
              DetailTab.people => PeopleTab(mediaType: media.mediaType, view: view),
              DetailTab.related => RelatedTab(
                source: media.source,
                relations: relatedForPage(view.relations, media.mediaType),
                recommendations: view.recommendations,
              ),
              DetailTab.stats => StatsTab(
                rankings: rankingsOf(media),
                statuses: view.statusDistribution,
                scores: view.scoreDistribution,
              ),
            },
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(NexusSpacing.xl),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: NexusType.bodySm.copyWith(color: NexusColors.of(context).metaText),
      ),
    ),
  );
}
