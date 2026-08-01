// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'portfolio_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PortfolioItemImpl _$$PortfolioItemImplFromJson(Map<String, dynamic> json) =>
    _$PortfolioItemImpl(
      id: json['id'] as String,
      providerId: json['provider_id'] as String,
      imageUrl: json['image_url'] as String,
      collectionId: json['collection_id'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$PortfolioItemImplToJson(_$PortfolioItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'provider_id': instance.providerId,
      'image_url': instance.imageUrl,
      'collection_id': instance.collectionId,
      'title': instance.title,
      'description': instance.description,
      'sort_order': instance.sortOrder,
      'created_at': instance.createdAt?.toIso8601String(),
    };
