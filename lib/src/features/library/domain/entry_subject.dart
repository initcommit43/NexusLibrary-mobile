import '../../../core/domain/media_type.dart';
import '../../../core/domain/progress_unit.dart';
import '../../../core/domain/source.dart';
import '../../../core/domain/tracking_status.dart';
import 'tracked_item.dart';

/// What the edit sheet is working on.
///
/// A cover opens the sheet whether or not the title is in the reader's library, so the sheet
/// cannot be built around an entry. For a title already tracked this carries that entry's
/// values and its id; for one that is not, the fields start empty and saving is what creates
/// the row. Everything the sheet reads goes through here, which is why the field rules in
/// `entry_edit.dart` take this rather than a [TrackedItem].
class EntrySubject {
  const EntrySubject._({
    required this.source,
    required this.externalId,
    required this.status,
    this.id,
    this.mediaType,
    this.rating,
    this.progressCurrent,
    this.progressMax,
    this.progressUnit,
    this.startedAt,
    this.finishedAt,
    this.notes,
  });

  /// An entry the reader already has.
  EntrySubject.tracked(TrackedItem entry)
    : this._(
        id: entry.id,
        mediaType: entry.mediaType,
        source: entry.source,
        externalId: entry.externalId,
        status: entry.status,
        rating: entry.rating,
        progressCurrent: entry.progressCurrent,
        progressMax: entry.progressMax,
        progressUnit: entry.progressUnit,
        startedAt: entry.startedAt,
        finishedAt: entry.finishedAt,
        notes: entry.notes,
      );

  /// A title the reader does not track yet.
  ///
  /// [status] is what the sheet opens on, and saving writes it: a title being put on a list
  /// for the first time is being planned until the reader says otherwise. The catalogue's
  /// length and unit are passed where the caller knows them, so the progress stepper has
  /// something to walk up to on a title that is not in the library yet.
  const EntrySubject.untracked({
    required Source source,
    required String externalId,
    MediaType? mediaType,
    TrackingStatus status = TrackingStatus.planning,
    int? progressMax,
    ProgressUnit? progressUnit,
  }) : this._(
         source: source,
         externalId: externalId,
         mediaType: mediaType,
         status: status,
         progressMax: progressMax,
         progressUnit: progressUnit,
       );

  /// The entry's id, or null for a title that is not in the library. What tells a save that
  /// creates from a save that edits, and what hides delete on a title there is nothing to
  /// delete from.
  final int? id;

  final MediaType? mediaType;
  final Source source;
  final String externalId;

  final TrackingStatus status;
  final int? rating;
  final int? progressCurrent;
  final int? progressMax;
  final ProgressUnit? progressUnit;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String? notes;

  bool get isTracked => id != null;
}
