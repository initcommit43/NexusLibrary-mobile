/// Reading the untyped payloads a source cached under `metadata.detail`.
///
/// Detail is stored exactly as each source sent it, so every reader of it asks the same three
/// questions: is this text, is this an object, is this a list. Answered once here rather than in
/// each source's reader, and never by throwing — a field that moved is a panel that disappears,
/// not a page that fails to open.
library;

/// A non-blank string, or null. Whitespace is not a title, a summary or a name.
String? readText(Object? value) => value is String && value.trim().isNotEmpty ? value : null;

/// A fact printed as it is, which is as often a number as a string: a year, a count.
String? readFact(Object? value) => value is num ? '$value' : readText(value);

/// An object to read keys off, or an empty one, so a caller never null-checks first.
Map<String, dynamic> readRecord(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : const <String, dynamic>{};

/// A list to walk, or an empty one.
List<dynamic> readList(Object? value) => value is List ? value : const <dynamic>[];

/// The strings in a list, skipping anything that is not one.
List<String> readStrings(Object? value) => <String>[
  for (final item in readList(value)) ?readText(item),
];

/// An id as text, whether the source sent it as a number or a string.
String? readId(Object? value) => value is int ? '$value' : readText(value);

/// "MAIN" reads as "Main", "SIDE_STORY" as "Side story".
///
/// Only a shouted enum name is rewritten. AniList sends staff roles already worded —
/// "Original Character Design" — and lowercasing those would undo the source's own care.
String? humanise(Object? raw) {
  final value = readText(raw);
  if (value == null) return null;
  if (!RegExp(r'^[A-Z0-9_]+$').hasMatch(value)) return value;
  final words = value.toLowerCase().replaceAll('_', ' ');
  return words[0].toUpperCase() + words.substring(1);
}

/// "LIGHT_NOVEL" reads as "Light Novel": the form a source or a format is named in.
String? titleCase(Object? raw) {
  final value = readText(raw);
  if (value == null) return null;
  if (!RegExp(r'^[A-Z0-9_]+$').hasMatch(value)) return value;
  return value
      .toLowerCase()
      .split('_')
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join(' ');
}

/// AniList and TMDB name formats in their own enum spelling. The common ones read better
/// written out; anything else is title-cased. Mirrors the web's `FORMAT_WORDS`.
String? formatLabel(Object? raw) {
  final value = readText(raw);
  if (value == null) return null;
  return _formatWords[value] ?? titleCase(value);
}

const Map<String, String> _formatWords = <String, String>{
  // TMDB files every ordinary series under "Scripted", which is how it tells one apart from a
  // reality show or a documentary rather than a thing to print under a title. The rest of its
  // kinds — Miniseries, Documentary, Reality — say something, and pass through as they are.
  'Scripted': 'TV Show',
  'TV': 'TV',
  'TV_SHORT': 'TV Short',
  'MOVIE': 'Movie',
  'SPECIAL': 'Special',
  'OVA': 'OVA',
  'ONA': 'ONA',
  'MUSIC': 'Music',
  'MANGA': 'Manga',
  'NOVEL': 'Novel',
  'ONE_SHOT': 'One Shot',
};

/// "140,045". Written out rather than taken from `intl`, which this app does not depend on for
/// one separator.
String groupThousands(num value) {
  final digits = value.round().abs().toString();
  final grouped = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(',');
    grouped.write(digits[i]);
  }
  return value < 0 ? '-$grouped' : '$grouped';
}

const List<String> _months = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

/// "Apr 8, 2026", the way the design writes a date.
String shortDate(DateTime date) => '${_months[date.month - 1]} ${date.day}, ${date.year}';
