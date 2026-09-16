import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/features/library/application/library_controller.dart';
import 'package:nexus_library/src/features/library/application/tracked_status.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';

TrackedItem _item(int id, Source source, String externalId, TrackingStatus status) =>
    TrackedItem(
      id: id,
      mediaType: MediaType.anime,
      source: source,
      externalId: externalId,
      title: 'Title $id',
      status: status,
      isFavourite: false,
    );

class _FakeEntriesApi implements EntriesApi {
  _FakeEntriesApi(this.entries);

  final List<TrackedItem> entries;

  @override
  Future<List<TrackedItem>> list() async => entries;

  @override
  Future<TrackedItem> get(int entryId) => throw UnimplementedError();

  @override
  Future<TrackedItem> track(TrackRequest request) => throw UnimplementedError();

  @override
  Future<TrackedItem> update(int entryId, EntryUpdate change) async {
    final before = entries.firstWhere((e) => e.id == entryId);
    return _item(entryId, before.source, before.externalId, change.status!);
  }

  @override
  Future<void> delete(int entryId) => throw UnimplementedError();

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) =>
      throw UnimplementedError();
}

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        entriesApiProvider.overrideWithValue(
          _FakeEntriesApi(<TrackedItem>[
            _item(1, Source.anilist, '154587', TrackingStatus.completed),
            _item(2, Source.tmdb, '154587', TrackingStatus.planning),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  test('answers with the reader own status for a title they track', () async {
    await container.read(libraryProvider.future);

    expect(
      container.read(trackedStatusProvider(Source.anilist, '154587')),
      TrackingStatus.completed,
    );
  });

  test('matches on the source as well as the id, which is only unique within one', () async {
    await container.read(libraryProvider.future);

    expect(
      container.read(trackedStatusProvider(Source.tmdb, '154587')),
      TrackingStatus.planning,
    );
  });

  test('is null for a title not in the library', () async {
    await container.read(libraryProvider.future);

    expect(container.read(trackedStatusProvider(Source.anilist, '1')), isNull);
  });

  test('is null until the library has loaded', () {
    expect(container.read(trackedStatusProvider(Source.anilist, '154587')), isNull);
  });

  test('follows a status changed elsewhere', () async {
    final seen = <TrackingStatus?>[];
    container.listen(
      trackedStatusProvider(Source.anilist, '154587'),
      (_, next) => seen.add(next),
      fireImmediately: true,
    );
    await container.read(libraryProvider.future);
    await container.pump();

    await container
        .read(libraryProvider.notifier)
        .edit(1, const EntryUpdate(status: TrackingStatus.dropped));
    await container.pump();

    expect(seen, <TrackingStatus?>[null, TrackingStatus.completed, TrackingStatus.dropped]);
  });
}
