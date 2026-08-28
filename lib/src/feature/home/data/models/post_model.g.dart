// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostModel _$PostModelFromJson(Map<String, dynamic> json) => PostModel(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String?,
  body: json['body'] as String?,
  userId: (json['userId'] as num).toInt(),
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  reactions: json['reactions'] == null
      ? null
      : ReactionsModel.fromJson(json['reactions'] as Map<String, dynamic>),
  views: (json['views'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PostModelToJson(PostModel instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'body': instance.body,
  'userId': instance.userId,
  'views': instance.views,
  'tags': instance.tags,
  'reactions': instance.reactions,
};
