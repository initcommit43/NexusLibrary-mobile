import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/item_state.dart';
import '../../../core/domain/media_type.dart';
import '../../../core/domain/source.dart';
import '../../library/domain/tracked_item.dart';

part 'media_detail.g.dart';

/// One title as the catalogue holds it, with the reader's own entry when they have one.
/// Mirrors `dev.nexus.core.catalog.CatalogController.MediaResponse`.
///
/// Keyed by the catalogue rather than by an entry on purpose: a detail page has to open for
/// something nobody tracks yet, which is what makes following a relation possible.
@JsonSerializable(createToJson: false)
class MediaDetail {
  const MediaDetail({
    required this.mediaType,
    required this.source,
    required this.externalId,
    required this.title,
    this.coverUrl,
    this.releaseDate,
    this.itemState = ItemState.unknown,
    this.metadata = const <String, dynamic>{},
    this.entry,
  });

  factory MediaDetail.fromJson(Map<String, dynamic> json) => _$MediaDetailFromJson(json);

  @JsonKey(unknownEnumValue: MediaType.unknown)
  final MediaType mediaType;

  @JsonKey(unknownEnumValue: Source.unknown)
  final Source source;

  final String externalId;
  final String title;
  final String? coverUrl;
  final DateTime? releaseDate;

  @JsonKey(unknownEnumValue: ItemState.unknown)
  final ItemState itemState;

  /// The module's own shape for this title. Untyped for the same reason a search hit's facets
  /// are: it belongs to the module, and differs per media type.
  @JsonKey(defaultValue: <String, dynamic>{})
  final Map<String, dynamic> metadata;

  /// The reader's entry for this title, or null while they are not tracking it. Which is also
  /// what tells a detail screen whether to offer tracking or editing.
  final TrackedItem? entry;
}
