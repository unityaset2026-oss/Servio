// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'portfolio_collection.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PortfolioCollectionImpl _$$PortfolioCollectionImplFromJson(
  Map<String, dynamic> json,
) => _$PortfolioCollectionImpl(
  id: json['id'] as String,
  providerId: json['provider_id'] as String,
  title: json['title'] as String,
  description: json['description'] as String?,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$PortfolioCollectionImplToJson(
  _$PortfolioCollectionImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'provider_id': instance.providerId,
  'title': instance.title,
  'description': instance.description,
  'sort_order': instance.sortOrder,
  'created_at': instance.createdAt?.toIso8601String(),
};
