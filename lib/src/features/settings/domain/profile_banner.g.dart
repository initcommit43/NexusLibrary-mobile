// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_banner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileBanner _$ProfileBannerFromJson(Map<String, dynamic> json) =>
    ProfileBanner(
      imageUrl: json['imageUrl'] as String,
      title: json['title'] as String,
      mediaType: $enumDecode(_$MediaTypeEnumMap, json['mediaType']),
      source: $enumDecode(_$SourceEnumMap, json['source']),
      externalId: json['externalId'] as String,
      focusX: (json['focusX'] as num?)?.toInt() ?? 50,
      focusY: (json['focusY'] as num?)?.toInt() ?? 50,
      zoom: (json['zoom'] as num?)?.toInt() ?? 100,
    );

const _$MediaTypeEnumMap = {
  MediaType.game: 'GAME',
  MediaType.movie: 'MOVIE',
  MediaType.show: 'SHOW',
  MediaType.anime: 'ANIME',
  MediaType.manga: 'MANGA',
  MediaType.book: 'BOOK',
  MediaType.unknown: 'UNKNOWN',
};

const _$SourceEnumMap = {
  Source.igdb: 'IGDB',
  Source.tmdb: 'TMDB',
  Source.anilist: 'ANILIST',
  Source.openLibrary: 'OPEN_LIBRARY',
  Source.unknown: 'UNKNOWN',
};
