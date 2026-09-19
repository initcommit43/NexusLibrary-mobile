import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/source.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_palette.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/poster_card.dart';
import '../../../routing/detail_routes.dart';
import '../../catalog/application/studio_catalogue.dart';
import '../../catalog/domain/search_result.dart';
import '../../catalog/domain/studio_works.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../../library/application/library_controller.dart';
import '../../library/application/tracked_status.dart';
import '../../library/presentation/widgets/edit_entry_sheet.dart';

/// Everything one studio made. A port of the web's `StudioPage`.
///
/// Reached from the studios and producers on a title's page, which is where the question is
/// asked: having watched something, what else are these people behind. Grouped by year rather
/// than listed flat, because a studio's catalogue is read as a history.
class StudioScreen extends ConsumerStatefulWidget {
  const StudioScreen({required this.source, required this.studioId, super.key});

  final Source source;
  final String studioId;

  @override
  ConsumerState<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends ConsumerState<StudioScreen> {
  bool _mineOnly = false;
  bool _newestFirst = true;

  Future<void> _loadMore() async {
    try {
      await ref.read(studioCatalogueProvider(widget.source, widget.studioId).notifier).loadMore();
    } on ApiFailure {
      // What was already loaded stays on screen and Load more comes back, which is the retry.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final catalogue = ref.watch(studioCatalogueProvider(widget.source, widget.studioId));
    final library = ref.watch(libraryProvider).value ?? const [];
    final listing = catalogue.value;

    final tracked = <String>{
      for (final entry in library) '${entry.source.wire}/${entry.externalId}',
    };
    bool onList(SearchResult work) => tracked.contains('${work.source.wire}/${work.externalId}');

    final shown = (listing?.works ?? const <SearchResult>[])
        .where((work) => !_mineOnly || onList(work))
        .toList();
    final years = worksByYear(shown, newestFirst: _newestFirst);

    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = PosterCard.gridWidthFor(width);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                NexusSpacing.screenMargin,
                NexusSpacing.xs,
                NexusSpacing.screenMargin,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    GlassButton(icon: CupertinoIcons.chevron_back, onPressed: () => context.pop()),
                    const SizedBox(height: NexusSpacing.md),
                    Text(
                      // Named once the source says what it is called: the same page holds
                      // producers, so "Studio" in the meantime would be wrong half the time.
                      listing?.name ?? ' ',
                      style: NexusType.displayXl.copyWith(
                        color: colours.headingText,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -3,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: NexusSpacing.lg),
                    Row(
                      children: <Widget>[
                        _Chip(
                          label: 'On my list',
                          on: _mineOnly,
                          onPressed: () => setState(() => _mineOnly = !_mineOnly),
                        ),
                        const SizedBox(width: NexusSpacing.xs),
                        _Chip(
                          label: _newestFirst ? 'Newest first' : 'Oldest first',
                          on: false,
                          onPressed: () => setState(() => _newestFirst = !_newestFirst),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (listing == null && catalogue.hasError)
              _Message('${catalogue.error}')
            else if (listing == null)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (shown.isEmpty)
              _Message(
                _mineOnly ? 'Nothing of theirs is on your list yet.' : 'Nothing listed for them.',
              )
            else
              for (final group in years) ...<Widget>[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    NexusSpacing.screenMargin,
                    NexusSpacing.lg,
                    NexusSpacing.screenMargin,
                    NexusSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      group.year,
                      style: NexusType.headingMd.copyWith(color: colours.headingText),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: PosterCard.gridColumns,
                      crossAxisSpacing: PosterCard.gridColumnGap,
                      mainAxisSpacing: PosterCard.gridRowGap,
                      mainAxisExtent: PosterCard.heightFor(cardWidth),
                    ),
                    itemCount: group.works.length,
                    itemBuilder: (context, index) {
                      final work = group.works[index];
                      return GestureDetector(
                        onTap: () =>
                            openMedia(context, source: work.source, externalId: work.externalId),
                        behavior: HitTestBehavior.opaque,
                        child: PosterCard(
                          title: work.title,
                          caption: studioWorkCaption(work),
                          coverUrl: work.coverUrl,
                          status: ref.watch(trackedStatusProvider(work.source, work.externalId)),
                          onStatusPressed: () => showEditSheetForTitle(
                            context,
                            ref,
                            source: work.source,
                            externalId: work.externalId,
                            mediaType: work.mediaType,
                          ),
                          width: cardWidth,
                        ),
                      );
                    },
                  ),
                ),
              ],
            if (listing != null && listing.hasMore)
              SliverPadding(
                padding: const EdgeInsets.only(top: NexusSpacing.lg),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: listing.loadingMore
                        ? const CircularProgressIndicator()
                        : GestureDetector(
                            onTap: _loadMore,
                            behavior: HitTestBehavior.opaque,
                            child: Text(
                              'Load more',
                              style: NexusType.bodyMd.copyWith(color: NexusPalette.primary),
                            ),
                          ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(height: NexusSpacing.xxl + MediaQuery.paddingOf(context).bottom),
            ),
          ],
        ),
      ),
    );
  }
}

/// A capsule filter. On, it fills with the brand blue the way the library's shelf chips do.
class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.on, required this.onPressed});

  final String label;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.sm, vertical: 7),
        decoration: BoxDecoration(
          color: on ? NexusPalette.primary : colours.cardSurface,
          borderRadius: BorderRadius.circular(NexusRadius.full),
          border: on ? null : Border.all(color: colours.hairline),
        ),
        child: Text(
          label,
          style: NexusType.buttonMd.copyWith(
            color: on ? NexusPalette.onPrimary : colours.headingText,
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: const EdgeInsets.all(NexusSpacing.xl),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: NexusType.bodySm.copyWith(color: NexusColors.of(context).metaText),
        ),
      ),
    ),
  );
}
