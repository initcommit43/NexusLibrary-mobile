// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'row_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RowOrder _$RowOrderFromJson(Map<String, dynamic> json) => RowOrder(
  order:
      (json['order'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$MediaTypeEnumMap, e))
          .toList() ??
      [],
  paired:
      (json['paired'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$MediaTypeEnumMap, e))
          .toList() ??
      [],
);

Map<String, dynamic> _$RowOrderToJson(RowOrder instance) => <String, dynamic>{
  'order': instance.order.map((e) => _$MediaTypeEnumMap[e]!).toList(),
  'paired': instance.paired.map((e) => _$MediaTypeEnumMap[e]!).toList(),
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
