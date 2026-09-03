// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActivityEvent _$ActivityEventFromJson(Map<String, dynamic> json) =>
    ActivityEvent(
      id: json['id'] as String,
      type: $enumDecode(
        _$ActivityTypeEnumMap,
        json['type'],
        unknownValue: ActivityType.unknown,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      mediaType: $enumDecodeNullable(
        _$MediaTypeEnumMap,
        json['mediaType'],
        unknownValue: MediaType.unknown,
      ),
      title: json['title'] as String?,
      coverUrl: json['coverUrl'] as String?,
      source: $enumDecodeNullable(
        _$SourceEnumMap,
        json['source'],
        unknownValue: Source.unknown,
      ),
      externalId: json['externalId'] as String?,
      payload: json['payload'] as Map<String, dynamic>? ?? {},
    );

const _$ActivityTypeEnumMap = {
  ActivityType.added: 'ADDED',
  ActivityType.statusChange: 'STATUS_CHANGE',
  ActivityType.progress: 'PROGRESS',
  ActivityType.rated: 'RATED',
  ActivityType.reviewed: 'REVIEWED',
  ActivityType.imported: 'IMPORTED',
  ActivityType.synced: 'SYNCED',
  ActivityType.external: 'EXTERNAL',
  ActivityType.unknown: 'UNKNOWN',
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

const _$SourceEnumMap = {
  Source.igdb: 'IGDB',
  Source.tmdb: 'TMDB',
  Source.anilist: 'ANILIST',
  Source.openLibrary: 'OPEN_LIBRARY',
  Source.unknown: 'UNKNOWN',
};
