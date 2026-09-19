import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/nexus_tab_bar.dart';
import '../../../core/ui/poster_card.dart';
import '../../../routing/detail_routes.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/browse_page.dart';
import '../../catalog/domain/browse_shelf.dart';
import '../../catalog/domain/discover_filters.dart';
import '../../catalog/domain/filter_field.dart';
import '../../catalog/domain/search_result.dart';
import '../../home/application/current_module.dart';
import '../../home/domain/home_shelf.dart';
import '../../home/presentation/widgets/shelf_carousel.dart';
import '../../library/application/tracked_status.dart';
import '../../library/presentation/widgets/edit_entry_sheet.dart';
import '../domain/browse_layout.dart';
import 'widgets/filter_bar.dart';
import 'widgets/media_type_switch.dart';
import 'widgets/ranked_shelf.dart';
import 'widgets/search_capsule.dart';

/// The catalog to wander through, where search is for finding something already in mind.
///
/// Two pages in one. Untouched, it is the shelves the module's adapter offers. Once a filter
/// is chosen or a word typed, the shelves give way to one grid answering that question: they
/// answer a question nobody is asking any more.
class BrowseScreen extends ConsumerStatefulWidget {
  const BrowseScreen({super.key});

  @override
  ConsumerState<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends ConsumerState<BrowseScreen> {
  /// The Library's thresholds, so the pull reads the same on both tabs.
  static const double _revealAt = 56;
  static const double _hideAt = 120;

  /// Long enough that a typed word is one request rather than one per letter. Discover is
  /// rate limited per reader, and a keystroke is not a question anybody waited to read.
  static const Duration _settle = Duration(milliseconds: 300);

  /// How close to the end of the grid the next page is asked for.
  static const double _loadMoreWithin = 600;

  final TextEditingController _query = TextEditingController();
  final FocusNode _focus = FocusNode();
  Timer? _settling;

  MediaType? _mediaType;
  DiscoverFilters _filters = DiscoverFilters();
  String _settledQuery = '';
  bool _searching = false;

  /// How many pages of the grid are on screen. Back to one whenever the question changes.
  int _pages = 1;

  /// Whether the last page on screen says there is another and is not still arriving. Held
  /// here rather than captured by the scroll callback, so a burst of notifications inside one
  /// frame asks for the next page once rather than once each.
  bool _mayLoadMore = false;

  @override
  void dispose() {
    _settling?.cancel();
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _typed(String text) {
    setState(() {});
    _settling?.cancel();
    _settling = Timer(_settle, () {
      if (!mounted) return;
      setState(() {
        _settledQuery = text.trim();
        _pages = 1;
      });
    });
  }

  void _clearSearch() {
    _settling?.cancel();
    setState(() {
      _query.clear();
      _settledQuery = '';
      _searching = false;
      _pages = 1;
    });
  }

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;

    // The physics bounce, so a pull past the top moves the page and the offset goes negative.
    if (metrics.pixels < -_revealAt && !_searching) {
      setState(() => _searching = true);
    } else if (metrics.pixels > _hideAt &&
        _searching &&
        // Left alone while it holds a query or the keyboard is up: putting away a field
        // somebody is using would be the screen overruling them.
        _query.text.isEmpty &&
        !_focus.hasFocus) {
      setState(() => _searching = false);
    }

    if (_mayLoadMore && metrics.extentAfter < _loadMoreWithin) {
      _mayLoadMore = false;
      setState(() => _pages++);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final current = ref.watch(currentModuleProvider);
    final module = current.value;

    if (module == null) {
      return Scaffold(
        backgroundColor: colours.pageSurface,
        body: CustomScrollView(
          slivers: <Widget>[
            if (current.hasError)
              _Message('${current.error}')
            else
              const _Filler(child: CircularProgressIndicator()),
          ],
        ),
      );
    }

    final mediaType = _mediaType ?? module.types.first.mediaType;
    final typeLabel = module.types.firstWhere((t) => t.mediaType == mediaType).label;
    // A bar that cannot be described is a bar the page does without, not a broken page.
    final fields = ref.watch(browseFiltersProvider(mediaType)).value ?? const <FilterField>[];
    final searchField = searchFieldOf(fields);

    final asked = searchField != null && _settledQuery.isNotEmpty
        ? _filters.withField(searchField.id, <String>[_settledQuery])
        : _filters;

    final pages = asked.isNarrowed
        ? <AsyncValue<BrowsePage>>[
            for (var page = 1; page <= _pages; page++)
              ref.watch(discoverPageProvider(mediaType, asked, page)),
          ]
        : const <AsyncValue<BrowsePage>>[];
    _mayLoadMore =
        pages.isNotEmpty && (pages.last.value?.hasMore ?? false) && !pages.last.isLoading;

    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = PosterCard.gridWidthFor(width);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      NexusSpacing.screenMargin,
                      NexusSpacing.md,
                      NexusSpacing.screenMargin,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Browse',
                          style: NexusType.displayXl.copyWith(
                            color: colours.headingText,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -3,
                            height: 1.3,
                          ),
                        ),
                        if (module.namesTypes) ...<Widget>[
                          const SizedBox(height: NexusSpacing.lg),
                          MediaTypeSwitch(
                            module: module,
                            selected: mediaType,
                            // The controls differ by type — manga has no season — so choices
                            // made for one are not carried to the other.
                            onChanged: (value) => setState(() {
                              _mediaType = value;
                              _filters = DiscoverFilters();
                              _pages = 1;
                            }),
                          ),
                        ],
                        if (filterRows(fields).isNotEmpty) ...<Widget>[
                          const SizedBox(height: NexusSpacing.lg),
                          FilterBar(
                            fields: fields,
                            filters: _filters,
                            onChanged: (fieldId, chosen) => setState(() {
                              _filters = _filters.withField(fieldId, chosen);
                              _pages = 1;
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (searchField != null)
                  SliverToBoxAdapter(
                    child: ClipRect(
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 340),
                        // Overshoots and settles, which is the bounce.
                        curve: Curves.easeOutBack,
                        alignment: Alignment.topCenter,
                        child: _searching
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  NexusSpacing.screenMargin,
                                  NexusSpacing.lg,
                                  NexusSpacing.screenMargin,
                                  0,
                                ),
                                child: SearchCapsule(
                                  controller: _query,
                                  focus: _focus,
                                  autofocus: true,
                                  hint: 'Search ${typeLabel.toLowerCase()}',
                                  onChanged: _typed,
                                  onCleared: _clearSearch,
                                ),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: NexusSpacing.lg)),
                if (asked.isNarrowed)
                  ..._results(pages, cardWidth)
                else
                  _Shelves(mediaType: mediaType),
                const SliverToBoxAdapter(child: SizedBox(height: NexusTabBar.reservedHeight)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _results(List<AsyncValue<BrowsePage>> pages, double cardWidth) {
    final first = pages.first;
    if (first.hasError) return <Widget>[_Message('${first.error}')];
    if (!first.hasValue) return const <Widget>[_Filler(child: CircularProgressIndicator())];

    final items = [
      for (final page in pages)
        if (page.value case final loaded?) ...loaded.items,
    ];
    if (items.isEmpty) return const <Widget>[_Message('Nothing matches those filters.')];

    return <Widget>[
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
          itemBuilder: (context, index) => _ResultCard(result: items[index], width: cardWidth),
        ),
      ),
      if (pages.last.isLoading)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(NexusSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
    ];
  }
}

/// The shelves a media type's adapter marks for browse, in the order it gives them.
class _Shelves extends ConsumerWidget {
  const _Shelves({required this.mediaType});

  final MediaType mediaType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(browseShelvesProvider(mediaType))) {
      AsyncData(:final value) => _list(value.where((shelf) => shelf.onBrowse).toList()),
      AsyncError(:final error) => _Message('$error'),
      _ => const _Filler(child: CircularProgressIndicator()),
    };
  }

  Widget _list(List<BrowseShelf> shelves) {
    if (shelves.isEmpty) return const _Message('Nothing to browse here yet.');
    return SliverList.separated(
      itemCount: shelves.length,
      separatorBuilder: (context, index) => const SizedBox(height: NexusSpacing.lg),
      itemBuilder: (context, index) => _Shelf(mediaType: mediaType, shelf: shelves[index]),
    );
  }
}

/// One shelf, filling in on its own so a slow or failed row costs only that row.
class _Shelf extends ConsumerWidget {
  const _Shelf({required this.mediaType, required this.shelf});

  final MediaType mediaType;
  final BrowseShelf shelf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(browsePageProvider(mediaType, shelf.id, 1));
    final results = page.value?.items;

    if (page.hasError) {
      return _ShelfNote(label: shelf.label, text: 'This row could not be loaded.');
    }
    if (results == null) {
      // Held at a carousel's height so the rows below do not jump when this one arrives.
      return SizedBox(height: PosterCard.heightFor(PosterCard.defaultWidth));
    }
    if (results.isEmpty) {
      return _ShelfNote(label: shelf.label, text: 'Nothing here right now.');
    }
    if (shelf.id == rankedShelfId) {
      return RankedShelf(label: shelf.label, results: results);
    }
    return ShelfCarousel(
      onSeeAll: () => openShelf(
        context,
        mediaType: mediaType,
        shelfId: shelf.id,
        label: shelf.label,
      ),
      shelf: HomeShelf(
        key: shelf.id,
        label: shelf.label,
        posters: <HomePoster>[
          for (final item in results)
            HomePoster(
              key: '${item.source.wire}:${item.externalId}',
              source: item.source,
              externalId: item.externalId,
              title: item.title,
              caption: catalogueCaption(item),
              coverUrl: item.coverUrl,
            ),
        ],
      ),
    );
  }
}

class _ResultCard extends ConsumerWidget {
  const _ResultCard({required this.result, required this.width});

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
        status: ref.watch(trackedStatusProvider(result.source, result.externalId)),
        onStatusPressed: () => showEditSheetForTitle(
          context,
          ref,
          source: result.source,
          externalId: result.externalId,
          mediaType: result.mediaType,
        ),
        width: width,
      ),
    );
  }
}

class _ShelfNote extends StatelessWidget {
  const _ShelfNote({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: NexusType.headingMd.copyWith(color: colours.headingText)),
          const SizedBox(height: NexusSpacing.sm),
          Text(text, style: NexusType.bodySm.copyWith(color: colours.metaText)),
        ],
      ),
    );
  }
}

/// Holds a single widget in whatever room is left under the controls.
class _Filler extends StatelessWidget {
  const _Filler({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: const EdgeInsets.all(NexusSpacing.xl),
      child: Center(child: child),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => _Filler(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: NexusType.bodySm.copyWith(color: NexusColors.of(context).metaText),
    ),
  );
}
