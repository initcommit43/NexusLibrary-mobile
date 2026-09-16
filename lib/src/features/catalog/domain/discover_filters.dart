/// What a reader has narrowed a browse page to: the chosen values of every control, by field id.
///
/// A value with equality rather than a bare map, because it is the argument a discover page is
/// cached under. Two maps holding the same choices must name the same page, or every rebuild
/// would ask the source again.
class DiscoverFilters {
  DiscoverFilters([Map<String, List<String>> values = const <String, List<String>>{}])
    : values = Map<String, List<String>>.unmodifiable(<String, List<String>>{
        for (final MapEntry(:key, :value) in values.entries)
          if (value.any((chosen) => chosen.isNotEmpty))
            key: List<String>.unmodifiable(value.where((chosen) => chosen.isNotEmpty)),
      });

  /// Fields with nothing chosen are dropped on the way in, so an emptied control and one never
  /// touched are the same question.
  final Map<String, List<String>> values;

  /// Whether anything is chosen at all. An empty set is the shelves, not a search.
  bool get isNarrowed => values.isNotEmpty;

  List<String> chosen(String fieldId) => values[fieldId] ?? const <String>[];

  /// The same choices with one field replaced. An empty list clears it.
  DiscoverFilters withField(String fieldId, List<String> chosen) =>
      DiscoverFilters(<String, List<String>>{...values, fieldId: chosen});

  @override
  bool operator ==(Object other) {
    if (other is! DiscoverFilters || other.values.length != values.length) return false;
    for (final MapEntry(:key, :value) in values.entries) {
      final theirs = other.values[key];
      if (theirs == null || theirs.length != value.length) return false;
      for (var i = 0; i < value.length; i++) {
        if (theirs[i] != value[i]) return false;
      }
    }
    return true;
  }

  // Order-insensitive across fields, as the map comparison above is; order-sensitive within
  // one, because the web sends a multi-select in the order it was picked.
  @override
  int get hashCode => Object.hashAllUnordered(
    values.entries.map((entry) => Object.hash(entry.key, Object.hashAll(entry.value))),
  );
}
