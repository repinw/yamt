// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeedbackReport _$FeedbackReportFromJson(Map<String, dynamic> json) =>
    _FeedbackReport(
      id: json['id'] as String,
      text: json['text'] as String,
      pictures: (json['pictures'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      createdAt: const DateTimeJsonConverter().fromJson(
        json['created_at'] as DateTime,
      ),
      status: $enumDecode(_$FeedbackStatusEnumMap, json['status']),
      answer: json['answer'] as String?,
      fixedVersion: json['fixed_version'] as String?,
      newsAt: _$JsonConverterFromJson<DateTime, DateTime>(
        json['news_at'],
        const DateTimeJsonConverter().fromJson,
      ),
    );

Map<String, dynamic> _$FeedbackReportToJson(_FeedbackReport instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'pictures': instance.pictures,
      'created_at': const DateTimeJsonConverter().toJson(instance.createdAt),
      'status': _$FeedbackStatusEnumMap[instance.status]!,
      'answer': instance.answer,
      'fixed_version': instance.fixedVersion,
      'news_at': _$JsonConverterToJson<DateTime, DateTime>(
        instance.newsAt,
        const DateTimeJsonConverter().toJson,
      ),
    };

const _$FeedbackStatusEnumMap = {
  FeedbackStatus.sent: 'new',
  FeedbackStatus.read: 'read',
  FeedbackStatus.fixed: 'fixed',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
