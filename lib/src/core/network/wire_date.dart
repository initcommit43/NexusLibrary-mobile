/// Formats a date the way the API reads one.
///
/// Fields typed `LocalDate` on the server are parsed strictly: Dart's own
/// [DateTime.toIso8601String] would send `2026-09-03T00:00:00.000`, which Jackson refuses, so
/// anything bound for one of those fields goes through here instead.
String? wireDate(DateTime? value) => value?.toIso8601String().split('T').first;
