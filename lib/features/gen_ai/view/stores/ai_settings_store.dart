import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/gen_ai/core/model/ai_settings.dart';
import 'ai_settings_use_case_provider.dart';

part 'generated/ai_settings_store.g.dart';

@Riverpod(keepAlive: true)
class AiSettingsStore extends _$AiSettingsStore {
  @override
  Future<AiSettings> build() => ref.read(aiSettingsUseCaseProvider).load();

  Future<void> setProvider(AiModelProvider provider) async {
    final updated = await ref
        .read(aiSettingsUseCaseProvider)
        .changeProvider(provider);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> reload() async {
    final updated = await ref.read(aiSettingsUseCaseProvider).load();
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> setApiKey(String value) async {
    final current = state.value ?? const AiSettings();
    final updated = await ref
        .read(aiSettingsUseCaseProvider)
        .saveApiKey(current, value);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> setModel(String value) async {
    final current = state.value ?? const AiSettings();
    final updated = await ref
        .read(aiSettingsUseCaseProvider)
        .saveModel(current, value);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> setBaseUrl(String value) async {
    final current = state.value ?? const AiSettings();
    final updated = await ref
        .read(aiSettingsUseCaseProvider)
        .saveBaseUrl(current, value);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> setCustomHeaders(Map<String, String> headers) async {
    final current = state.value ?? const AiSettings();
    final updated = await ref
        .read(aiSettingsUseCaseProvider)
        .saveCustomHeaders(current, headers);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> setIncludeCustomHeaders(bool include) async {
    final current = state.value ?? const AiSettings();
    final updated = await ref
        .read(aiSettingsUseCaseProvider)
        .saveIncludeCustomHeaders(current, include);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> setUseCustomModel(bool useCustom) async {
    final current = state.value ?? const AiSettings();
    final updated = await ref
        .read(aiSettingsUseCaseProvider)
        .saveUseCustomModel(current, useCustom);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> setAiBubbleVisibility(bool visible) async {
    final current = state.value ?? const AiSettings();
    final updated = await ref
        .read(aiSettingsUseCaseProvider)
        .saveAiBubbleVisibility(current, visible);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }
}
