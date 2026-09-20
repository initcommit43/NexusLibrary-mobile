// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agreement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AgreementDocument _$AgreementDocumentFromJson(Map<String, dynamic> json) =>
    AgreementDocument(
      document: $enumDecode(_$AgreementEnumMap, json['document']),
      version: json['version'] as String,
      url: json['url'] as String,
    );

const _$AgreementEnumMap = {
  Agreement.terms: 'TERMS',
  Agreement.privacy: 'PRIVACY',
  Agreement.eula: 'EULA',
  Agreement.cookies: 'COOKIES',
};

Map<String, dynamic> _$AcceptedAgreementToJson(AcceptedAgreement instance) =>
    <String, dynamic>{
      'document': _$AgreementEnumMap[instance.document]!,
      'version': instance.version,
    };

AgreementText _$AgreementTextFromJson(Map<String, dynamic> json) =>
    AgreementText(
      document: $enumDecode(_$AgreementEnumMap, json['document']),
      version: json['version'] as String,
      title: json['title'] as String,
      updated: json['updated'] as String,
      markdown: json['markdown'] as String,
    );
