// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$TrackRequestToJson(TrackRequest instance) =>
    <String, dynamic>{
      'source': _$SourceEnumMap[instance.source]!,
      'externalId': instance.externalId,
      'status': _$TrackingStatusEnumMap[instance.status]!,
      'rating': ?instance.rating,
      'progressCurrent': ?instance.progressCurrent,
      'progressMax': ?instance.progressMax,
      'progressUnit': ?_$ProgressUnitEnumMap[instance.progressUnit],
      'startedAt': ?wireDate(instance.startedAt),
      'finishedAt': ?wireDate(instance.finishedAt),
      'favorite': ?instance.isFavourite,
      'notes': ?instance.notes,
    };

const _$SourceEnumMap = {
  Source.igdb: 'IGDB',
  Source.tmdb: 'TMDB',
  Source.anilist: 'ANILIST',
  Source.openLibrary: 'OPEN_LIBRARY',
  Source.unknown: 'unknown',
};

const _$TrackingStatusEnumMap = {
  TrackingStatus.planning: 'PLANNING',
  TrackingStatus.inProgress: 'IN_PROGRESS',
  TrackingStatus.completed: 'COMPLETED',
  TrackingStatus.paused: 'PAUSED',
  TrackingStatus.dropped: 'DROPPED',
  TrackingStatus.unknown: 'unknown',
};

const _$ProgressUnitEnumMap = {
  ProgressUnit.episodes: 'EPISODES',
  ProgressUnit.chapters: 'CHAPTERS',
  ProgressUnit.pages: 'PAGES',
  ProgressUnit.minutes: 'MINUTES',
  ProgressUnit.unknown: 'unknown',
};
