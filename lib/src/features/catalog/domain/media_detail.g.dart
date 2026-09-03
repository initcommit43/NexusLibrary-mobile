// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaDetail _$MediaDetailFromJson(Map<String, dynamic> json) => MediaDetail(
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
  itemState:
      $enumDecodeNullable(
        _$ItemStateEnumMap,
        json['itemState'],
        unknownValue: ItemState.unknown,
      ) ??
      ItemState.unknown,
  metadata: json['metadata'] as Map<String, dynamic>? ?? {},
  entry: json['entry'] == null
      ? null
      : TrackedItem.fromJson(json['entry'] as Map<String, dynamic>),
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

const _$ItemStateEnumMap = {
  ItemState.released: 'RELEASED',
  ItemState.ongoing: 'ONGOING',
  ItemState.upcoming: 'UPCOMING',
  ItemState.unknown: 'UNKNOWN',
};
