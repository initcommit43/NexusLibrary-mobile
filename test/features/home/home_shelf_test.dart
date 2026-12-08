import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/home/domain/home_shelf.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';

TrackedItem _entry({
  Map<String, dynamic> metadata = const <String, dynamic>{},
  MediaType mediaType = MediaType.anime,
  int? progressCurrent,
  int? progressMax,
  ProgressUnit? progressUnit,
}) => TrackedItem(
  id: 1,
  mediaType: mediaType,
  source: Source.anilist,
  externalId: '1',
  title: 'Frieren',
  status: TrackingStatus.inProgress,
  isFavourite: false,
  metadata: metadata,
  progressCurrent: progressCurrent,
  progressMax: progressMax,
  progressUnit: progressUnit,
);

void main() {
  final now = DateTime.utc(2026, 9, 5, 12);

  group('airingCountdown', () {
    test('reads in minutes under the hour', () {
      expect(airingCountdown(now.add(const Duration(minutes: 17)), now: now), '17 minutes');
    });

    test('reads in hours under the day', () {
      expect(airingCountdown(now.add(const Duration(hours: 3)), now: now), '3 hours');
    });

    test('reads in days beyond that', () {
      expect(airingCountdown(now.add(const Duration(days: 2)), now: now), '2 days');
    });

    test('drops the plural for exactly one', () {
      expect(airingCountdown(now.add(const Duration(days: 1)), now: now), '1 day');
      expect(airingCountdown(now.add(const Duration(hours: 1)), now: now), '1 hour');
      expect(airingCountdown(now.add(const Duration(minutes: 1)), now: now), '1 minute');
    });

    test('is null once the time has passed', () {
      expect(airingCountdown(now.subtract(const Duration(minutes: 1)), now: now), isNull);
      expect(airingCountdown(now, now: now), isNull);
    });
  });

  group('airingCaption', () {
    test('names the episode and the wait', () {
      expect(
        airingCaption(10, now.add(const Duration(hours: 3)), now: now),
        'Ep 10 in 3 hours',
      );
    });

    test('says an episode is out once its time has passed', () {
      expect(airingCaption(10, now.subtract(const Duration(hours: 1)), now: now), 'Ep 10 out now');
    });

    test('names the season where episodes are numbered inside one', () {
      expect(
        airingCaption(8, now.add(const Duration(days: 2)), season: 2, now: now),
        'S2 E8 in 2 days',
      );
    });

    test('counts a dated episode in whole days, since the hour is not published', () {
      // TMDB gives a date; the adapter pins it to a morning hour so it has something to
      // store. Counting that down in hours would invent a broadcast time.
      expect(
        airingCaption(8, now.add(const Duration(days: 2)), season: 2, precise: false, now: now),
        'S2 E8 in 2 days',
      );
      expect(
        airingCaption(8, now.add(const Duration(hours: 5)), season: 2, precise: false, now: now),
        'S2 E8 today',
      );
      // Even 20 hours out can still be tomorrow, and says so rather than counting hours.
      expect(
        airingCaption(8, now.add(const Duration(hours: 20)), season: 2, precise: false, now: now),
        'S2 E8 in 1 day',
      );
      expect(
        airingCaption(8, now.subtract(const Duration(days: 1)), season: 2, precise: false, now: now),
        'S2 E8 out now',
      );
    });
  });

  group('nextEpisodeOf', () {
    test('reads the episode and its airing time', () {
      final next = nextEpisodeOf(
        _entry(metadata: <String, dynamic>{
          'nextEpisode': <String, dynamic>{'episode': 12, 'airingAt': 1789000000},
        }),
      );

      expect(next?.episode, 12);
      expect(next?.airingAt, DateTime.fromMillisecondsSinceEpoch(1789000000 * 1000));
    });

    test('is null where nothing is airing', () {
      expect(nextEpisodeOf(_entry()), isNull);
    });

    test('is null rather than throwing on a shape it does not recognise', () {
      expect(nextEpisodeOf(_entry(metadata: {'nextEpisode': 'soon'})), isNull);
      expect(
        nextEpisodeOf(_entry(metadata: {'nextEpisode': <String, dynamic>{'episode': '12'}})),
        isNull,
      );
    });

    test('carries no season where the module numbers straight through', () {
      final next = nextEpisodeOf(
        _entry(metadata: <String, dynamic>{
          'nextEpisode': <String, dynamic>{'episode': 12, 'airingAt': 1789000000},
        }),
      );

      expect(next?.season, isNull);
    });

    test('knows an anime carries an hour and a show carries only a date', () {
      final anime = nextEpisodeOf(
        _entry(metadata: <String, dynamic>{
          'nextEpisode': <String, dynamic>{'episode': 12, 'airingAt': 1789000000},
        }),
      );
      final show = nextEpisodeOf(
        _entry(metadata: <String, dynamic>{
          'nextSeasonEpisode': <String, dynamic>{
            'season': 2,
            'episode': 8,
            'airingAt': 1789000000,
          },
        }),
      );

      expect(anime?.precise, isTrue);
      expect(show?.precise, isFalse);
    });

    test('reads a show, which numbers its episodes inside a season', () {
      final next = nextEpisodeOf(
        _entry(metadata: <String, dynamic>{
          'nextSeasonEpisode': <String, dynamic>{
            'season': 2,
            'episode': 8,
            'airingAt': 1789000000,
          },
        }),
      );

      expect(next?.season, 2);
      expect(next?.episode, 8);
      expect(next?.airingAt, DateTime.fromMillisecondsSinceEpoch(1789000000 * 1000));
    });
  });

  group('progressCaption', () {
    test('names what the number counts', () {
      expect(
        progressCaption(_entry(progressCurrent: 18, progressMax: 28, progressUnit: ProgressUnit.episodes)),
        'Ep 18 of 28',
      );
      expect(
        progressCaption(_entry(progressCurrent: 364, progressMax: 374, progressUnit: ProgressUnit.chapters)),
        'Ch 364 of 374',
      );
      expect(
        progressCaption(_entry(progressCurrent: 210, progressMax: 336, progressUnit: ProgressUnit.pages)),
        'Page 210 of 336',
      );
    });

    test('drops the total where the source does not know one', () {
      expect(
        progressCaption(_entry(progressCurrent: 18, progressUnit: ProgressUnit.episodes)),
        'Ep 18',
      );
    });

    test('falls back to the medium when the source sent no unit', () {
      expect(progressCaption(_entry(mediaType: MediaType.book, progressCurrent: 143)), 'Page 143');
      expect(progressCaption(_entry(mediaType: MediaType.manga, progressCurrent: 40)), 'Ch 40');
    });

    test('shows playtime in hours, with nothing to be out of', () {
      expect(
        progressCaption(_entry(progressCurrent: 5400, progressUnit: ProgressUnit.minutes)),
        '90 h',
      );
    });

    test('is null for an entry with no progress recorded', () {
      expect(progressCaption(_entry()), isNull);
    });
  });

  group('catalogueCaption', () {
    SearchResult result({DateTime? released, Map<String, dynamic> facets = const {}}) =>
        SearchResult(
          mediaType: MediaType.anime,
          source: Source.anilist,
          externalId: '1',
          title: 'Frieren',
          releaseDate: released,
          facets: facets,
        );

    test('joins the year and whatever length the source knows', () {
      expect(
        catalogueCaption(result(released: DateTime.utc(2023), facets: {'episodes': 28})),
        '2023 · 28 eps',
      );
      expect(
        catalogueCaption(result(released: DateTime.utc(2018), facets: {'chapters': 271})),
        '2018 · 271 ch',
      );
    });

    test('drops a part the source has nothing for', () {
      expect(catalogueCaption(result(released: DateTime.utc(2023))), '2023');
      expect(catalogueCaption(result(facets: {'episodes': 28})), '28 eps');
      expect(catalogueCaption(result()), '');
    });

    test('ignores a facet of an unexpected shape', () {
      expect(catalogueCaption(result(released: DateTime.utc(2023), facets: {'episodes': '28'})), '2023');
    });
  });

  group('PosterProgress', () {
    PosterProgress progress(ProgressUnit? unit, {int current = 22, int? max = 28}) =>
        PosterProgress(entryId: 1, current: current, max: max, unit: unit);

    test('steps episodes and chapters, named for what they count', () {
      expect(progress(ProgressUnit.episodes).stepLabel, 'Ep');
      expect(progress(ProgressUnit.chapters).stepLabel, 'Ch');
    });

    test('offers no step for a unit nobody adds one of at a time', () {
      expect(progress(ProgressUnit.pages).stepLabel, isNull);
      expect(progress(ProgressUnit.minutes).stepLabel, isNull);
      expect(progress(null).stepLabel, isNull);
    });

    test('offers no step past a known end, but keeps stepping an open one', () {
      expect(progress(ProgressUnit.episodes, current: 28).stepLabel, isNull);
      expect(progress(ProgressUnit.episodes, current: 500, max: null).stepLabel, 'Ep');
    });

    test('shows the count against its end, or alone without one', () {
      expect(progress(ProgressUnit.episodes).figure, '22/28');
      expect(progress(ProgressUnit.chapters, current: 364, max: null).figure, '364');
    });

    test('reads playtime in whole hours, rounded the way the web rounds it', () {
      expect(progress(ProgressUnit.minutes, current: 11460, max: null).figure, '191 h');
      expect(progress(ProgressUnit.minutes, current: 90, max: null).figure, '2 h');
      expect(progress(ProgressUnit.minutes, current: 89, max: null).figure, '1 h');
      expect(progress(ProgressUnit.minutes, current: 0, max: null).figure, '0 h');
    });

    test('counts an entry with nothing recorded from nought', () {
      expect(PosterProgress.of(_entry(progressUnit: ProgressUnit.episodes))!.current, 0);
    });

    test('has no progress at all where the medium has no unit', () {
      // A film. Nobody counts a film in anything, so there is no figure and no step.
      expect(PosterProgress.of(_entry()), isNull);
    });
  });
}
