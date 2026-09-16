import 'package:json_annotation/json_annotation.dart';

part 'filter_field.g.dart';

/// Mirrors `dev.nexus.core.adapter.FilterField.Kind`.
@JsonEnum(fieldRename: FieldRename.screamingSnake)
enum FilterKind {
  /// A free-text box. Browse feeds it from the pull-down search rather than drawing it.
  text,

  /// One of the options, or none.
  select,

  /// Any number of the options.
  multi,

  /// A kind a later server invented. Such a control is left off the page rather than drawn as
  /// something it may not be.
  unknown,
}

/// One choice inside a control. Mirrors `FilterField.FilterOption`.
@JsonSerializable(createToJson: false)
class FilterOption {
  const FilterOption({required this.value, required this.label});

  factory FilterOption.fromJson(Map<String, dynamic> json) => _$FilterOptionFromJson(json);

  /// What is sent. For AniList's genres and tags this carries a `genre:` or `tag:` prefix,
  /// because the source takes the two as different arguments and "Mecha" is both.
  final String value;

  /// What the reader picks.
  final String label;
}

/// One control a media type's browse page offers. Mirrors `dev.nexus.core.adapter.FilterField`.
///
/// Which controls exist is the adapter's answer rather than this client's — a season is
/// AniList's idea and a platform is IGDB's — so the page draws whatever list it is handed.
@JsonSerializable(createToJson: false)
class FilterField {
  const FilterField({
    required this.id,
    required this.label,
    required this.kind,
    this.options = const <FilterOption>[],
  });

  factory FilterField.fromJson(Map<String, dynamic> json) => _$FilterFieldFromJson(json);

  /// The query parameter the chosen values are sent under.
  final String id;

  final String label;

  @JsonKey(unknownEnumValue: FilterKind.unknown)
  final FilterKind kind;

  @JsonKey(defaultValue: <FilterOption>[])
  final List<FilterOption> options;
}
