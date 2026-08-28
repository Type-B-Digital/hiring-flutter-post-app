// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reactions_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReactionsModel _$ReactionsModelFromJson(Map<String, dynamic> json) =>
    ReactionsModel(
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      dislikes: (json['dislikes'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ReactionsModelToJson(ReactionsModel instance) =>
    <String, dynamic>{'dislikes': instance.dislikes, 'likes': instance.likes};
