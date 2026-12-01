import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/settings/core/model/app_settings.dart';
import 'settings_use_case_provider.dart';

part 'generated/settings_store.g.dart';

/// Pengaturan lokal (dark mode dan mata uang). Default dark mode `true`.
@Riverpod(keepAlive: true)
class SettingsStore extends _$SettingsStore {
  @override
  Future<AppSettings> build() => ref.watch(settingsUseCaseProvider).load();

  Future<void> setDarkMode(bool value) async {
    final current = state.value ?? const AppSettings();
    final next = await ref
        .read(settingsUseCaseProvider)
        .saveDarkMode(current, value);
    if (!ref.mounted) return;
    state = AsyncValue.data(next);
  }

  Future<void> setCurrency(String code) async {
    final current = state.value ?? const AppSettings();
    final next = await ref
        .read(settingsUseCaseProvider)
        .saveCurrency(current, code);
    if (!ref.mounted) return;
    state = AsyncValue.data(next);
  }
}
