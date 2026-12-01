// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../auth_passkey_credential.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthPasskeyCredential _$AuthPasskeyCredentialFromJson(
  Map<String, dynamic> json,
) => _AuthPasskeyCredential(
  id: json['id'] as String,
  deviceName: json['deviceName'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$AuthPasskeyCredentialToJson(
  _AuthPasskeyCredential instance,
) => <String, dynamic>{
  'id': instance.id,
  'deviceName': instance.deviceName,
  'createdAt': instance.createdAt?.toIso8601String(),
};
