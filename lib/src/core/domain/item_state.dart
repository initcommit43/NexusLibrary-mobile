import 'package:json_annotation/json_annotation.dart';

/// Whether a title is finished, still coming out, or not out yet. Mirrors
/// `dev.nexus.core.domain.ItemState`, which the server uses to decide how long its own cache
/// of an item is good for.
@JsonEnum(valueField: 'wire')
enum ItemState {
  released('RELEASED'),
  ongoing('ONGOING'),
  upcoming('UPCOMING'),

  /// Never sent; the wire name exists only so the map is total.
  unknown('UNKNOWN');

  const ItemState(this.wire);

  /// The name the API uses, in a path, a query string or a body.
  final String wire;
}
