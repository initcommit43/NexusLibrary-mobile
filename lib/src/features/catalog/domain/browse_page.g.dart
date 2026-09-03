// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'browse_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrowsePage _$BrowsePageFromJson(Map<String, dynamic> json) => BrowsePage(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => SearchResult.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SearchResult>[],
  hasMore: json['hasMore'] as bool? ?? false,
);
