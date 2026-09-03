import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/media_type.dart';

part 'module_preferences.g.dart';

/// Which media types the reader has switched off. Mirrors
/// `ModulePreferenceController.ModulePreferences`.
///
/// A list of what is *off* rather than what is on: a module added to the deployment later is
/// then on for everybody by default, without a stored preference having to be migrated.
@JsonSerializable()
class ModulePreferences {
  const ModulePreferences({this.disabled = const <MediaType>[]});

  factory ModulePreferences.fromJson(Map<String, dynamic> json) =>
      _$ModulePreferencesFromJson(json);

  @JsonKey(defaultValue: <MediaType>[])
  final List<MediaType> disabled;

  bool isEnabled(MediaType mediaType) => !disabled.contains(mediaType);

  Map<String, dynamic> toJson() => _$ModulePreferencesToJson(this);
}
