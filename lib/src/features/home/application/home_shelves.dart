import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/domain/tracking_status.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../library/application/library_controller.dart';
import '../../library/domain/tracked_item.dart';
import '../domain/home_shelf.dart';
import '../domain/nexus_module.dart';
import 'current_module.dart';

part 'home_shelves.g.dart';

/// Every row on the home page, for the module the reader is in.
///
/// Ordered the way the web orders it: what is about to air, then what they are partway
/// through, then the catalogue rows the adapters nominate. That order is the point of the
/// page — the first screen answers "is there anything for me tonight" before it answers
/// "what else is there".
@riverpod
Future<List<HomeShelf>> homeShelves(Ref ref) async {
  final module = await ref.watch(currentModuleProvider.future);
  final library = await ref.watch(libraryProvider.future);

  final shelves = <HomeShelf>[
    ..._airing(module, library),
    ..._inProgress(module, library),
    ...await _catalogue(ref, module),
  ];
  final shown = shelves.where((shelf) => shelf.posters.isNotEmpty).toList();
  // A catalogue row never leads deep: with nothing of the reader's own to show, the page is
  // a browse page and every row is equal.
  if (shown.isNotEmpty && shown.first.mediaType == null) shown[0] = shown.first.asTwoRows();
  return shown;
}

/// What airs next, soonest first, and only from what the reader is watching.
///
/// A countdown against something they are not partway through is a fact about the schedule
/// rather than about them, and the catalogue rows already carry those.
List<HomeShelf> _airing(NexusModule module, List<TrackedItem> library) {
  final owned = _ofModule(module, library).where((e) => e.status == TrackingStatus.inProgress);

  final counting =
      <({TrackedItem entry, int? season, int episode, DateTime airingAt, bool precise})>[];
  for (final entry in owned) {
    final next = nextEpisodeOf(entry);
    if (next != null) {
      counting.add((
        entry: entry,
        season: next.season,
        episode: next.episode,
        airingAt: next.airingAt,
        precise: next.precise,
      ));
    }
  }
  counting.sort((a, b) => a.airingAt.compareTo(b.airingAt));

  return <HomeShelf>[
    HomeShelf(
      key: 'airing',
      label: 'Airing',
      posters: counting
          .map(
            (row) => HomePoster(
              key: '${row.entry.id}',
              source: row.entry.source,
              externalId: row.entry.externalId,
              title: row.entry.title,
              caption: airingCaption(
                row.episode,
                row.airingAt,
                season: row.season,
                precise: row.precise,
              ),
              coverUrl: row.entry.coverUrl,
              progress: PosterProgress.of(row.entry),
              showsStatus: false,
            ),
          )
          .toList(),
    ),
  ];
}

/// One shelf per media type the module owns, named with that medium's verb.
///
/// Anything counting down above is not repeated here: the countdown is the more useful of the
/// two things the same cover could say.
/// Watching shelves carry no badge: every title on one is in progress, so the glyph says
/// nothing. Reading and Playing keep theirs until that is decided for them too.
const Set<MediaType> _watchedTypes = <MediaType>{MediaType.anime, MediaType.movie, MediaType.show};

List<HomeShelf> _inProgress(NexusModule module, List<TrackedItem> library) {
  final counting = _ofModule(module, library)
      .where((e) => e.status == TrackingStatus.inProgress && nextEpisodeOf(e) != null)
      .map((e) => e.id)
      .toSet();

  return <HomeShelf>[
    for (final type in module.types)
      HomeShelf(
        key: 'in-progress-${type.mediaType.wire}',
        label: inProgressShelfLabel(module, type),
        posters: library
            .where(
              (entry) =>
                  entry.mediaType == type.mediaType &&
                  entry.status == TrackingStatus.inProgress &&
                  !counting.contains(entry.id),
            )
            .map(_poster)
            .toList(),
      ),
  ];
}

/// One of the reader's own titles, as its card reads.
///
/// The caption and the footer are two different things to say, and where they would say the
/// same one the caption gives way. Playtime is the case that forces it: "191 h" over "191 h"
/// is not a card, it is a stutter. A film has nothing to count at all. Both then carry the
/// reader's own score instead, which is the one thing left worth knowing about a title they
/// are already partway through.
HomePoster _poster(TrackedItem entry) {
  final progress = PosterProgress.of(entry);
  final caption = progressCaption(entry) ?? '';
  final repeats = progress != null && caption == progress.figure;

  return HomePoster(
    key: '${entry.id}',
    source: entry.source,
    externalId: entry.externalId,
    title: entry.title,
    caption: repeats ? '' : caption,
    coverUrl: entry.coverUrl,
    entryId: entry.id,
    rating: repeats || entry.progressUnit == null ? entry.rating : null,
    progress: progress,
    showsStatus: !_watchedTypes.contains(entry.mediaType),
    marksWatched: entry.mediaType == MediaType.movie,
  );
}

/// The catalogue rows the adapters mark for home, grouped by row rather than by media type.
///
/// So a module holding two types reads "Trending now Anime, Trending now Manga, Newly added
/// Anime, Newly added Manga" — the reader is comparing the same question across both, not
/// working through one medium and then the other.
///
/// Labels come from the server. A shelf is the adapter's idea, and one added there should
/// need no change here.
Future<List<HomeShelf>> _catalogue(Ref ref, NexusModule module) async {
  final perType = <String, List<({String id, String label, String typeLabel})>>{};
  final order = <String>[];

  for (final type in module.types) {
    final available = await ref.watch(browseShelvesProvider(type.mediaType).future);
    for (final shelf in available.where((s) => s.onHome)) {
      if (!order.contains(shelf.id)) order.add(shelf.id);
      (perType[shelf.id] ??= []).add((
        id: '${shelf.id}-${type.mediaType.wire}',
        label: shelf.label,
        typeLabel: type.label,
      ));
    }
  }

  final rows = <HomeShelf>[];
  for (final shelfId in order) {
    for (final row in perType[shelfId] ?? const []) {
      final mediaType = module.types
          .firstWhere((t) => row.id.endsWith(t.mediaType.wire))
          .mediaType;
      final page = await ref.watch(
        browsePageProvider(mediaType, shelfId, 1).future,
      );
      rows.add(
        HomeShelf(
          key: row.id,
          label: module.namesTypes ? '${row.label} ${row.typeLabel}' : row.label,
          mediaType: mediaType,
          posters: page.items
              .map(
                (item) => HomePoster(
                  key: '${item.source.wire}:${item.externalId}',
                  source: item.source,
                  externalId: item.externalId,
                  title: item.title,
                  caption: catalogueCaption(item),
                  coverUrl: item.coverUrl,
                ),
              )
              .toList(),
        ),
      );
    }
  }
  return rows;
}

Iterable<TrackedItem> _ofModule(NexusModule module, List<TrackedItem> library) {
  final types = module.types.map((t) => t.mediaType).toSet();
  return library.where((entry) => types.contains(entry.mediaType));
}
