import 'package:dompetqu/features/gen_ai/core/model/ai_message.dart';
import 'package:dompetqu/features/gen_ai/core/model/ai_settings.dart';
import 'package:dompetqu/features/gen_ai/core/model/mcp_server.dart';

abstract interface class AiChatSource {
  Future<String> generateReply({
    required AiSettings settings,
    required String modelName,
    required String systemPrompt,
    required String message,
    required List<AiMessage> history,
    required List<McpServer> mcpServers,
  });
}
