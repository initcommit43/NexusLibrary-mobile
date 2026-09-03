// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'module_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ModulePreferences _$ModulePreferencesFromJson(Map<String, dynamic> json) =>
    ModulePreferences(
      disabled:
          (json['disabled'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$MediaTypeEnumMap, e))
              .toList() ??
          [],
    );

Map<String, dynamic> _$ModulePreferencesToJson(ModulePreferences instance) =>
    <String, dynamic>{
      'disabled': instance.disabled.map((e) => _$MediaTypeEnumMap[e]!).toList(),
    };

const _$MediaTypeEnumMap = {
  MediaType.game: 'GAME',
  MediaType.movie: 'MOVIE',
  MediaType.show: 'SHOW',
  MediaType.anime: 'ANIME',
  MediaType.manga: 'MANGA',
  MediaType.book: 'BOOK',
  MediaType.unknown: 'UNKNOWN',
};
