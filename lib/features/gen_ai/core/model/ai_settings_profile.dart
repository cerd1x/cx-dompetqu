import 'package:freezed_annotation/freezed_annotation.dart';

import 'ai_settings.dart';

part 'generated/ai_settings_profile.freezed.dart';

/// Satu profil pengaturan AI (named profile dari `AiSettings`).
@freezed
abstract class AiSettingsProfile with _$AiSettingsProfile {
  const factory AiSettingsProfile({
    required String id,
    required String name,
    required AiModelProvider provider,
    required String apiKey,
    required String model,
    required String baseUrl,
    required bool includeCustomHeaders,
    required Map<String, String> customHeaders,
    required bool useCustomModel,
  }) = _AiSettingsProfile;

  const AiSettingsProfile._();

  factory AiSettingsProfile.fromJson(Map<String, dynamic> json) {
    final providerName = json['provider'];
    final providers = AiModelProvider.values.where(
      (value) => value.name == providerName,
    );
    if (providerName is! String || providers.isEmpty) {
      throw const FormatException('Provider profil AI tidak valid.');
    }

    final headers = json['customHeaders'];
    if (headers is! Map<String, dynamic>) {
      throw const FormatException('Custom headers profil AI tidak valid.');
    }
    final normalizedHeaders = <String, String>{};
    for (final entry in headers.entries) {
      if (entry.key.trim().isEmpty || entry.value is! String) {
        throw const FormatException('Custom headers profil AI tidak valid.');
      }
      normalizedHeaders[entry.key] = entry.value as String;
    }

    final id = json['id'];
    final name = json['name'];
    final apiKey = json['apiKey'];
    final model = json['model'];
    final baseUrl = json['baseUrl'];
    final includeCustomHeaders = json['includeCustomHeaders'];
    final useCustomModel = json['useCustomModel'];
    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        apiKey is! String ||
        model is! String ||
        baseUrl is! String ||
        includeCustomHeaders is! bool ||
        useCustomModel is! bool) {
      throw const FormatException('Data profil AI tidak valid.');
    }

    return AiSettingsProfile(
      id: id,
      name: name,
      provider: providers.first,
      apiKey: apiKey,
      model: model,
      baseUrl: baseUrl,
      includeCustomHeaders: includeCustomHeaders,
      customHeaders: normalizedHeaders,
      useCustomModel: useCustomModel,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'provider': provider.name,
    'apiKey': apiKey,
    'model': model,
    'baseUrl': baseUrl,
    'includeCustomHeaders': includeCustomHeaders,
    'customHeaders': customHeaders,
    'useCustomModel': useCustomModel,
  };

  factory AiSettingsProfile.fromSettings({
    required String id,
    required String name,
    required AiSettings settings,
  }) {
    return AiSettingsProfile(
      id: id,
      name: name,
      provider: settings.provider,
      apiKey: settings.apiKey,
      model: settings.model,
      baseUrl: settings.baseUrl,
      includeCustomHeaders: settings.includeCustomHeaders,
      customHeaders: settings.customHeaders,
      useCustomModel: settings.useCustomModel,
    );
  }

  AiSettings toSettings({required bool showAiBubble}) => AiSettings(
    provider: provider,
    apiKey: apiKey,
    model: model,
    baseUrl: baseUrl,
    showAiBubble: showAiBubble,
    includeCustomHeaders: includeCustomHeaders,
    customHeaders: customHeaders,
    useCustomModel: useCustomModel,
  );

  AiSettingsProfile withSettings(AiSettings settings) =>
      AiSettingsProfile.fromSettings(id: id, name: name, settings: settings);
}
