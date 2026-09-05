import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/home/data/module_store.dart';
import 'package:nexus_library/src/features/home/presentation/module_picker_screen.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';

TrackedItem _entry(int id, MediaType mediaType) => TrackedItem(
  id: id,
  mediaType: mediaType,
  source: Source.anilist,
  externalId: '$id',
  title: 'Title $id',
  status: TrackingStatus.inProgress,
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
  late _FakeModuleStore store;
  late GoRouter router;

  Future<void> pump(
    WidgetTester tester, {
    String module = 'anime',
    List<TrackedItem> library = const <TrackedItem>[],
  }) async {
    store = _FakeModuleStore(module);
    router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (context, state) => const Scaffold(body: Text('home'))),
        GoRoute(
          path: '/modules',
          builder: (context, state) => const ModulePickerScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          moduleStoreProvider.overrideWithValue(store),
          entriesApiProvider.overrideWithValue(_FakeEntriesApi(library)),
        ],
        child: MaterialApp.router(theme: NexusTheme.light(), routerConfig: router),
      ),
    );
    unawaited(router.push('/modules'));
    await tester.pumpAndSettle();
  }

  testWidgets('offers every module', (tester) async {
    await pump(tester);

    expect(find.text('Games'), findsOneWidget);
    expect(find.text('Anime & Manga'), findsOneWidget);
    expect(find.text('Film & TV'), findsOneWidget);
    expect(find.text('Books'), findsOneWidget);
  });

  testWidgets('marks the one the reader is in', (tester) async {
    await pump(tester, module: 'books');

    expect(find.text('Current'), findsOneWidget);
    // The marked row is the one it belongs to, not merely present somewhere on screen.
    final row = find.ancestor(of: find.text('Current'), matching: find.byType(Column));
    expect(find.descendant(of: row.first, matching: find.text('Books')), findsOneWidget);
  });

  testWidgets('counts what each module holds', (tester) async {
    await pump(
      tester,
      module: 'games',
      library: <TrackedItem>[
        _entry(1, MediaType.anime),
        _entry(2, MediaType.manga),
        _entry(3, MediaType.book),
      ],
    );

    // Anime and manga are one module, so its count is both of them.
    expect(find.text('2 tracked'), findsOneWidget);
    expect(find.text('1 tracked'), findsOneWidget);
    expect(find.text('0 tracked'), findsOneWidget);
  });

  testWidgets('choosing a module writes it down and returns', (tester) async {
    await pump(tester, module: 'anime');

    await tester.tap(find.text('Books'));
    await tester.pumpAndSettle();

    expect(store.stored, 'books');
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('the back control returns without changing anything', (tester) async {
    await pump(tester, module: 'anime');

    await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
    await tester.pumpAndSettle();

    expect(store.stored, 'anime');
    expect(find.text('home'), findsOneWidget);
  });
}
