import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/gen_ai/core/usecase/ai_settings_use_case.dart';
import 'package:dompetqu/features/gen_ai/view/stores/ai_settings_source_provider.dart';

/// Batas komposisi: meng-inject [AiSettingsSource] ke [AiSettingsUseCase].
final aiSettingsUseCaseProvider = Provider<AiSettingsUseCase>((ref) {
  return AiSettingsUseCase(ref.watch(aiSettingsSourceProvider));
});
