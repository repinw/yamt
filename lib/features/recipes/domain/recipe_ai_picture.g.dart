// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_ai_picture.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipeAiPicture _$RecipeAiPictureFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['tries', 'started_at', 'url'],
    requiredKeys: const ['tries', 'started_at'],
  );
  return RecipeAiPicture(
    tries: (json['tries'] as num).toInt(),
    startedAt: const DateTimeJsonConverter().fromJson(
      json['started_at'] as DateTime,
    ),
    url: json['url'] as String?,
  );
}

Map<String, dynamic> _$RecipeAiPictureToJson(RecipeAiPicture instance) =>
    <String, dynamic>{
      'tries': instance.tries,
      'started_at': const DateTimeJsonConverter().toJson(instance.startedAt),
      'url': ?instance.url,
    };
