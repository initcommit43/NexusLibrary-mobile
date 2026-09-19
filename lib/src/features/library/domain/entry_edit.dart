import 'dart:math' as math;

import '../../../core/domain/progress_unit.dart';
import '../../../core/domain/tracking_status.dart';
import 'entry_subject.dart';
import 'entry_update.dart';
import 'track_request.dart';

// The rules behind the edit sheet's fields, kept apart from the widgets so they can be tested
// without pumping a sheet. A score is out of ten with one decimal, as the web shows it, and a
// hundred on the wire; played time is stored in minutes and edited in hours, again as on the web.

const int _minutesPerHour = 60;

/// The score as its field shows it, or empty for a title the reader has not rated.
String scoreText(int? rating) => rating == null ? '' : (rating / 10).toStringAsFixed(1);

/// The rating the score field holds, or the entry's own when the field was not touched.
///
/// An emptied field also keeps the stored rating: the server reads a missing value as
/// "unchanged", so there is no way to send "no rating" and pretending otherwise would lose it
/// silently on the next load.
int? readRating(String text, EntrySubject entry) {
  if (text == scoreText(entry.rating)) return entry.rating;
  final score = _number(text);
  if (score == null) return entry.rating;
  return (score.clamp(0, 10) * 10).round();
}

/// The progress as its field shows it, in the unit a reader counts in.
String progressText(int? current, ProgressUnit? unit) {
  if (current == null) return '';
  return unit == ProgressUnit.minutes
      ? (current / _minutesPerHour).toStringAsFixed(1)
      : '$current';
}

/// The progress the field holds, in the unit the wire stores.
///
/// Compared against the field's starting text first, because hours round to one decimal and
/// reading 100 minutes back as "1.7" hours would otherwise save 102 without anyone asking.
int? readProgress(String text, EntrySubject entry) {
  final unit = entry.progressUnit;
  if (text == progressText(entry.progressCurrent, unit)) return entry.progressCurrent;
  final value = _number(text);
  if (value == null) return entry.progressCurrent;
  final wire = unit == ProgressUnit.minutes ? value * _minutesPerHour : value;
  return math.max(0, wire.round());
}

/// What the progress number counts, as the label beside it.
String progressLabel(ProgressUnit? unit) => switch (unit) {
  ProgressUnit.episodes => 'Episodes',
  ProgressUnit.chapters => 'Chapters',
  ProgressUnit.pages => 'Pages',
  ProgressUnit.minutes => 'Hours',
  _ => 'Progress',
};

/// The longest value the progress stepper walks up to, in the unit the field shows, or null
/// when the title has no known length.
double? progressLimit(EntrySubject entry) {
  final max = entry.progressMax;
  if (max == null || max <= 0) return null;
  return entry.progressUnit == ProgressUnit.minutes ? max / _minutesPerHour : max.toDouble();
}

/// One press of a stepper: the field's value moved by [step], never below nought and never
/// past [limit]. A value already beyond the limit is left where it is rather than pulled back,
/// since a reader who typed it knows something the catalogue does not.
String stepText(String text, double step, {required int decimals, double? limit}) {
  final typed = _number(text);
  // Minus on an empty field would otherwise write a nought, turning "not rated" into a rating
  // of zero the reader never gave.
  if (typed == null && step < 0) return text;
  final current = typed ?? 0;
  var next = math.max(0, current + step).toDouble();
  if (step > 0 && limit != null) {
    if (current >= limit) return text;
    next = math.min(next, limit);
  }
  return next.toStringAsFixed(decimals);
}

/// Only what the reader changed, or null when they changed nothing.
///
/// Status goes only when it moved. The server completes an entry whose progress reaches its
/// end, but treats a status sent in the same request as the reader overruling that — so
/// resending the one that was already there would switch the rule off for every save.
EntryUpdate? entryChanges(
  EntrySubject entry, {
  required TrackingStatus status,
  required int? rating,
  required int? progressCurrent,
  required DateTime? startedAt,
  required DateTime? finishedAt,
  required String notes,
}) {
  final change = EntryUpdate(
    status: status == entry.status ? null : status,
    rating: rating == entry.rating ? null : rating,
    progressCurrent: progressCurrent == entry.progressCurrent ? null : progressCurrent,
    startedAt: _sameDay(startedAt, entry.startedAt) ? null : startedAt,
    finishedAt: _sameDay(finishedAt, entry.finishedAt) ? null : finishedAt,
    notes: notes == (entry.notes ?? '') ? null : notes,
  );
  return change.toJson().isEmpty ? null : change;
}

/// The whole of what the sheet holds, as the request that first puts a title in the library.
///
/// Nothing is diffed here, unlike [entryChanges]: there is no stored row to compare against,
/// so every field the reader filled in goes with the title on the way in.
TrackRequest trackRequestFor(
  EntrySubject subject, {
  required TrackingStatus status,
  required int? rating,
  required int? progressCurrent,
  required DateTime? startedAt,
  required DateTime? finishedAt,
  required String notes,
}) => TrackRequest(
  source: subject.source,
  externalId: subject.externalId,
  status: status,
  rating: rating,
  progressCurrent: progressCurrent,
  progressUnit: subject.progressUnit,
  startedAt: startedAt,
  finishedAt: finishedAt,
  notes: notes.isEmpty ? null : notes,
);

/// Commas are accepted as the decimal mark: a German keyboard offers nothing else.
double? _number(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

bool _sameDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return a == b;
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
