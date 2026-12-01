import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/gen_ai/core/usecase/ai_skills_use_case.dart';
import 'package:dompetqu/features/gen_ai/view/stores/ai_skills_source_provider.dart';

/// Batas komposisi: meng-inject [AiSkillsSource] ke [AiSkillsUseCase].
final aiSkillsUseCaseProvider = Provider<AiSkillsUseCase>((ref) {
  return AiSkillsUseCase(ref.watch(aiSkillsSourceProvider));
});
