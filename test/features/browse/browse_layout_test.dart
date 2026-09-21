import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/features/browse/domain/browse_layout.dart';
import 'package:nexus_library/src/features/catalog/domain/discover_filters.dart';
import 'package:nexus_library/src/features/catalog/domain/filter_field.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';

FilterField _field(String id, FilterKind kind) => FilterField(id: id, label: id, kind: kind);

SearchResult _result({Map<String, dynamic> facets = const <String, dynamic>{}, DateTime? date}) =>
    SearchResult(
      mediaType: MediaType.anime,
      source: Source.anilist,
      externalId: '1',
      title: 'Frieren',
      releaseDate: date,
      facets: facets,
    );

void main() {
  group('filter rows', () {
    test('lays out the anime bar as drawn', () {
      final rows = filterRows(<FilterField>[
        _field('q', FilterKind.text),
        _field('genres', FilterKind.multi),
        _field('year', FilterKind.select),
        _field('season', FilterKind.select),
        _field('format', FilterKind.select),
        _field('status', FilterKind.select),
      ]);

      expect(rows.map((row) => row.map((field) => field.id).toList()).toList(), <List<String>>[
        <String>['genres'],
        <String>['year', 'season'],
        <String>['format', 'status'],
      ]);
    });

    test('gives an odd select a full row, up with the other full rows', () {
      final rows = filterRows(<FilterField>[
        _field('genres', FilterKind.multi),
        _field('year', FilterKind.select),
        _field('format', FilterKind.select),
        _field('status', FilterKind.select),
      ]);

      expect(rows.map((row) => row.map((field) => field.id).toList()).toList(), <List<String>>[
        <String>['genres'],
        <String>['status'],
        <String>['year', 'format'],
      ]);
    });

    test('pairs two selects even with a multi-select declared between them', () {
      final rows = filterRows(<FilterField>[
        _field('status', FilterKind.select),
        _field('genres', FilterKind.multi),
        _field('year', FilterKind.select),
      ]);

      expect(rows.map((row) => row.map((field) => field.id).toList()).toList(), <List<String>>[
        <String>['genres'],
        <String>['status', 'year'],
      ]);
    });

    test('lays out the games bar with its two selects side by side', () {
      final rows = filterRows(<FilterField>[
        _field('q', FilterKind.text),
        _field('status', FilterKind.select),
        _field('genres', FilterKind.multi),
        _field('platform', FilterKind.multi),
        _field('year', FilterKind.select),
      ]);

      expect(rows.map((row) => row.map((field) => field.id).toList()).toList(), <List<String>>[
        <String>['genres'],
        <String>['platform'],
        <String>['status', 'year'],
      ]);
    });

    test('lays out the film bar with language full width above the pair', () {
      final rows = filterRows(<FilterField>[
        _field('q', FilterKind.text),
        _field('genres', FilterKind.multi),
        _field('year', FilterKind.select),
        _field('rating', FilterKind.select),
        _field('language', FilterKind.select),
      ]);

      expect(rows.map((row) => row.map((field) => field.id).toList()).toList(), <List<String>>[
        <String>['genres'],
        <String>['language'],
        <String>['year', 'rating'],
      ]);
    });

    test('lays out the books bar, which has no multi-select at all', () {
      final rows = filterRows(<FilterField>[
        _field('q', FilterKind.text),
        _field('subject', FilterKind.select),
        _field('year', FilterKind.select),
        _field('language', FilterKind.select),
      ]);

      expect(rows.map((row) => row.map((field) => field.id).toList()).toList(), <List<String>>[
        <String>['language'],
        <String>['subject', 'year'],
      ]);
    });

    test('draws nothing for a kind this build does not know', () {
      expect(filterRows(<FilterField>[_field('range', FilterKind.unknown)]), isEmpty);
    });

    test('finds the field the pull-down search types into', () {
      expect(
        searchFieldOf(<FilterField>[
          _field('genres', FilterKind.multi),
          _field('q', FilterKind.text),
        ])?.id,
        'q',
      );
      expect(searchFieldOf(<FilterField>[_field('year', FilterKind.select)]), isNull);
    });
  });

  group('option sections', () {
    test('splits genres from tags by the prefix on their values', () {
      final sections = optionSections(const <FilterOption>[
        FilterOption(value: 'genre:Action', label: 'Action'),
        FilterOption(value: 'tag:Isekai', label: 'Isekai'),
        FilterOption(value: 'genre:Drama', label: 'Drama'),
      ]);

      expect(sections.map((s) => s.heading), <String?>['Genres', 'Tags']);
      expect(sections.first.options.map((o) => o.label), <String>['Action', 'Drama']);
    });

    test('keeps a plain list as one group with no heading', () {
      final sections = optionSections(const <FilterOption>[
        FilterOption(value: 'WINTER', label: 'Winter'),
        FilterOption(value: 'SPRING', label: 'Spring'),
      ]);

      expect(sections.single.heading, isNull);
      expect(sections.single.options, hasLength(2));
    });
  });

  group('ranked row', () {
    test('reads the facts in the order drawn', () {
      final result = _result(
        facets: <String, dynamic>{'score': 91, 'format': 'TV', 'episodes': 28},
        date: DateTime.utc(2023, 9, 29),
      );

      expect(rankedFacts(result), '91% · TV · 28 episodes · 2023');
    });

    test('counts chapters for manga and leaves out what the source did not know', () {
      final result = _result(facets: <String, dynamic>{'chapters': 140, 'score': 'high'});

      expect(rankedFacts(result), '140 chapters');
    });

    test('reads genres only when they arrive as a list', () {
      expect(
        rankedGenres(
          _result(
            facets: <String, dynamic>{
              'genres': <dynamic>['Drama', 'Fantasy'],
            },
          ),
        ),
        <String>['Drama', 'Fantasy'],
      );
      expect(rankedGenres(_result(facets: <String, dynamic>{'genres': 'Drama'})), isEmpty);
    });
  });

  group('discover filters', () {
    test('an emptied control is the same question as one never touched', () {
      final touched = DiscoverFilters()
          .withField('year', <String>['2024'])
          .withField('year', <String>[]);

      expect(touched, DiscoverFilters());
      expect(touched.hashCode, DiscoverFilters().hashCode);
      expect(touched.isNarrowed, isFalse);
    });

    test('field order does not change the question, value order does', () {
      final a = DiscoverFilters(<String, List<String>>{
        'year': <String>['2024'],
        'genres': <String>['genre:Action', 'tag:Isekai'],
      });
      final b = DiscoverFilters(<String, List<String>>{
        'genres': <String>['genre:Action', 'tag:Isekai'],
        'year': <String>['2024'],
      });
      final reordered = DiscoverFilters(<String, List<String>>{
        'genres': <String>['tag:Isekai', 'genre:Action'],
        'year': <String>['2024'],
      });

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(reordered));
    });
  });
}
