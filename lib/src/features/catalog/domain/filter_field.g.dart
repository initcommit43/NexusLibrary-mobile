// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_field.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FilterOption _$FilterOptionFromJson(Map<String, dynamic> json) => FilterOption(
  value: json['value'] as String,
  label: json['label'] as String,
);

FilterField _$FilterFieldFromJson(Map<String, dynamic> json) => FilterField(
  id: json['id'] as String,
  label: json['label'] as String,
  kind: $enumDecode(
    _$FilterKindEnumMap,
    json['kind'],
    unknownValue: FilterKind.unknown,
  ),
  options:
      (json['options'] as List<dynamic>?)
          ?.map((e) => FilterOption.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

const _$FilterKindEnumMap = {
  FilterKind.text: 'TEXT',
  FilterKind.select: 'SELECT',
  FilterKind.multi: 'MULTI',
  FilterKind.unknown: 'UNKNOWN',
};
