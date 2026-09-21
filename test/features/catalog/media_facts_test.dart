import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/features/catalog/domain/detail_view.dart';
import 'package:nexus_library/src/features/catalog/domain/media_facts.dart';
import 'package:nexus_library/src/features/media/presentation/widgets/detail_head.dart';

import 'detail_fixtures.dart';

void main() {
  group('infoFacts', () {
    final facts = infoFacts(reZero());
    InfoFact named(String label) => facts.firstWhere((fact) => fact.label == label);

    test('lists what AniList knows, in the order the design draws it', () {
      expect(facts.map((fact) => fact.label), <String>[
        'Genres',
        'Episodes',
        'Duration',
        'Start date',
        'Season',
        'Studios',
        'Producers',
        'Source',
        'Romaji',
        'English',
        'Native',
      ]);
    });

    test('words each value the way the design does', () {
      expect(named('Genres').summary, 'Action, Drama');
      expect(named('Episodes').summary, '19');
      expect(named('Duration').summary, '24 min');
      expect(named('Start date').summary, 'Apr 8, 2026');
      expect(named('Season').summary, 'Spring 2026');
      expect(named('Source').summary, 'Light Novel');
    });

    test('splits studios from producers and carries the id their page needs', () {
      expect(named('Studios').values.single.label, 'WHITE FOX');
      expect(named('Studios').values.single.studioId, '314');
      expect(named('Producers').values.map((value) => value.label), <String>['KADOKAWA', 'AT-X']);
    });

    test('opens lists and titles, but not a count or a date', () {
      expect(named('Genres').expandable, isTrue);
      expect(named('Producers').expandable, isTrue);
      expect(named('English').expandable, isTrue);
      expect(named('Episodes').expandable, isFalse);
      expect(named('Start date').expandable, isFalse);
    });

    test('falls back to the plain studio names before detail has loaded', () {
      final withNames = infoFacts(
        reZero(
          detail: const <String, dynamic>{},
          extraMetadata: <String, dynamic>{
            'studios': <dynamic>['WHITE FOX'],
          },
        ),
      );
      final studios = withNames.firstWhere((fact) => fact.label == 'Studios');
      expect(studios.values.single.studioId, isNull);
    });
  });

  group('detailTabsFor', () {
    test('always offers Info, and the rest only where there is something behind them', () {
      expect(detailTabsFor(hasPeople: false, hasRelated: false, hasStats: false), <DetailTab>[
        DetailTab.info,
      ]);

      expect(detailTabsFor(hasPeople: true, hasRelated: false, hasStats: true), <DetailTab>[
        DetailTab.info,
        DetailTab.people,
        DetailTab.stats,
      ]);
    });

    test('keeps them in their drawn order', () {
      expect(
        detailTabsFor(hasPeople: true, hasRelated: true, hasStats: true, hasAchievements: true),
        DetailTab.values,
      );
    });

    test('offers achievements only to a game, which is the only thing that has any', () {
      expect(
        detailTabsFor(hasPeople: true, hasRelated: true, hasStats: false, hasAchievements: true),
        <DetailTab>[DetailTab.info, DetailTab.people, DetailTab.related, DetailTab.achievements],
      );
    });
  });

  group('the dates on a book', () {
    test('says the year once, and not a day Open Library never published', () {
      // The adapter dates a book to January the first of its first-publication year so a
      // shelf can sort. Printing that day as a fact would be inventing it.
      final rows = infoFacts(dune());

      expect(rows.map((fact) => '${fact.label}: ${fact.summary}'), contains('First published: 1965'));
      expect(rows.map((fact) => fact.label), isNot(contains('Start date')));
    });

    test('prefers what the work itself says, where it says anything', () {
      final rows = infoFacts(
        dune(detail: <String, dynamic>{'firstPublished': 'August 1, 1965'}),
      );

      expect(
        rows.map((fact) => '${fact.label}: ${fact.summary}'),
        contains('First published: August 1, 1965'),
      );
      expect(rows.map((fact) => fact.label), isNot(contains('Start date')));
    });

    test('still dates a title whose source publishes a real one', () {
      // An anime knows the day it started, so that row stays.
      expect(infoFacts(reZero()).map((fact) => fact.label), contains('Start date'));
    });
  });

  group('headlineStats', () {
    test('leads with the airing countdown, then the scores and counts', () {
      final now = DateTime.utc(2026, 9, 16, 12);
      final airingAt = now.add(const Duration(hours: 19)).millisecondsSinceEpoch ~/ 1000;
      final media = reZero(detail: aniListDetail(airingAt: airingAt));

      final stats = headlineStats(media, readDetail(Source.anilist, detailOf(media)), now: now);

      expect(stats.map((stat) => '${stat.label}: ${stat.value}'), <String>[
        'Airing: Ep 17 in 19 hours',
        'Average score: 90%',
        'Mean score: 90%',
        'Popularity: 140,045',
        'Favourites: 7,399',
      ]);
    });

    test("counts down a show's next episode, which is numbered inside its season", () {
      final now = DateTime.utc(2026, 9, 16, 12);
      final airingAt = now.add(const Duration(days: 2)).millisecondsSinceEpoch ~/ 1000;
      final media = reZero(
        detail: const <String, dynamic>{},
        extraMetadata: <String, dynamic>{
          'nextSeasonEpisode': <String, dynamic>{'season': 2, 'episode': 8, 'airingAt': airingAt},
        },
      );

      final stats = headlineStats(media, MediaDetailView.empty, now: now);

      expect(stats.first.label, 'Airing');
      expect(stats.first.value, 'S2 E8 in 2 days');
    });

    test('drops the countdown once the episode is out', () {
      final media = reZero(detail: aniListDetail(airingAt: 1));
      final stats = headlineStats(media, MediaDetailView.empty);
      expect(stats.first.label, 'Average score');
    });

    test("carries another source's own ratings", () {
      final stats = headlineStats(
        reZero(detail: const <String, dynamic>{}),
        const MediaDetailView(scores: <DetailScore>[DetailScore(label: 'Critics', value: '96%')]),
      );
      expect(stats.last.label, 'Critics');
    });
  });

  test('rankings are worded the way AniList assembles them', () {
    final rankings = rankingsOf(reZero());
    expect(rankings.map((ranking) => ranking.text), <String>[
      '#3 Highest rated all time',
      '#1 Most popular Spring 2026',
    ]);
    expect(rankings.first.kind, RankingKind.rated);
    expect(rankings.last.kind, RankingKind.popular);
  });

  test('the synopsis loses its HTML and entities', () {
    expect(synopsisOf(reZero()), 'In the deadly battle at Priestella,\n\nSubaru & his allies won.');
  });

  test('a link names its audience by language code', () {
    expect(
      linkLabel(const ExternalLink(site: 'Twitter', url: 'u', language: 'Japanese')),
      'Twitter (JP)',
    );
    expect(linkLabel(const ExternalLink(site: 'Crunchyroll', url: 'u')), 'Crunchyroll');
  });

  test('relatedForPage keeps its own side and the crossings, in reading order', () {
    final view = readDetail(Source.anilist, aniListDetail());
    final related = relatedForPage(view.relations, MediaType.anime);

    expect(related.map(relationCaption), <String>[
      'Source · Novel',
      'Prequel · TV',
      'Side story · ONA',
    ]);
  });

  test('credits are named for the medium', () {
    expect(creditsLabel(MediaType.anime), 'Staff');
    expect(creditsLabel(MediaType.movie), 'Crew');
    expect(creditsLabel(MediaType.game), 'Made by');
  });
}
