import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/features/library/domain/entry_edit.dart';
import 'package:nexus_library/src/features/library/domain/entry_subject.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';

EntrySubject _entry({
  int? rating = 85,
  int? progressCurrent = 16,
  int? progressMax = 28,
  ProgressUnit? unit = ProgressUnit.episodes,
  DateTime? startedAt,
  String? notes,
}) => EntrySubject.tracked(
  TrackedItem(
    id: 7,
    mediaType: MediaType.anime,
    source: Source.anilist,
    externalId: '7',
    title: 'Frieren',
    status: TrackingStatus.inProgress,
    isFavourite: false,
    rating: rating,
    progressCurrent: progressCurrent,
    progressMax: progressMax,
    progressUnit: unit,
    startedAt: startedAt,
    notes: notes,
  ),
);

void main() {
  group('score', () {
    test('shows a rating out of ten with one decimal, and nothing when unrated', () {
      expect(scoreText(85), '8.5');
      expect(scoreText(100), '10.0');
      expect(scoreText(null), '');
    });

    test('reads a typed score onto the hundred-point wire', () {
      final entry = _entry();
      expect(readRating('7', entry), 70);
      expect(readRating('9,1', entry), 91);
      expect(readRating('14', entry), 100);
    });

    test('keeps the stored rating when the field is emptied or unreadable', () {
      final entry = _entry();
      expect(readRating('', entry), 85);
      expect(readRating('.', entry), 85);
    });
  });

  group('progress', () {
    test('counts episodes as they are and played time in hours', () {
      expect(progressText(16, ProgressUnit.episodes), '16');
      expect(progressText(90, ProgressUnit.minutes), '1.5');
      expect(progressText(null, ProgressUnit.episodes), '');
    });

    test('turns typed hours back into minutes', () {
      final entry = _entry(progressCurrent: 90, unit: ProgressUnit.minutes);
      expect(readProgress('2.5', entry), 150);
    });

    test('does not move played time that only rounded for display', () {
      final entry = _entry(progressCurrent: 100, unit: ProgressUnit.minutes);
      expect(readProgress(progressText(100, ProgressUnit.minutes), entry), 100);
    });

    test('labels the number by what it counts', () {
      expect(progressLabel(ProgressUnit.episodes), 'Episodes');
      expect(progressLabel(ProgressUnit.minutes), 'Hours');
      expect(progressLabel(null), 'Progress');
    });

    test('limits the stepper to the known length, in the unit shown', () {
      expect(progressLimit(_entry()), 28);
      expect(progressLimit(_entry(progressMax: 600, unit: ProgressUnit.minutes)), 10);
      expect(progressLimit(_entry(progressMax: null)), isNull);
    });
  });

  group('stepper', () {
    test('steps up and down, never below nought', () {
      expect(stepText('16', 1, decimals: 0), '17');
      expect(stepText('0', -1, decimals: 0), '0');
      expect(stepText('8.5', 0.5, decimals: 1, limit: 10), '9.0');
    });

    test('stops at the limit but leaves a value already past it alone', () {
      expect(stepText('9.8', 0.5, decimals: 1, limit: 10), '10.0');
      expect(stepText('30', 1, decimals: 0, limit: 28), '30');
      expect(stepText('30', -1, decimals: 0, limit: 28), '29');
    });

    test('does not turn an empty field into a nought by stepping down', () {
      expect(stepText('', -0.5, decimals: 1), '');
      expect(stepText('', 0.5, decimals: 1), '0.5');
    });
  });

  group('changes', () {
    test('is null when nothing moved', () {
      final entry = _entry(startedAt: DateTime(2026, 5, 13));
      expect(
        entryChanges(
          entry,
          status: entry.status,
          rating: 85,
          progressCurrent: 16,
          startedAt: DateTime(2026, 5, 13),
          finishedAt: null,
          notes: '',
        ),
        isNull,
      );
    });

    test('sends only the fields that moved', () {
      final entry = _entry();
      final change = entryChanges(
        entry,
        status: entry.status,
        rating: 85,
        progressCurrent: 17,
        startedAt: DateTime(2026, 5, 13),
        finishedAt: null,
        notes: 'Rewatch the finale.',
      );

      expect(change!.toJson(), <String, dynamic>{
        'progressCurrent': 17,
        'startedAt': '2026-05-13',
        'notes': 'Rewatch the finale.',
      });
    });

    test('sends a status only when it changed', () {
      final entry = _entry();
      final change = entryChanges(
        entry,
        status: TrackingStatus.completed,
        rating: 85,
        progressCurrent: 16,
        startedAt: null,
        finishedAt: null,
        notes: '',
      );

      expect(change!.toJson(), <String, dynamic>{'status': 'COMPLETED'});
    });

    test('sends an emptied note, which the server does clear', () {
      final entry = _entry(notes: 'Old note');
      final change = entryChanges(
        entry,
        status: entry.status,
        rating: 85,
        progressCurrent: 16,
        startedAt: null,
        finishedAt: null,
        notes: '',
      );

      expect(change!.toJson(), <String, dynamic>{'notes': ''});
    });
  });
}
