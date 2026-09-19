import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_palette.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/poster_card.dart';
import '../../../routing/detail_routes.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/browse_page.dart';
import '../../catalog/domain/search_result.dart';
import '../../home/domain/home_shelf.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../../library/application/tracked_status.dart';
import '../../library/presentation/widgets/edit_entry_sheet.dart';

/// One shelf at its full length, reached from the "See all" beside its name.
///
/// A carousel shows the front of a shelf and a page like this shows the rest of it, so the
/// question it asks is the carousel's own — the same `/catalog/browse` row, page by page.
class ShelfScreen extends ConsumerStatefulWidget {
  const ShelfScreen({
    required this.mediaType,
    required this.shelfId,
    required this.label,
    super.key,
  });

  final MediaType mediaType;
  final String shelfId;

  /// The shelf's name, carried from the row that was tapped: the row already knows it, and
  /// asking the server for the whole list of shelves again to read one label would not.
  final String label;

  @override
  ConsumerState<ShelfScreen> createState() => _ShelfScreenState();
}

class _ShelfScreenState extends ConsumerState<ShelfScreen> {
  /// How many pages have been asked for. A button rather than the scroll position, as the
  /// studio page does it and as the design draws it: these rows cost a request to the source.
  int _pages = 1;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    final pages = <AsyncValue<BrowsePage>>[
      for (var page = 1; page <= _pages; page++)
        ref.watch(browsePageProvider(widget.mediaType, widget.shelfId, page)),
    ];
    final items = <SearchResult>[
      for (final page in pages) ...page.value?.items ?? const <SearchResult>[],
    ];

    final last = pages.last;
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = PosterCard.gridWidthFor(width);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  NexusSpacing.screenMargin,
                  NexusSpacing.xs,
                  NexusSpacing.screenMargin,
                  NexusSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    GlassButton(icon: CupertinoIcons.chevron_back, onPressed: () => context.pop()),
                    const SizedBox(height: NexusSpacing.md),
                    Text(
                      widget.label,
                      style: NexusType.displayXl.copyWith(
                        color: colours.headingText,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -3,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (items.isEmpty && last.hasError)
            const _Note('This row could not be loaded.')
          else if (items.isEmpty && last.isLoading)
            const _Note.spinner()
          else if (items.isEmpty)
            const _Note('Nothing here right now.')
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: PosterCard.gridColumns,
                  crossAxisSpacing: PosterCard.gridColumnGap,
                  mainAxisSpacing: PosterCard.gridRowGap,
                  mainAxisExtent: PosterCard.heightFor(cardWidth),
                ),
                itemCount: items.length,
                itemBuilder: (context, index) => _Cover(result: items[index], width: cardWidth),
              ),
            ),
          if (items.isNotEmpty && ((last.value?.hasMore ?? false) || last.isLoading))
            SliverPadding(
              padding: const EdgeInsets.only(top: NexusSpacing.lg),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: last.isLoading
                      ? const CircularProgressIndicator()
                      : GestureDetector(
                          onTap: () => setState(() => _pages++),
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
    );
  }
}

class _Cover extends ConsumerWidget {
  const _Cover({required this.result, required this.width});

  final SearchResult result;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => openMedia(context, source: result.source, externalId: result.externalId),
      behavior: HitTestBehavior.opaque,
      child: PosterCard(
        title: result.title,
        caption: catalogueCaption(result),
        coverUrl: result.coverUrl,
        width: width,
        status: ref.watch(trackedStatusProvider(result.source, result.externalId)),
        onStatusPressed: () => showEditSheetForTitle(
          context,
          ref,
          source: result.source,
          externalId: result.externalId,
          mediaType: result.mediaType,
        ),
      ),
    );
  }
}

/// A line where the grid would be.
class _Note extends StatelessWidget {
  const _Note(this.message) : spinner = false;
  const _Note.spinner() : message = '', spinner = true;

  final String message;
  final bool spinner;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NexusSpacing.xl),
        child: Center(
          child: spinner
              ? const CircularProgressIndicator()
              : Text(message, style: NexusType.bodySm.copyWith(color: colours.metaText)),
        ),
      ),
    );
  }
}
