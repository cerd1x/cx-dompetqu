import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/settings/core/usecase/settings_use_case.dart';
import 'package:dompetqu/features/settings/view/stores/settings_source_provider.dart';

/// Batas komposisi: meng-inject [SettingsSource] ke [SettingsUseCase].
final settingsUseCaseProvider = Provider<SettingsUseCase>((ref) {
  return SettingsUseCase(ref.watch(settingsSourceProvider));
});
