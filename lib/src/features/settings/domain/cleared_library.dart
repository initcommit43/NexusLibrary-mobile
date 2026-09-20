import 'package:json_annotation/json_annotation.dart';

part 'cleared_library.g.dart';

/// What a clear actually removed. Mirrors `dev.nexus.core.tracking.TrackingService.Cleared`.
///
/// Counted by the server rather than by the screen: the shelves chosen are media types, and
/// how many entries sat under them is not something the phone holds.
@JsonSerializable(createToJson: false)
class ClearedLibrary {
  const ClearedLibrary({required this.entries, required this.activity});

  factory ClearedLibrary.fromJson(Map<String, dynamic> json) =>
      _$ClearedLibraryFromJson(json);

  final int entries;
  final int activity;
}
