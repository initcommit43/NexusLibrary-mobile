import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/import_provider.dart';
import '../../../core/domain/media_type.dart';
import '../../../core/domain/progress_unit.dart';
import '../../../core/domain/source.dart';
import '../../../core/domain/tracking_status.dart';

part 'tracked_item.g.dart';

/// One title in the reader's library: the catalogue record and what they have done with it,
/// flattened into a single row exactly as `dev.nexus.core.tracking.dto.TrackedItemResponse`
/// sends it.
///
/// Every enum here is read with a fallback rather than strictly, because the server is free
/// to add values under v1 and an installed build cannot be patched to meet them.
@JsonSerializable(createToJson: false)
class TrackedItem {
  const TrackedItem({
    required this.id,
    required this.mediaType,
    required this.source,
    required this.externalId,
    required this.title,
    required this.status,
    required this.isFavourite,
    this.coverUrl,
    this.releaseDate,
    this.metadata = const <String, dynamic>{},
    this.rating,
    this.progressCurrent,
    this.progressMax,
    this.progressUnit,
    this.progressExtra = const <String, dynamic>{},
    this.startedAt,
    this.finishedAt,
    this.favouriteRank,
    this.importedFrom,
    this.notes,
    this.updatedAt,
    this.lastActivityAt,
  });

  factory TrackedItem.fromJson(Map<String, dynamic> json) => _$TrackedItemFromJson(json);

  /// The entry's id, which is what every mutation addresses — not the item's.
  final int id;

  @JsonKey(unknownEnumValue: MediaType.unknown)
  final MediaType mediaType;

  @JsonKey(unknownEnumValue: Source.unknown)
  final Source source;

  final String externalId;
  final String title;
  final String? coverUrl;

  /// Sent as a date without a time, so only the calendar day is meaningful.
  final DateTime? releaseDate;

  /// Whatever the item's module carries that core does not model. Read as untyped on purpose:
  /// the shape belongs to the module and differs per media type.
  @JsonKey(defaultValue: <String, dynamic>{})
  final Map<String, dynamic> metadata;

  @JsonKey(unknownEnumValue: TrackingStatus.unknown)
  final TrackingStatus status;

  /// Nought to a hundred, or null when the reader has not rated it.
  final int? rating;

  final int? progressCurrent;
  final int? progressMax;

  @JsonKey(unknownEnumValue: ProgressUnit.unknown)
  final ProgressUnit? progressUnit;

  /// The per-user shape a module needs and core does not model — today, unlocked achievements.
  @JsonKey(defaultValue: <String, dynamic>{})
  final Map<String, dynamic> progressExtra;

  final DateTime? startedAt;
  final DateTime? finishedAt;

  /// The wire spells this the American way; the app does not.
  @JsonKey(name: 'favorite')
  final bool isFavourite;

  /// Where it sits among the reader's favourites, null while they are in default order.
  @JsonKey(name: 'favoriteRank')
  final int? favouriteRank;

  /// Which service this entry was imported from, if it was not added by hand.
  @JsonKey(unknownEnumValue: ImportProvider.unknown)
  final ImportProvider? importedFrom;

  final String? notes;

  /// When this row was last written. An import writes a whole library at one moment, so this
  /// says nothing about when the reader was last at any of it — [lastActivityAt] does.
  final DateTime? updatedAt;

  /// When anything last happened to this title, here or on the service it came from. Null for
  /// a title nothing has happened to yet.
  final DateTime? lastActivityAt;
}

/// What one step of an entry's progress is called on a card: "Ep", "Ch" or "Page".
///
/// The medium decides when the source sent no unit. A book whose page count nobody knew still
/// counts pages, and "Ep 143" under it reads as a bug.
String progressNoun(TrackedItem entry) => switch (entry.progressUnit) {
  ProgressUnit.episodes => 'Ep',
  ProgressUnit.chapters => 'Ch',
  ProgressUnit.pages => 'Page',
  _ => switch (entry.mediaType) {
    MediaType.book => 'Page',
    MediaType.manga => 'Ch',
    _ => 'Ep',
  },
};
