import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/features/catalog/domain/detail_json.dart';
import 'package:nexus_library/src/features/catalog/domain/detail_view.dart';

import 'detail_fixtures.dart';

void main() {
  group('AniList', () {
    final view = readDetail(Source.anilist, aniListDetail());

    test('reads staff with the roles AniList already words', () {
      expect(view.staff.map((person) => person.name), <String>[
        'Tappei Nagatsuki',
        'Masahiro Shinohara',
      ]);
      expect(view.staff.first.role, 'Original Story');
    });

    test('pairs a character with the actor who voices them', () {
      final role = view.characters.single;
      expect(role.character.name, 'Subaru Natsuki');
      expect(role.character.role, 'Main');
      expect(role.voiceActor?.name, 'Yuusuke Kobayashi');
      expect(role.voiceActor?.role, 'Japanese');
    });

    test('reads relations with the relation tidied and the English title first', () {
      final prequel = view.relations.firstWhere((related) => related.id == '2');
      expect(prequel.title, 'Re:ZERO Season 3');
      expect(prequel.relation, 'Prequel');
      expect(prequel.format, 'TV');
      expect(prequel.year, 2024);
      expect(view.relations.first.relation, 'Side story');
    });

    test('keeps tag weight and spoiler marks', () {
      expect(view.tags.first.rank, 97);
      expect(view.tags.last.spoiler, isTrue);
    });

    test('reads the distributions, keyed by the source status', () {
      expect(view.statusDistribution.first.key, 'CURRENT');
      expect(view.statusDistribution.first.label, 'Current');
      expect(view.statusDistribution.first.amount, 89856);
      expect(view.scoreDistribution.last.label, '100');
    });

    test('reads a YouTube trailer and the links out', () {
      expect(view.trailer?.url, 'https://www.youtube.com/watch?v=abc123');
      expect(view.links.first.language, 'Japanese');
      expect(view.links.last.language, isNull);
    });

    test('recommendations stay empty, since AniList detail does not send them', () {
      expect(view.recommendations, isEmpty);
    });

    test('drops anything malformed instead of failing', () {
      final broken = readDetail(Source.anilist, <String, dynamic>{
        'staff': 'not a list',
        'tags': <dynamic>[42, <String, dynamic>{'name': ''}],
        'relations': <String, dynamic>{
          'edges': <dynamic>[<String, dynamic>{'node': <String, dynamic>{}}],
        },
        'trailer': <String, dynamic>{'id': 'x', 'site': 'dailymotion'},
      });
      expect(broken.staff, isEmpty);
      expect(broken.tags, isEmpty);
      expect(broken.relations, isEmpty);
      expect(broken.trailer, isNull);
    });
  });

  test('IGDB reads companies, related and similar games, and both ratings', () {
    final view = readDetail(Source.igdb, <String, dynamic>{
      'screenshots': <dynamic>['https://example.com/1.jpg', 'https://example.com/2.jpg'],
      'companies': <dynamic>[
        <String, dynamic>{'name': 'Rockstar North', 'role': 'Developer'},
      ],
      'themes': <dynamic>['Action'],
      'modes': <dynamic>['Single player'],
      'related': <dynamic>[
        <String, dynamic>{'id': 5, 'name': 'GTA Online', 'relation': 'Expansion'},
      ],
      'similar': <dynamic>[
        <String, dynamic>{'id': 6, 'name': 'Red Dead Redemption 2'},
      ],
      'criticRating': 96.4,
      'criticRatingCount': 12,
      'rating': 88.8,
      'ratingCount': 3400,
      'videos': <dynamic>[
        <String, dynamic>{'id': 'yt1'},
      ],
    });

    expect(view.banner, 'https://example.com/1.jpg');
    expect(view.staff.single.role, 'Developer');
    expect(view.tags.map((tag) => tag.name), <String>['Action', 'Single player']);
    expect(view.tags.every((tag) => tag.rank == 0), isTrue);
    expect(view.relations.single.relation, 'Expansion');
    expect(view.recommendations.single.relation, 'Similar');
    expect(view.recommendations.single.id, '6');
    expect(view.scores.map((score) => '${score.label} ${score.value}'), <String>[
      'Critics 96%',
      'Players 89%',
    ]);
    expect(view.scores.last.count, 3400);
    expect(view.trailer?.url, 'https://www.youtube.com/watch?v=yt1');
  });

  test('TMDB reads cast apart from crew, and scales its rating out of a hundred', () {
    final view = readDetail(Source.tmdb, <String, dynamic>{
      'cast': <dynamic>[
        <String, dynamic>{'name': 'Keanu Reeves', 'role': 'Neo'},
      ],
      'crew': <dynamic>[
        <String, dynamic>{'name': 'Lana Wachowski', 'role': 'Director'},
      ],
      'keywords': <dynamic>['hacker'],
      'recommendations': <dynamic>[
        <String, dynamic>{'id': '604', 'name': 'The Matrix Reloaded', 'year': '2003'},
      ],
      'voteAverage': 8.2,
      'voteCount': 25000,
    });

    expect(view.cast.single.role, 'Neo');
    expect(view.staff.single.name, 'Lana Wachowski');
    expect(view.recommendations.single.year, 2003);
    expect(view.scores.single.value, '82%');
    expect(view.scores.single.count, 25000);
  });

  test('Open Library reads authors, subjects and a rating out of five', () {
    final view = readDetail(Source.openLibrary, <String, dynamic>{
      'authors': <dynamic>[
        <String, dynamic>{'name': 'Ursula K. Le Guin', 'lived': '1929-2018'},
      ],
      'subjects': <dynamic>['Fantasy'],
      'ratingAverage': 4.2,
      'ratingCount': 900,
      'stats': <String, dynamic>{
        'statusDistribution': <dynamic>[
          <String, dynamic>{'status': 'PLANNING', 'amount': 10},
        ],
      },
    });

    expect(view.authors.single.role, '1929-2018');
    expect(view.tags.single.name, 'Fantasy');
    expect(view.scores.single.value, '84%');
    expect(view.statusDistribution.single.label, 'Planning');
  });

  test('an empty detail, or a source with no reader, is the empty view', () {
    expect(readDetail(Source.anilist, const <String, dynamic>{}), same(MediaDetailView.empty));
    expect(
      readDetail(Source.unknown, <String, dynamic>{'staff': <dynamic>[]}),
      same(MediaDetailView.empty),
    );
  });

  group('reading helpers', () {
    test('humanise rewrites only shouted enum names', () {
      expect(humanise('SIDE_STORY'), 'Side story');
      expect(humanise('Original Character Design'), 'Original Character Design');
      expect(humanise('  '), isNull);
    });

    test('formats read as the web writes them', () {
      expect(formatLabel('TV'), 'TV');
      expect(formatLabel('TV_SHORT'), 'TV Short');
      expect(formatLabel('LIGHT_NOVEL'), 'Light Novel');
      expect(formatLabel(null), isNull);
    });

    test('names a show what it is, not what TMDB files it under', () {
      // "Scripted" is TMDB's way of saying "not a reality show". It is not a media type.
      expect(formatLabel('Scripted'), 'TV Show');
      // Its other kinds do say something, and are left alone.
      expect(formatLabel('Miniseries'), 'Miniseries');
      expect(formatLabel('Documentary'), 'Documentary');
    });

    test('groups thousands and writes a short date', () {
      expect(groupThousands(140045), '140,045');
      expect(groupThousands(746), '746');
      expect(groupThousands(1000000), '1,000,000');
      expect(shortDate(DateTime.utc(2026, 4, 8)), 'Apr 8, 2026');
    });
  });
}
