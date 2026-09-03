import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/media_type.dart';

part 'row_order.g.dart';

/// The order the reader's favourite rows are shown in, and which of them share a band with
/// the row above. Mirrors `FavouriteRowController.RowOrder`.
///
/// A media type missing from [order] keeps the app's own placing, so this never has to list
/// every module to say something about one of them.
@JsonSerializable()
class RowOrder {
  const RowOrder({this.order = const <MediaType>[], this.paired = const <MediaType>[]});

  factory RowOrder.fromJson(Map<String, dynamic> json) => _$RowOrderFromJson(json);

  @JsonKey(defaultValue: <MediaType>[])
  final List<MediaType> order;

  @JsonKey(defaultValue: <MediaType>[])
  final List<MediaType> paired;

  Map<String, dynamic> toJson() => _$RowOrderToJson(this);
}
