import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/library/application/library_controller.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';

TrackedItem _item(
  int id, {
  String title = 'One Piece',
  TrackingStatus status = TrackingStatus.inProgress,
}) => TrackedItem(
  id: id,
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: '$id',
  title: title,
  status: status,
  isFavourite: false,
);

/// Stands in for the endpoints. Implementing the class rather than mocking it keeps the
/// controller's expectations of the API honest: a signature change breaks this file too.
class _FakeEntriesApi implements EntriesApi {
  _FakeEntriesApi(this.entries);

  List<TrackedItem> entries;

  /// Set to make the next write fail, the way a refusal from the server would.
  ApiFailure? refuseWith;

  int listCalls = 0;

  @override
  Future<List<TrackedItem>> list() async {
    listCalls++;
    return entries;
  }

  @override
  Future<TrackedItem> get(int entryId) async =>
      entries.firstWhere((entry) => entry.id == entryId);

  @override
  Future<TrackedItem> track(TrackRequest request) async {
    _refuseIfAsked();
    return _item(99, title: 'Frieren', status: request.status);
  }

  @override
  Future<TrackedItem> update(int entryId, EntryUpdate change) async {
    _refuseIfAsked();
    return _item(entryId, title: 'One Piece', status: change.status ?? TrackingStatus.paused);
  }

  @override
  Future<void> delete(int entryId) async => _refuseIfAsked();

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) async => entries;

  void _refuseIfAsked() {
    final refusal = refuseWith;
    if (refusal != null) {
      throw refusal;
    }
  }
}

void main() {
  late _FakeEntriesApi api;
  late ProviderContainer container;

  setUp(() {
    api = _FakeEntriesApi(<TrackedItem>[_item(7), _item(8, title: 'Vinland Saga')]);
    container = ProviderContainer(
      overrides: [entriesApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
  });

  test('loads what the reader is tracking', () async {
    final entries = await container.read(libraryProvider.future);

    expect(entries.map((entry) => entry.id), <int>[7, 8]);
  });

  test('folds an edit into the list in place', () async {
    await container.read(libraryProvider.future);

    await container
        .read(libraryProvider.notifier)
        .edit(7, const EntryUpdate(status: TrackingStatus.completed));

    final entries = container.read(libraryProvider).value!;
    expect(entries.map((entry) => entry.id), <int>[7, 8]);
    expect(entries.first.status, TrackingStatus.completed);
  });

  test('does not put the library back into loading while one row is edited', () async {
    await container.read(libraryProvider.future);

    final seen = <AsyncValue<List<TrackedItem>>>[];
    container.listen(libraryProvider, (_, next) => seen.add(next));

    await container
        .read(libraryProvider.notifier)
        .edit(7, const EntryUpdate(status: TrackingStatus.completed));

    expect(seen.any((state) => state.isLoading), isFalse);
    expect(api.listCalls, 1);
  });

  test('appends a newly tracked title', () async {
    await container.read(libraryProvider.future);

    await container.read(libraryProvider.notifier).track(
      const TrackRequest(
        source: Source.anilist,
        externalId: '52991',
        status: TrackingStatus.planning,
      ),
    );

    expect(container.read(libraryProvider).value!.map((entry) => entry.id), <int>[7, 8, 99]);
  });

  test('drops what was removed', () async {
    await container.read(libraryProvider.future);

    await container.read(libraryProvider.notifier).remove(7);

    expect(container.read(libraryProvider).value!.map((entry) => entry.id), <int>[8]);
  });

  test('leaves the list alone when a write is refused, and reports it', () async {
    await container.read(libraryProvider.future);
    api.refuseWith = const ServerFailure('That entry is gone.', status: 404);

    await expectLater(
      container.read(libraryProvider.notifier).remove(7),
      throwsA(isA<ServerFailure>()),
    );
    expect(container.read(libraryProvider).value!.map((entry) => entry.id), <int>[7, 8]);
  });

  test('refetches an entry read on its own once it is edited', () async {
    container.listen(entryProvider(7), (_, _) {});
    expect((await container.read(entryProvider(7).future)).status, TrackingStatus.inProgress);
    api.entries = <TrackedItem>[_item(7, status: TrackingStatus.completed)];

    await container
        .read(libraryProvider.notifier)
        .edit(7, const EntryUpdate(status: TrackingStatus.completed));

    expect((await container.read(entryProvider(7).future)).status, TrackingStatus.completed);
  });

  test('reads one entry without the library being loaded', () async {
    final entry = await container.read(entryProvider(8).future);

    expect(entry.title, 'Vinland Saga');
    expect(api.listCalls, 0);
  });
}
