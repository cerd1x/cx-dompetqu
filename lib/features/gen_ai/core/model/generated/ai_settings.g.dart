// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../ai_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AiSettings _$AiSettingsFromJson(Map<String, dynamic> json) => _AiSettings(
  provider:
      $enumDecodeNullable(_$AiModelProviderEnumMap, json['provider']) ??
      AiModelProvider.googleAi,
  apiKey: json['apiKey'] as String? ?? '',
  model: json['model'] as String? ?? kDefaultAiModel,
  baseUrl:
      json['baseUrl'] as String? ?? 'https://generativelanguage.googleapis.com',
  showAiBubble: json['showAiBubble'] as bool? ?? true,
  includeCustomHeaders: json['includeCustomHeaders'] as bool? ?? false,
  customHeaders:
      (json['customHeaders'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  useCustomModel: json['useCustomModel'] as bool? ?? false,
);

Map<String, dynamic> _$AiSettingsToJson(_AiSettings instance) =>
    <String, dynamic>{
      'provider': _$AiModelProviderEnumMap[instance.provider]!,
      'apiKey': instance.apiKey,
      'model': instance.model,
      'baseUrl': instance.baseUrl,
      'showAiBubble': instance.showAiBubble,
      'includeCustomHeaders': instance.includeCustomHeaders,
      'customHeaders': instance.customHeaders,
      'useCustomModel': instance.useCustomModel,
    };

const _$AiModelProviderEnumMap = {
  AiModelProvider.googleAi: 'googleAi',
  AiModelProvider.anthropic: 'anthropic',
  AiModelProvider.openAi: 'openAi',
  AiModelProvider.ollama: 'ollama',
  AiModelProvider.openRouter: 'openRouter',
};
