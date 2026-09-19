import 'package:flutter/cupertino.dart'
    show CupertinoIcons, CupertinoSlidingSegmentedControl;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/domain/tracking_status.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_palette.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/nexus_tab_bar.dart';
import '../../../core/ui/poster_card.dart';
import '../../../routing/detail_routes.dart';
import '../../home/application/current_module.dart';
import '../../home/domain/nexus_module.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../application/library_controller.dart';
import '../application/library_view_mode.dart';
import '../domain/library_filter.dart';
import '../domain/library_view.dart';
import 'widgets/edit_entry_sheet.dart';
import 'widgets/library_row.dart';

/// Everything the reader is tracking in the module they are in.
///
/// A grid rather than the carousels home uses: this is their own shelf, so the question is
/// what is on it rather than what else there might be, and covers fill the width instead of
/// running off the edge.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  /// How far the list has to be pulled past its top before the search field comes out. Far
  /// enough that a flick down the page never trips it.
  static const double _revealAt = 56;

  /// And how far back down before it puts itself away again.
  static const double _hideAt = 120;

  final TextEditingController _query = TextEditingController();
  final FocusNode _focus = FocusNode();

  MediaType? _mediaType;
  TrackingStatus? _status;
  bool _searching = false;

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Watches how far the list has been dragged past its own start.
  ///
  /// The physics here bounce, so pulling past the top *moves* the list and its offset goes
  /// negative. Nothing overscrolls in the sense of being refused, which is why there is no
  /// OverscrollNotification to listen for.
  bool _onScroll(ScrollNotification notification) {
    final pixels = notification.metrics.pixels;

    if (pixels < -_revealAt && !_searching) {
      setState(() => _searching = true);
    } else if (pixels > _hideAt &&
        _searching &&
        // Left alone while it holds a query or the keyboard is up: putting away a field
        // somebody is using would be the screen overruling them.
        _query.text.isEmpty &&
        !_focus.hasFocus) {
      setState(() => _searching = false);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final module = ref.watch(currentModuleProvider).value;
    final library = ref.watch(libraryProvider);
    final view = ref.watch(libraryViewModeProvider).value ?? LibraryView.grid;

    if (module == null) {
      return Scaffold(
        backgroundColor: colours.pageSurface,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Until the reader picks one, the module's own first medium is what the library opens on.
    final mediaType = _mediaType ?? module.types.first.mediaType;
    final entries = library.value ?? const [];
    final counts = shelfCounts(entries, mediaType);
    final held = shelfContents(entries, mediaType, _status, query: _query.text);

    final cardWidth = PosterCard.gridWidthFor(MediaQuery.sizeOf(context).width);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: GestureDetector(
          // Anywhere off a field or a control puts the keyboard away. Translucent so the
          // taps that do belong to something still reach it.
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: RefreshIndicator(
              onRefresh: () async => ref.refresh(libraryProvider.future),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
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
                          // A tab destination, so no back control: the title carries it,
                          // and the one control it needs sits opposite.
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  'Library',
                                  style: NexusType.displayXl.copyWith(
                                    color: colours.headingText,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -3,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              GlassButton(
                                // The icon is the view it switches to, not the one on screen.
                                icon: view == LibraryView.grid
                                    ? CupertinoIcons.list_bullet
                                    : CupertinoIcons.square_grid_2x2,
                                onPressed: () => ref
                                    .read(libraryViewModeProvider.notifier)
                                    .choose(view.other),
                              ),
                            ],
                          ),
                          // Only a module holding more than one medium has a switch.
                          if (module.namesTypes) ...<Widget>[
                            const SizedBox(height: NexusSpacing.lg),
                            _MediaTypeSwitch(
                              module: module,
                              selected: mediaType,
                              onChanged: (value) =>
                                  setState(() => _mediaType = value),
                            ),
                          ],
                          const SizedBox(height: NexusSpacing.lg),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _StatusChips(
                      mediaType: mediaType,
                      counts: counts,
                      selected: _status,
                      onChanged: (value) => setState(() => _status = value),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: ClipRect(
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 340),
                        // Overshoots and settles, which is the bounce.
                        curve: Curves.easeOutBack,
                        alignment: Alignment.topCenter,
                        child: _searching
                            ? _SearchField(
                                controller: _query,
                                focus: _focus,
                                onChanged: (_) => setState(() {}),
                                onCleared: () => setState(() {
                                  _query.clear();
                                  _searching = false;
                                }),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: NexusSpacing.lg),
                  ),
                  if (library.hasError)
                    _Message('${library.error}')
                  else if (library.isLoading && entries.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (held.isEmpty)
                    _Message(
                      _query.text.isEmpty
                          ? 'Nothing on this shelf yet.'
                          : 'Nothing here matches that.',
                    )
                  else if (view == LibraryView.list)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NexusSpacing.screenMargin,
                      ),
                      sliver: SliverList.separated(
                        itemCount: held.length,
                        separatorBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.only(
                            left: LibraryRow.separatorInset,
                          ),
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: colours.hairline,
                          ),
                        ),
                        itemBuilder: (context, index) {
                          final entry = held[index];
                          return LibraryRow(
                            title: entry.title,
                            caption: progressLine(entry),
                            coverUrl: entry.coverUrl,
                            progress: progressRatio(entry),
                            rating: entry.rating,
                            onPressed: () => openMedia(
                              context,
                              source: entry.source,
                              externalId: entry.externalId,
                            ),
                          );
                        },
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NexusSpacing.screenMargin,
                      ),
                      sliver: SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: PosterCard.gridColumns,
                          crossAxisSpacing: PosterCard.gridColumnGap,
                          mainAxisSpacing: PosterCard.gridRowGap,
                          mainAxisExtent: PosterCard.heightFor(cardWidth),
                        ),
                        itemCount: held.length,
                        itemBuilder: (context, index) {
                          final entry = held[index];
                          return GestureDetector(
                            onTap: () => openMedia(
                              context,
                              source: entry.source,
                              externalId: entry.externalId,
                            ),
                            behavior: HitTestBehavior.opaque,
                            child: PosterCard(
                              title: entry.title,
                              caption: progressLine(entry),
                              coverUrl: entry.coverUrl,
                              rating: entry.rating,
                              width: cardWidth,
                              onStatusPressed: () => showEditEntrySheet(context, entry: entry),
                            ),
                          );
                        },
                      ),
                    ),
                  // Room for the bar that floats over the foot of the screen.
                  const SliverToBoxAdapter(
                    child: SizedBox(height: NexusTabBar.reservedHeight),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The field the pull reveals. A capsule, like the chips it sits under.
class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focus,
    required this.onChanged,
    required this.onCleared,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NexusSpacing.screenMargin,
        NexusSpacing.lg,
        NexusSpacing.screenMargin,
        0,
      ),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.sm),
        decoration: BoxDecoration(
          color: colours.cardSurface,
          borderRadius: BorderRadius.circular(NexusRadius.full),
          border: Border.all(color: colours.hairline),
        ),
        child: Row(
          children: <Widget>[
            Icon(CupertinoIcons.search, size: 16, color: colours.metaText),
            const SizedBox(width: NexusSpacing.xs),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focus,
                autofocus: true,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                style: NexusType.bodyMd.copyWith(color: colours.headingText),
                cursorColor: colours.link,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search your library',
                  hintStyle: NexusType.bodyMd.copyWith(color: colours.metaText),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            GestureDetector(
              onTap: onCleared,
              behavior: HitTestBehavior.opaque,
              child: Icon(
                CupertinoIcons.xmark_circle_fill,
                size: 16,
                color: colours.metaText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaTypeSwitch extends StatelessWidget {
  const _MediaTypeSwitch({
    required this.module,
    required this.selected,
    required this.onChanged,
  });

  final NexusModule module;
  final MediaType selected;
  final ValueChanged<MediaType> onChanged;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SizedBox(
      width: double.infinity,
      child: CupertinoSlidingSegmentedControl<MediaType>(
        groupValue: selected,
        backgroundColor: colours.elevatedSurface,
        thumbColor: colours.cardSurface,
        onValueChanged: (value) {
          if (value != null) onChanged(value);
        },
        children: <MediaType, Widget>{
          for (final type in module.types)
            type.mediaType: Padding(
              padding: const EdgeInsets.symmetric(vertical: NexusSpacing.xs),
              child: Text(
                type.label,
                style: NexusType.captionMd.copyWith(
                  color: type.mediaType == selected
                      ? colours.headingText
                      : colours.metaText,
                  fontWeight: type.mediaType == selected
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
        },
      ),
    );
  }
}

class _StatusChips extends StatelessWidget {
  const _StatusChips({
    required this.mediaType,
    required this.counts,
    required this.selected,
    required this.onChanged,
  });

  /// The chips are worded for the medium on screen: the same shelf is Watching for anime and
  /// Reading for manga.
  final MediaType mediaType;

  final Map<TrackingStatus?, int> counts;
  final TrackingStatus? selected;
  final ValueChanged<TrackingStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: NexusSpacing.screenMargin,
      ),
      child: Row(
        children: <Widget>[
          for (final status in libraryShelves) ...<Widget>[
            if (status != libraryShelves.first)
              const SizedBox(width: NexusSpacing.xs),
            _Chip(
              label: shelfLabel(mediaType, status),
              count: counts[status] ?? 0,
              on: status == selected,
              onPressed: () => onChanged(status),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.count,
    required this.on,
    required this.onPressed,
  });

  final String label;
  final int count;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final ink = on ? NexusPalette.onPrimary : colours.headingText;

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: NexusSpacing.sm,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: on ? NexusPalette.primary : colours.cardSurface,
          borderRadius: BorderRadius.circular(NexusRadius.full),
          border: on ? null : Border.all(color: colours.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(label, style: NexusType.buttonMd.copyWith(color: ink)),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: NexusType.captionMd.copyWith(
                color: on ? NexusPalette.onPrimary : colours.metaText,
              ),
            ),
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
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: const EdgeInsets.all(NexusSpacing.xl),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: NexusType.bodySm.copyWith(
            color: NexusColors.of(context).metaText,
          ),
        ),
      ),
    ),
  );
}
