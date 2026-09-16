// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'studio_works.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StudioWorks _$StudioWorksFromJson(Map<String, dynamic> json) => StudioWorks(
  name: json['name'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => SearchResult.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  hasMore: json['hasMore'] as bool? ?? false,
);
