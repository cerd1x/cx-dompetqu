// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../asset_mutation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AssetMutation _$AssetMutationFromJson(Map<String, dynamic> json) =>
    _AssetMutation(
      id: _str(json['id']),
      type: _str(json['type']),
      amount: _str(json['amount']),
      currency: _str(json['currency']),
      balanceBefore: _str(json['balanceBefore']),
      balanceAfter: _str(json['balanceAfter']),
      description: json['description'] as String?,
      createdAt: _dateOrNull(json['createdAt']),
    );

Map<String, dynamic> _$AssetMutationToJson(_AssetMutation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'amount': instance.amount,
      'currency': instance.currency,
      'balanceBefore': instance.balanceBefore,
      'balanceAfter': instance.balanceAfter,
      'description': instance.description,
      'createdAt': instance.createdAt?.toIso8601String(),
    };
