import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';

SearchResult _work(
  String id, {
  DateTime? released,
  Map<String, dynamic> facets = const <String, dynamic>{},
}) => SearchResult(
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: id,
  title: 'Work $id',
  releaseDate: released,
  facets: facets,
);

void main() {
  final works = <SearchResult>[
    _work('a', released: DateTime.utc(2026, 4)),
    _work('b', released: DateTime.utc(2025, 1)),
    _work('c'),
    _work('d', released: DateTime.utc(2026, 1)),
  ];

  group('worksByYear', () {
    test('groups newest first, with undated work above all of it', () {
      final years = worksByYear(works, newestFirst: true);

      expect(years.map((group) => group.year), <String>['TBA', '2026', '2025']);
      expect(years[1].works.map((work) => work.externalId), <String>['a', 'd']);
    });

    test('turns the years around but still leads with what is announced', () {
      final years = worksByYear(works, newestFirst: false);

      expect(years.map((group) => group.year), <String>['TBA', '2025', '2026']);
    });

    test('has nothing to group when there is nothing', () {
      expect(worksByYear(const <SearchResult>[], newestFirst: true), isEmpty);
    });
  });

  test('a card is captioned with its format and length', () {
    expect(
      studioWorkCaption(_work('a', facets: <String, dynamic>{'format': 'TV', 'episodes': 12})),
      'TV · 12 eps',
    );
    expect(studioWorkCaption(_work('b', facets: <String, dynamic>{'format': 'MOVIE'})), 'Movie');
    expect(studioWorkCaption(_work('c', facets: <String, dynamic>{'chapters': 40})), '40 ch');
    expect(studioWorkCaption(_work('d')), '');
  });

  test('reads a page with no name and no items', () {
    final page = StudioWorks.fromJson(<String, dynamic>{'name': null, 'items': null});

    expect(page.name, isNull);
    expect(page.items, isEmpty);
    expect(page.hasMore, isFalse);
  });
}
