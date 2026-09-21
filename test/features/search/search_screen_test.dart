import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/poster_card.dart';
import 'package:nexus_library/src/features/catalog/domain/achievement.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_page.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_shelf.dart';
import 'package:nexus_library/src/features/catalog/domain/discover_filters.dart';
import 'package:nexus_library/src/features/catalog/domain/filter_field.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';
import 'package:nexus_library/src/features/home/data/module_store.dart';
import 'package:nexus_library/src/features/search/presentation/search_screen.dart';

SearchResult _hit(String title) => SearchResult(
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: title,
  title: title,
  releaseDate: DateTime.utc(2024),
  facets: const <String, dynamic>{'episodes': 12, 'format': 'TV'},
);

/// Publishes what the AniList adapter publishes: a text box, one multi and two selects.
class _FakeCatalogApi implements CatalogApi {
  @override
  Future<List<Achievement>> achievements({required Source source, required String externalId}) async =>
      const <Achievement>[];
  final List<DiscoverFilters> discovered = <DiscoverFilters>[];

  @override
  Future<List<FilterField>> filters(MediaType mediaType) async => const <FilterField>[
    FilterField(id: 'q', label: 'Search', kind: FilterKind.text, options: <FilterOption>[]),
    FilterField(
      id: 'genres',
      label: 'Genres & Tags',
      kind: FilterKind.multi,
      options: <FilterOption>[FilterOption(value: 'genre:Action', label: 'Action')],
    ),
    FilterField(
      id: 'format',
      label: 'Format',
      kind: FilterKind.select,
      options: <FilterOption>[FilterOption(value: 'TV', label: 'TV')],
    ),
    FilterField(
      id: 'status',
      label: 'Airing Status',
      kind: FilterKind.select,
      options: <FilterOption>[FilterOption(value: 'FINISHED', label: 'Finished')],
    ),
  ];

  @override
  Future<BrowsePage> discover({
    required MediaType mediaType,
    required DiscoverFilters filters,
    int page = 1,
  }) async {
    discovered.add(filters);
    return BrowsePage(items: <SearchResult>[_hit('Frieren')]);
  }

  @override
  Future<List<SearchResult>> search({required MediaType mediaType, required String query}) =>
      throw UnimplementedError();

  @override
  Future<List<BrowseShelf>> shelves(MediaType mediaType) => throw UnimplementedError();

  @override
  Future<BrowsePage> browse({
    required MediaType mediaType,
    required String shelf,
    int page = 1,
  }) => throw UnimplementedError();

  @override
  Future<MediaDetail> media({required Source source, required String externalId}) =>
      throw UnimplementedError();

  @override
  Future<StudioWorks> studioWorks({
    required Source source,
    required String studioId,
    int page = 1,
  }) => throw UnimplementedError();
}

class _FakeModuleStore implements ModuleStore {
  @override
  Future<String?> read() async => 'anime';

  @override
  Future<void> write(String slug) async {}
}

void main() {
  late _FakeCatalogApi api;

  setUp(() => api = _FakeCatalogApi());

  Future<void> pump(WidgetTester tester) async {
    // An iPhone 17 at its natural size, which is what the artboards are drawn on.
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogApiProvider.overrideWithValue(api),
          moduleStoreProvider.overrideWithValue(_FakeModuleStore()),
        ],
        child: MaterialApp(theme: NexusTheme.light(), home: const SearchScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Types into the field and waits out the settle, the way a reader pausing would.
  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the field with the narrowing controls put away', (tester) async {
    await pump(tester);

    expect(find.text('Search type'), findsOneWidget);
    expect(find.text('More filters'), findsOneWidget);
    expect(find.text('Genres & Tags'), findsNothing);
    // Nothing is asked of the catalogue until there is a question.
    expect(api.discovered, isEmpty);
  });

  testWidgets('rests the field on the floor while the keyboard is down', (tester) async {
    await pump(tester);

    final field = tester.getRect(find.byType(TextField));
    final screen = tester.view.physicalSize.height / tester.view.devicePixelRatio;

    // Within a thumb's reach of the bottom rather than floating in the middle of the page.
    expect(screen - field.bottom, lessThan(40));
  });

  testWidgets('lifts the field onto the keyboard when it comes up', (tester) async {
    await pump(tester);
    final resting = tester.getRect(find.byType(TextField));

    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    final lifted = tester.getRect(find.byType(TextField));
    final keyboard = 900 / tester.view.devicePixelRatio;

    expect(lifted.bottom, lessThan(resting.bottom));
    // Sitting on the keyboard, not a second keyboard's height above it.
    expect((resting.bottom - lifted.bottom - keyboard).abs(), lessThan(4));
  });

  testWidgets('sends the typed words as the field the adapter published', (tester) async {
    await pump(tester);

    await type(tester, 'frieren');

    expect(api.discovered, isNotEmpty);
    expect(api.discovered.last.chosen('q'), <String>['frieren']);
  });

  testWidgets('waits for a pause rather than asking once per letter', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), 'fri');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'frieren');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(api.discovered.length, 1);
    expect(api.discovered.single.chosen('q'), <String>['frieren']);
  });

  testWidgets('draws what came back as covers', (tester) async {
    await pump(tester);

    await type(tester, 'frieren');

    expect(find.byType(PosterCard), findsOneWidget);
    expect(find.text('Frieren'), findsOneWidget);
  });

  testWidgets('more filters shows every control the adapter published', (tester) async {
    await pump(tester);

    await tester.tap(find.text('More filters'));
    await tester.pumpAndSettle();

    expect(find.text('Genres & Tags'), findsOneWidget);
    expect(find.text('Format'), findsOneWidget);
    expect(find.text('Airing Status'), findsOneWidget);
    // The text field is the search box at the foot, not a row in the card.
    expect(find.text('Search'), findsNothing);
    expect(find.text('Hide filters'), findsOneWidget);
  });

  testWidgets('hide filters puts them away again', (tester) async {
    await pump(tester);

    await tester.tap(find.text('More filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hide filters'));
    await tester.pumpAndSettle();

    expect(find.text('Format'), findsNothing);
    expect(find.text('More filters'), findsOneWidget);
  });

  testWidgets('offers no reset until something is narrowed', (tester) async {
    await pump(tester);

    await tester.tap(find.text('More filters'));
    await tester.pumpAndSettle();

    expect(find.text('Reset'), findsNothing);
  });

  testWidgets('a chosen filter travels with the question and can be reset', (tester) async {
    await pump(tester);

    await tester.tap(find.text('More filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Format'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TV'));
    await tester.pumpAndSettle();

    expect(api.discovered.last.chosen('format'), <String>['TV']);
    expect(find.text('Reset'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(find.text('Reset'), findsNothing);
  });
}
