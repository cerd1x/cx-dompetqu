import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/gen_ai/core/usecase/ai_chat_use_case.dart';
import 'package:dompetqu/features/gen_ai/view/stores/ai_chat_source_provider.dart';
import 'package:dompetqu/features/gen_ai/view/stores/ai_settings_source_provider.dart';
import 'package:dompetqu/features/gen_ai/view/stores/ai_skills_source_provider.dart';
import 'package:dompetqu/features/gen_ai/view/stores/mcp_source_provider.dart';

/// Batas komposisi: meng-inject source chat/settings/skills/MCP ke
/// [AiChatUseCase].
final aiChatUseCaseProvider = Provider<AiChatUseCase>((ref) {
  return AiChatUseCase(
    ref.watch(aiChatSourceProvider),
    ref.watch(aiSettingsSourceProvider),
    ref.watch(aiSkillsSourceProvider),
    ref.watch(mcpSourceProvider),
  );
});
