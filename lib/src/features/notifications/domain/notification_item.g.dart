// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationItem _$NotificationItemFromJson(Map<String, dynamic> json) =>
    NotificationItem(
      id: (json['id'] as num).toInt(),
      type: $enumDecode(
        _$NotificationTypeEnumMap,
        json['type'],
        unknownValue: NotificationType.unknown,
      ),
      mediaType: $enumDecode(
        _$MediaTypeEnumMap,
        json['mediaType'],
        unknownValue: MediaType.unknown,
      ),
      title: json['title'] as String,
      source: $enumDecode(
        _$SourceEnumMap,
        json['source'],
        unknownValue: Source.unknown,
      ),
      externalId: json['externalId'] as String,
      isRead: json['read'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      coverUrl: json['coverUrl'] as String?,
      payload: json['payload'] as Map<String, dynamic>? ?? {},
    );

const _$NotificationTypeEnumMap = {
  NotificationType.episodeAired: 'EPISODE_AIRED',
  NotificationType.titleAdded: 'TITLE_ADDED',
  NotificationType.unknown: 'UNKNOWN',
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
