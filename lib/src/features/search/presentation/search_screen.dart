import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_palette.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/poster_card.dart';
import '../../../routing/detail_routes.dart';
import '../../browse/domain/browse_layout.dart';
import '../../browse/presentation/widgets/option_sheet.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/browse_page.dart';
import '../../catalog/domain/discover_filters.dart';
import '../../catalog/domain/filter_field.dart';
import '../../catalog/domain/search_result.dart';
import '../../home/application/current_module.dart';
import '../../home/domain/home_shelf.dart';
import '../../home/domain/nexus_module.dart';
import '../../library/application/tracked_status.dart';
import '../../library/presentation/widgets/edit_entry_sheet.dart';
import 'widgets/search_options.dart';

/// Searching the catalogue: the controls above, the results between, and the field at the foot
/// where a thumb is.
///
/// The question it asks is the browse page's — `/catalog/discover`, narrowed by the adapter's
/// own fields, with the typed words travelling as the text field the adapter publishes. What
/// separates the two screens is where a reader starts: browse opens on shelves to wander,
/// this opens on an empty field waiting for a word.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  /// Long enough that a typed word is one request rather than one per letter, as browse waits.
  static const Duration _settle = Duration(milliseconds: 300);

  /// How close to the end of the grid the next page is asked for.
  static const double _loadMoreWithin = 600;

  final TextEditingController _query = TextEditingController();
  final FocusNode _focus = FocusNode();
  Timer? _settling;

  MediaType? _mediaType;
  DiscoverFilters _filters = DiscoverFilters();
  String _settledQuery = '';
  bool _filtersOpen = false;

  int _pages = 1;
  bool _mayLoadMore = false;

  @override
  void initState() {
    super.initState();
    // The screen exists to be typed into, so it opens with the keyboard already up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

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

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (_mayLoadMore && notification.metrics.extentAfter < _loadMoreWithin) {
      _mayLoadMore = false;
      setState(() => _pages++);
    }
    return false;
  }

  Future<void> _pickType(NexusModule module) async {
    final chosen = await showModalBottomSheet<MediaType>(
      context: context,
      backgroundColor: NexusColors.of(context).pageSurface,
      builder: (context) => _TypeSheet(module: module, current: _mediaType ?? module.types.first.mediaType),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _mediaType = chosen;
      // The fields belong to the media type, so choices made under the last one mean nothing.
      _filters = DiscoverFilters();
      _pages = 1;
    });
  }

  Future<void> _pickField(FilterField field) async {
    final chosen = await showOptionSheet(
      context,
      field: field,
      chosen: _filters.chosen(field.id),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _filters = _filters.withField(field.id, chosen);
      _pages = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final module = ref.watch(currentModuleProvider).value;

    if (module == null) {
      return Scaffold(
        backgroundColor: colours.pageSurface,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final mediaType = _mediaType ?? module.types.first.mediaType;
    final typeLabel = module.types.firstWhere((type) => type.mediaType == mediaType).label;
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
    _mayLoadMore = pages.isNotEmpty && (pages.last.value?.hasMore ?? false) && !pages.last.isLoading;

    final results = <SearchResult>[
      for (final page in pages) ...page.value?.items ?? const <SearchResult>[],
    ];
    final waiting = pages.isNotEmpty && pages.last.isLoading;
    final failure = pages.isEmpty ? null : pages.last.error;

    return Scaffold(
      backgroundColor: colours.pageSurface,
      // The field carries the keyboard inset itself. Letting the scaffold shrink the body as
      // well would count it twice and leave the field a keyboard's height off the floor.
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: CustomScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          NexusSpacing.screenMargin,
                          NexusSpacing.md,
                          NexusSpacing.screenMargin,
                          NexusSpacing.md,
                        ),
                        child: SearchOptions(
                          typeLabel: typeLabel,
                          onTypePressed: () => _pickType(module),
                          fields: fields,
                          filters: _filters,
                          onFieldPressed: _pickField,
                          open: _filtersOpen,
                          onOpenChanged: (open) => setState(() => _filtersOpen = open),
                          onReset: () => setState(() {
                            _filters = DiscoverFilters();
                            _pages = 1;
                          }),
                        ),
                      ),
                    ),
                    if (failure != null)
                      _Note('$failure')
                    else if (results.isNotEmpty)
                      _Results(results: results)
                    else if (waiting)
                      const _Note.spinner()
                    else if (asked.isNarrowed)
                      const _Note('Nothing matched that.'),
                    const SliverToBoxAdapter(child: SizedBox(height: NexusSpacing.lg)),
                  ],
                ),
              ),
            ),
            _Field(
              controller: _query,
              focus: _focus,
              onChanged: _typed,
              onClose: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The grid of hits, drawn as covers the way every other grid in the app is.
class _Results extends ConsumerWidget {
  const _Results({required this.results});

  final List<SearchResult> results;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = PosterCard.gridWidthFor(width);

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: PosterCard.gridColumns,
          crossAxisSpacing: PosterCard.gridColumnGap,
          mainAxisSpacing: PosterCard.gridRowGap,
          mainAxisExtent: PosterCard.heightFor(cardWidth),
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final result = results[index];
          return GestureDetector(
            onTap: () => openMedia(context, source: result.source, externalId: result.externalId),
            behavior: HitTestBehavior.opaque,
            child: PosterCard(
              title: result.title,
              caption: catalogueCaption(result),
              coverUrl: result.coverUrl,
              width: cardWidth,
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
        }, childCount: results.length),
      ),
    );
  }
}

/// The field, kept at the foot of the screen where the keyboard leaves it.
class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.focus,
    required this.onChanged,
    required this.onClose,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    // The field rests on the bottom of the screen and rides up on the keyboard: clear of the
    // home indicator while the keyboard is down, and sitting on the keyboard while it is up.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final floor = keyboard > 0 ? keyboard : MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        NexusSpacing.screenMargin,
        NexusSpacing.xs,
        NexusSpacing.screenMargin,
        floor + NexusSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
              decoration: BoxDecoration(
                color: colours.cardSurface,
                borderRadius: BorderRadius.circular(NexusRadius.full),
              ),
              child: Row(
                children: <Widget>[
                  Icon(CupertinoIcons.search, size: 18, color: colours.metaText),
                  const SizedBox(width: NexusSpacing.xs),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focus,
                      onChanged: onChanged,
                      textInputAction: TextInputAction.search,
                      style: NexusType.bodyMd.copyWith(color: colours.headingText),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Anime, manga and more',
                        hintStyle: NexusType.bodyMd.copyWith(color: colours.metaText),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: NexusSpacing.sm),
          GestureDetector(
            onTap: onClose,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: colours.cardSurface, shape: BoxShape.circle),
              child: Icon(CupertinoIcons.xmark, size: 17, color: colours.headingText),
            ),
          ),
        ],
      ),
    );
  }
}

/// Where the media type is chosen, in the module's own words.
class _TypeSheet extends StatelessWidget {
  const _TypeSheet({required this.module, required this.current});

  final NexusModule module;
  final MediaType current;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final type in module.types)
            ListTile(
              title: Text(
                type.label,
                style: NexusType.bodyMd.copyWith(color: colours.headingText),
              ),
              trailing: type.mediaType == current
                  ? const Icon(CupertinoIcons.checkmark, size: 17, color: NexusPalette.primary)
                  : null,
              onTap: () => Navigator.of(context).pop(type.mediaType),
            ),
        ],
      ),
    );
  }
}

/// A line where the grid would be: what went wrong, that nothing matched, or that it is coming.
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
