// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../passkey_options.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PasskeyOptions _$PasskeyOptionsFromJson(Map<String, dynamic> json) =>
    _PasskeyOptions(
      options: json['options'] as String,
      challenge: json['challenge'] as String,
    );

Map<String, dynamic> _$PasskeyOptionsToJson(_PasskeyOptions instance) =>
    <String, dynamic>{
      'options': instance.options,
      'challenge': instance.challenge,
    };
