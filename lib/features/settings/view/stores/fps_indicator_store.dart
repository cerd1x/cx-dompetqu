import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'settings_use_case_provider.dart';

part 'generated/fps_indicator_store.g.dart';

/// Status tampil/sembunyi indikator FPS.
///
/// Dipersist lewat [SettingsSource] (key `show_fps`).
@Riverpod(keepAlive: true)
class FpsIndicatorStore extends _$FpsIndicatorStore {
  @override
  Future<bool> build() => ref.read(settingsUseCaseProvider).loadFpsVisible();

  /// Alias agar pemanggil lama (`setVisible`) tetap berfungsi.
  Future<void> setVisible(bool value) => toggle(value);

  Future<void> toggle(bool value) async {
    final next = await ref
        .read(settingsUseCaseProvider)
        .saveFpsVisible(value);
    if (!ref.mounted) return;
    state = AsyncData(next);
  }
}
