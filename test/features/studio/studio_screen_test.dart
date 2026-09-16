import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';
import 'package:nexus_library/src/features/studio/presentation/studio_screen.dart';
import 'package:nexus_library/src/routing/app_routes.dart';

import '../catalog/catalog_fakes.dart';

SearchResult _work(String id, String title, int year) => SearchResult(
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: id,
  title: title,
  releaseDate: DateTime.utc(year),
  facets: const <String, dynamic>{'format': 'TV', 'episodes': 12},
);

class _FakeEntriesApi implements EntriesApi {
  @override
  Future<List<TrackedItem>> list() async => const <TrackedItem>[
    TrackedItem(
      id: 5,
      mediaType: MediaType.anime,
      source: Source.anilist,
      externalId: '2',
      title: 'Medalist Season 2',
      status: TrackingStatus.planning,
      isFavourite: false,
    ),
  ];

  @override
  Future<TrackedItem> get(int entryId) => throw UnimplementedError();

  @override
  Future<TrackedItem> track(TrackRequest request) => throw UnimplementedError();

  @override
  Future<TrackedItem> update(int entryId, EntryUpdate change) => throw UnimplementedError();

  @override
  Future<void> delete(int entryId) => throw UnimplementedError();

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) => throw UnimplementedError();
}

void main() {
  late FakeCatalogApi catalog;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(402, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    catalog = FakeCatalogApi(
      studioPages: <int, StudioWorks>{
        1: StudioWorks(
          name: 'ENGI',
          items: <SearchResult>[
            _work('1', 'Medalist Movie', 2026),
            _work('2', 'Medalist Season 2', 2025),
          ],
          hasMore: true,
        ),
        2: StudioWorks(name: 'ENGI', items: <SearchResult>[_work('3', 'Odekake Kozame', 2025)]),
      },
    );

    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => const StudioScreen(source: Source.anilist, studioId: '1234'),
        ),
        GoRoute(
          path: AppRoute.media.path,
          name: AppRoute.media.name,
          builder: (context, state) => Text('media ${state.pathParameters['externalId']}'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogApiProvider.overrideWithValue(catalog),
          entriesApiProvider.overrideWithValue(_FakeEntriesApi()),
        ],
        child: MaterialApp.router(theme: NexusTheme.light(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('heads itself with the studio name and groups the works by year', (tester) async {
    await pump(tester);

    expect(find.text('ENGI'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
    expect(find.text('Medalist Movie'), findsOneWidget);
    expect(find.text('TV · 12 eps'), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.text('2026')).dy,
      lessThan(tester.getTopLeft(find.text('2025')).dy),
    );
  });

  testWidgets('turns the years around', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Newest first'));
    await tester.pumpAndSettle();

    expect(find.text('Oldest first'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('2025')).dy,
      lessThan(tester.getTopLeft(find.text('2026')).dy),
    );
  });

  testWidgets('narrows to what is on the reader list', (tester) async {
    await pump(tester);

    await tester.tap(find.text('On my list'));
    await tester.pumpAndSettle();

    expect(find.text('Medalist Season 2'), findsOneWidget);
    expect(find.text('Medalist Movie'), findsNothing);
  });

  testWidgets('loads the next page under the first, then stops offering more', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();

    expect(catalog.studioPagesAsked, <int>[1, 2]);
    expect(find.text('Odekake Kozame'), findsOneWidget);
    expect(find.text('Medalist Movie'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
  });

  testWidgets('a work opens its own page', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Medalist Movie'));
    await tester.pumpAndSettle();

    expect(find.text('media 1'), findsOneWidget);
  });
}
