import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/home/data/module_store.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';
import 'package:nexus_library/src/features/library/presentation/library_screen.dart';

TrackedItem _entry(
  int id, {
  required String title,
  MediaType mediaType = MediaType.anime,
  TrackingStatus status = TrackingStatus.inProgress,
  int? progressCurrent = 12,
  int? progressMax = 28,
}) => TrackedItem(
  id: id,
  mediaType: mediaType,
  source: Source.anilist,
  externalId: '$id',
  title: title,
  status: status,
  isFavourite: false,
  progressCurrent: progressCurrent,
  progressMax: progressMax,
  progressUnit: ProgressUnit.episodes,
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
  Future<TrackedItem> update(int entryId, EntryUpdate change) => throw UnimplementedError();

  @override
  Future<void> delete(int entryId) => throw UnimplementedError();

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) =>
      throw UnimplementedError();
}

class _FakeModuleStore implements ModuleStore {
  _FakeModuleStore(this.stored);

  String? stored;

  @override
  Future<String?> read() async => stored;

  @override
  Future<void> write(String slug) async => stored = slug;
}

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required List<TrackedItem> entries,
    String module = 'anime',
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entriesApiProvider.overrideWithValue(_FakeEntriesApi(entries)),
          moduleStoreProvider.overrideWithValue(_FakeModuleStore(module)),
        ],
        child: MaterialApp(theme: NexusTheme.light(), home: const LibraryScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  final library = <TrackedItem>[
    _entry(1, title: 'Frieren'),
    _entry(2, title: 'Vinland Saga', status: TrackingStatus.completed),
    _entry(3, title: 'Berserk', mediaType: MediaType.manga),
  ];

  testWidgets('shows the shelves in order, with their counts', (tester) async {
    await pump(tester, entries: library);

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);
    expect(find.text('Watching'), findsOneWidget);
    // Two anime; the manga belongs to the other half of the module.
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('opens on the module first medium and holds only that one', (tester) async {
    await pump(tester, entries: library);

    expect(find.text('Frieren'), findsOneWidget);
    expect(find.text('Vinland Saga'), findsOneWidget);
    expect(find.text('Berserk'), findsNothing);
  });

  testWidgets('switching medium changes what is on the shelf', (tester) async {
    await pump(tester, entries: library);

    await tester.tap(find.text('Manga'));
    await tester.pumpAndSettle();

    expect(find.text('Berserk'), findsOneWidget);
    expect(find.text('Frieren'), findsNothing);
  });

  testWidgets('a chip narrows the shelf to one status', (tester) async {
    await pump(tester, entries: library);

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.text('Vinland Saga'), findsOneWidget);
    expect(find.text('Frieren'), findsNothing);
  });

  group('the search field', () {
    testWidgets('stays out of the way until the list is pulled past its top', (tester) async {
      await pump(tester, entries: library);

      expect(find.text('Search your library'), findsNothing);
    });

    testWidgets('comes out when the list is pulled down', (tester) async {
      await pump(tester, entries: library);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 220));
      await tester.pumpAndSettle();

      expect(find.text('Search your library'), findsOneWidget);
    });

    testWidgets('narrows the shelf to what was typed', (tester) async {
      await pump(tester, entries: library);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 220));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'vin');
      await tester.pumpAndSettle();

      expect(find.text('Vinland Saga'), findsOneWidget);
      expect(find.text('Frieren'), findsNothing);
    });

    testWidgets('says so when nothing matches', (tester) async {
      await pump(tester, entries: library);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 220));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();

      expect(find.textContaining('Nothing here matches'), findsOneWidget);
    });

    testWidgets('clearing it puts the field away and brings the shelf back', (tester) async {
      await pump(tester, entries: library);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 220));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'vin');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(CupertinoIcons.xmark_circle_fill));
      await tester.pumpAndSettle();

      expect(find.text('Search your library'), findsNothing);
      expect(find.text('Frieren'), findsOneWidget);
    });
  });
}
