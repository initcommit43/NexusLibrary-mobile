// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracked_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrackedItem _$TrackedItemFromJson(Map<String, dynamic> json) => TrackedItem(
  id: (json['id'] as num).toInt(),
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
  status: $enumDecode(
    _$TrackingStatusEnumMap,
    json['status'],
    unknownValue: TrackingStatus.unknown,
  ),
  isFavourite: json['favorite'] as bool,
  coverUrl: json['coverUrl'] as String?,
  releaseDate: json['releaseDate'] == null
      ? null
      : DateTime.parse(json['releaseDate'] as String),
  metadata: json['metadata'] as Map<String, dynamic>? ?? {},
  rating: (json['rating'] as num?)?.toInt(),
  progressCurrent: (json['progressCurrent'] as num?)?.toInt(),
  progressMax: (json['progressMax'] as num?)?.toInt(),
  progressUnit: $enumDecodeNullable(
    _$ProgressUnitEnumMap,
    json['progressUnit'],
    unknownValue: ProgressUnit.unknown,
  ),
  progressExtra: json['progressExtra'] as Map<String, dynamic>? ?? {},
  startedAt: json['startedAt'] == null
      ? null
      : DateTime.parse(json['startedAt'] as String),
  finishedAt: json['finishedAt'] == null
      ? null
      : DateTime.parse(json['finishedAt'] as String),
  favouriteRank: (json['favoriteRank'] as num?)?.toInt(),
  importedFrom: $enumDecodeNullable(
    _$ImportProviderEnumMap,
    json['importedFrom'],
    unknownValue: ImportProvider.unknown,
  ),
  notes: json['notes'] as String?,
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
  lastActivityAt: json['lastActivityAt'] == null
      ? null
      : DateTime.parse(json['lastActivityAt'] as String),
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

const _$TrackingStatusEnumMap = {
  TrackingStatus.planning: 'PLANNING',
  TrackingStatus.inProgress: 'IN_PROGRESS',
  TrackingStatus.completed: 'COMPLETED',
  TrackingStatus.paused: 'PAUSED',
  TrackingStatus.dropped: 'DROPPED',
  TrackingStatus.unknown: 'UNKNOWN',
};

const _$ProgressUnitEnumMap = {
  ProgressUnit.episodes: 'EPISODES',
  ProgressUnit.chapters: 'CHAPTERS',
  ProgressUnit.pages: 'PAGES',
  ProgressUnit.minutes: 'MINUTES',
  ProgressUnit.unknown: 'UNKNOWN',
};

const _$ImportProviderEnumMap = {
  ImportProvider.steam: 'STEAM',
  ImportProvider.anilist: 'ANILIST',
  ImportProvider.myAnimeList: 'MAL',
  ImportProvider.simkl: 'SIMKL',
  ImportProvider.goodreads: 'GOODREADS',
  ImportProvider.unknown: 'UNKNOWN',
};
