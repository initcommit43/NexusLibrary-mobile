import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/progress_unit.dart';
import '../../../core/domain/tracking_status.dart';
import '../../../core/network/wire_date.dart';

part 'entry_update.g.dart';

/// A partial edit to one entry. Mirrors `dev.nexus.core.tracking.dto.UpdateEntryRequest`:
/// every field is optional and an omitted one is left as it was.
///
/// Which means a value cannot be cleared through here — sending null does nothing rather than
/// emptying the field. The server has the same hole and no screen needs it yet; when one does,
/// it is a backend change first.
@JsonSerializable(createFactory: false, includeIfNull: false)
class EntryUpdate {
  const EntryUpdate({
    this.status,
    this.rating,
    this.progressCurrent,
    this.progressMax,
    this.progressUnit,
    this.startedAt,
    this.finishedAt,
    this.isFavourite,
    this.notes,
  });

  final TrackingStatus? status;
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

  Map<String, dynamic> toJson() => _$EntryUpdateToJson(this);
}
