import 'package:riverpod_annotation/riverpod_annotation.dart';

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
  return shelves.where((shelf) => shelf.posters.isNotEmpty).toList();
}

/// What airs next, soonest first, and only from what the reader is watching.
///
/// A countdown against something they are not partway through is a fact about the schedule
/// rather than about them, and the catalogue rows already carry those.
List<HomeShelf> _airing(NexusModule module, List<TrackedItem> library) {
  final owned = _ofModule(module, library).where((e) => e.status == TrackingStatus.inProgress);

  final counting = <({TrackedItem entry, int episode, DateTime airingAt})>[];
  for (final entry in owned) {
    final next = nextEpisodeOf(entry);
    if (next != null) {
      counting.add((entry: entry, episode: next.episode, airingAt: next.airingAt));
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
              title: row.entry.title,
              caption: airingCaption(row.episode, row.airingAt),
              coverUrl: row.entry.coverUrl,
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
List<HomeShelf> _inProgress(NexusModule module, List<TrackedItem> library) {
  final counting = _ofModule(module, library)
      .where((e) => e.status == TrackingStatus.inProgress && nextEpisodeOf(e) != null)
      .map((e) => e.id)
      .toSet();

  return <HomeShelf>[
    for (final type in module.types)
      HomeShelf(
        key: 'in-progress-${type.mediaType.wire}',
        label: type.inProgressVerb,
        posters: library
            .where(
              (entry) =>
                  entry.mediaType == type.mediaType &&
                  entry.status == TrackingStatus.inProgress &&
                  !counting.contains(entry.id),
            )
            .map(
              (entry) => HomePoster(
                key: '${entry.id}',
                title: entry.title,
                caption: progressCaption(entry) ?? '',
                coverUrl: entry.coverUrl,
              ),
            )
            .toList(),
      ),
  ];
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
        browsePageProvider(mediaType, shelfId, 0).future,
      );
      rows.add(
        HomeShelf(
          key: row.id,
          label: module.namesTypes ? '${row.label} ${row.typeLabel}' : row.label,
          posters: page.items
              .map(
                (item) => HomePoster(
                  key: '${item.source.wire}:${item.externalId}',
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
