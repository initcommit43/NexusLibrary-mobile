import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/progress_unit.dart';
import '../../../core/domain/source.dart';
import '../../../core/domain/tracking_status.dart';
import '../../../core/network/wire_date.dart';

part 'track_request.g.dart';

/// Starts tracking a title, caching the catalogue record on first sighting. Mirrors
/// `dev.nexus.core.tracking.dto.TrackRequest`.
@JsonSerializable(createFactory: false, includeIfNull: false)
class TrackRequest {
  const TrackRequest({
    required this.source,
    required this.externalId,
    required this.status,
    this.rating,
    this.progressCurrent,
    this.progressMax,
    this.progressUnit,
    this.startedAt,
    this.finishedAt,
    this.isFavourite,
    this.notes,
  });

  final Source source;
  final String externalId;
  final TrackingStatus status;

  /// Nought to a hundred; the server rejects anything outside it.
  final int? rating;

  final int? progressCurrent;
  final int? progressMax;
  final ProgressUnit? progressUnit;

  @JsonKey(toJson: wireDate)
  final DateTime? startedAt;

  @JsonKey(toJson: wireDate)
  final DateTime? finishedAt;

  @JsonKey(name: 'favorite')
  final bool? isFavourite;

  final String? notes;

  Map<String, dynamic> toJson() => _$TrackRequestToJson(this);
}
