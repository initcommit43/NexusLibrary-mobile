// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entry_update.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$EntryUpdateToJson(EntryUpdate instance) =>
    <String, dynamic>{
      'status': ?_$TrackingStatusEnumMap[instance.status],
      'rating': ?instance.rating,
      'progressCurrent': ?instance.progressCurrent,
      'progressMax': ?instance.progressMax,
      'progressUnit': ?_$ProgressUnitEnumMap[instance.progressUnit],
      'startedAt': ?wireDate(instance.startedAt),
      'finishedAt': ?wireDate(instance.finishedAt),
      'favorite': ?instance.isFavourite,
      'notes': ?instance.notes,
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
