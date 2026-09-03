import 'package:json_annotation/json_annotation.dart';

part 'browse_shelf.g.dart';

/// One row on a module's browse page. Mirrors `dev.nexus.core.adapter.BrowseShelf`.
///
/// The label travels with the id rather than living in this client, because a shelf is the
/// adapter's idea: adding one is a change to one adapter and nothing here.
@JsonSerializable(createToJson: false)
class BrowseShelf {
  const BrowseShelf({
    required this.id,
    required this.label,
    required this.onHome,
    required this.onBrowse,
  });

  factory BrowseShelf.fromJson(Map<String, dynamic> json) => _$BrowseShelfFromJson(json);

  /// Stable, and part of a URL: this is what browse is asked for by name.
  final String id;

  final String label;

  /// Whether the module wants this row led with on its home page.
  final bool onHome;

  /// Whether the row belongs on browse. Separate from [onHome] rather than implied by it: a
  /// row worth leading with is not automatically a category anyone wants to browse.
  final bool onBrowse;
}
