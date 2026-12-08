import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/features/library/domain/library_filter.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';

TrackedItem _entry(
  int id, {
  String title = 'Frieren',
  MediaType mediaType = MediaType.anime,
  TrackingStatus status = TrackingStatus.inProgress,
  int? progressCurrent,
  int? progressMax,
  ProgressUnit? progressUnit = ProgressUnit.episodes,
  DateTime? lastActivityAt,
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
  progressUnit: progressUnit,
  lastActivityAt: lastActivityAt,
);

void main() {
  group('the shelves', () {
    test('lead with everything and leave in-progress until last', () {
      expect(libraryShelves, <TrackingStatus?>[
        null,
        TrackingStatus.planning,
        TrackingStatus.completed,
        TrackingStatus.paused,
        TrackingStatus.dropped,
        TrackingStatus.inProgress,
      ]);
    });

    test('shorten the planning shelf for a chip, and word the rest per medium', () {
      expect(shelfLabel(null, null), 'All');
      expect(shelfLabel(MediaType.anime, TrackingStatus.planning), 'Planned');
      expect(shelfLabel(MediaType.manga, TrackingStatus.planning), 'Planned');
      expect(shelfLabel(MediaType.anime, TrackingStatus.inProgress), 'Watching');
      expect(shelfLabel(MediaType.manga, TrackingStatus.inProgress), 'Reading');
      expect(shelfLabel(MediaType.game, TrackingStatus.inProgress), 'Playing');
      expect(shelfLabel(MediaType.anime, TrackingStatus.paused), 'On hold');
    });
  });

  group('shelfContents', () {
    final library = <TrackedItem>[
      _entry(1, mediaType: MediaType.anime, status: TrackingStatus.inProgress),
      _entry(2, mediaType: MediaType.anime, status: TrackingStatus.completed),
      _entry(3, mediaType: MediaType.manga, status: TrackingStatus.inProgress),
    ];

    test('holds one medium at a time', () {
      expect(shelfContents(library, MediaType.anime, null).map((e) => e.id), <int>[1, 2]);
      expect(shelfContents(library, MediaType.manga, null).map((e) => e.id), <int>[3]);
    });

    test('narrows to one status when given one', () {
      expect(
        shelfContents(library, MediaType.anime, TrackingStatus.completed).map((e) => e.id),
        <int>[2],
      );
    });

    test('puts what was touched last at the front', () {
      final ordered = shelfContents(
        <TrackedItem>[
          _entry(1, lastActivityAt: DateTime.utc(2026, 9, 1)),
          _entry(2, lastActivityAt: DateTime.utc(2026, 9, 5)),
          _entry(3, lastActivityAt: DateTime.utc(2026, 9, 3)),
        ],
        MediaType.anime,
        null,
      );

      expect(ordered.map((e) => e.id), <int>[2, 3, 1]);
    });

    test('falls back to the alphabet for entries nothing has happened to', () {
      final ordered = shelfContents(
        <TrackedItem>[_entry(1, title: 'Vinland Saga'), _entry(2, title: 'Berserk')],
        MediaType.anime,
        null,
      );

      expect(ordered.map((e) => e.title), <String>['Berserk', 'Vinland Saga']);
    });
  });

  test('shelfCounts gives every chip its own number', () {
    final counts = shelfCounts(
      <TrackedItem>[
        _entry(1, status: TrackingStatus.inProgress),
        _entry(2, status: TrackingStatus.completed),
        _entry(3, status: TrackingStatus.completed),
        _entry(4, mediaType: MediaType.manga, status: TrackingStatus.completed),
      ],
      MediaType.anime,
    );

    expect(counts[null], 3);
    expect(counts[TrackingStatus.completed], 2);
    expect(counts[TrackingStatus.inProgress], 1);
    expect(counts[TrackingStatus.dropped], 0);
  });

  group('progressLine', () {
    test('says where the reader left off', () {
      expect(
        progressLine(_entry(1, progressCurrent: 12, progressMax: 28)),
        'Ep 12 of 28',
      );
      expect(
        progressLine(_entry(1,
            mediaType: MediaType.manga,
            progressUnit: ProgressUnit.chapters,
            progressCurrent: 364,
            progressMax: 374)),
        'Ch 364 of 374',
      );
    });

    test('counts a book in pages even when its source sent no unit', () {
      expect(
        progressLine(_entry(1, mediaType: MediaType.book, progressUnit: null, progressCurrent: 143)),
        'Page 143',
      );
    });

    test('shows playtime in hours', () {
      expect(
        progressLine(_entry(1,
            mediaType: MediaType.game,
            progressUnit: ProgressUnit.minutes,
            progressCurrent: 5400)),
        '90 h',
      );
    });

    test('names the shelf where nothing has been recorded', () {
      expect(
        progressLine(_entry(1, status: TrackingStatus.planning)),
        'Plan to watch',
      );
    });
  });
}
