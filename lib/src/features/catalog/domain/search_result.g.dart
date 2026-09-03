// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchResult _$SearchResultFromJson(Map<String, dynamic> json) => SearchResult(
  mediaType: $enumDecode(
    _$MediaTypeEnumMap,
    json['mediaType'],
    unknownValue: MediaType.unknown,
  ),
  source: $enumDecode(
    _$SourceEnumMap,
    json['source'],
    unknownValue: Source.unknown,
  ),
  externalId: json['externalId'] as String,
  title: json['title'] as String,
  coverUrl: json['coverUrl'] as String?,
  releaseDate: json['releaseDate'] == null
      ? null
      : DateTime.parse(json['releaseDate'] as String),
  facets: json['facets'] as Map<String, dynamic>? ?? {},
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
