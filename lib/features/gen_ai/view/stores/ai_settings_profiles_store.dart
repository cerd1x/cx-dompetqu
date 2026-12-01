import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/gen_ai/core/model/ai_settings.dart';
import 'package:dompetqu/features/gen_ai/core/model/ai_settings_profile_collection.dart';
import 'ai_settings_store.dart';
import 'ai_settings_use_case_provider.dart';

part 'generated/ai_settings_profiles_store.g.dart';

@Riverpod(keepAlive: true)
class AiSettingsProfilesStore extends _$AiSettingsProfilesStore {
  @override
  Future<AiSettingsProfileCollection> build() =>
      ref.read(aiSettingsUseCaseProvider).loadProfiles();

  Future<void> createProfile(String name, AiSettings settings) async {
    final collection = await ref
        .read(aiSettingsUseCaseProvider)
        .createProfile(name, settings);
    if (!ref.mounted) return;
    await ref.read(aiSettingsStoreProvider.notifier).reload();
    if (!ref.mounted) return;
    state = AsyncValue.data(collection);
  }

  Future<void> activateProfile(String profileId) async {
    final collection = await ref
        .read(aiSettingsUseCaseProvider)
        .activateProfile(profileId);
    if (!ref.mounted) return;
    await ref.read(aiSettingsStoreProvider.notifier).reload();
    if (!ref.mounted) return;
    state = AsyncValue.data(collection);
  }

  Future<void> updateProfile(String profileId, AiSettings settings) async {
    final collection = await ref
        .read(aiSettingsUseCaseProvider)
        .updateProfile(profileId, settings);
    if (!ref.mounted) return;
    await ref.read(aiSettingsStoreProvider.notifier).reload();
    if (!ref.mounted) return;
    state = AsyncValue.data(collection);
  }

  Future<void> deleteProfile(String profileId) async {
    final collection = await ref
        .read(aiSettingsUseCaseProvider)
        .deleteProfile(profileId);
    if (!ref.mounted) return;
    state = AsyncValue.data(collection);
  }
}
