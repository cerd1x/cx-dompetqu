import 'package:dompetqu/features/gen_ai/core/model/ai_message.dart';
import 'package:dompetqu/features/gen_ai/core/model/ai_settings.dart';
import 'package:dompetqu/features/gen_ai/core/model/ai_skill.dart';
import 'package:dompetqu/features/gen_ai/core/sources/ai_chat_source.dart';
import 'package:dompetqu/features/gen_ai/core/sources/ai_settings_source.dart';
import 'package:dompetqu/features/gen_ai/core/sources/ai_skills_source.dart';
import 'package:dompetqu/features/gen_ai/core/sources/mcp_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Persona & batasan asisten AI.
const String kAiSystemInstruction = '''
Kamu adalah "DompetQu AI", asisten keuangan pribadi di aplikasi DompetQu.
Bantu pengguna untuk: memahami pengeluaran & pemasukan, budgeting, ide
hemat, dan pertanyaan umum seputar finansial pribadi.
Aturan:
- Jawab ringkas, ramah, dan praktis.
- Gunakan Bahasa Indonesia kecuali pengguna menulis dalam bahasa lain.
- Jangan mengarang data transaksi yang tidak diberikan pengguna.
- Untuk pertanyaan di luar topik finansial, jawab singkat lalu arahkan
  kembali ke topik keuangan.''';

/// Otak fitur chat AI: memuat profil/skill/MCP, memvalidasi konfigurasi,
/// merakit system prompt, lalu memanggil chat source.
class AiChatUseCase {
  const AiChatUseCase(
    this._chat,
    this._settings,
    this._skills,
    this._mcp,
  );

  final AiChatSource _chat;
  final AiSettingsSource _settings;
  final AiSkillsSource _skills;
  final McpSource _mcp;
  AppLogger get _log => AppLogger.instance;

  Future<AiSettings> _loadSettings() => _settings.load();

  Future<String> ask({
    required String message,
    required List<AiMessage> history,
  }) async {
    final settings = await _loadSettings();
    final skills = await _skills.loadAll();
    final mcpServers = await _mcp.loadAll();

    if (settings.provider != AiModelProvider.ollama &&
        settings.apiKey.isEmpty) {
      throw StateError(
        'API key ${settings.provider.label} belum diatur di Pengaturan AI.',
      );
    }

    final modelName = settings.model.isEmpty
        ? settings.provider.defaultModel
        : settings.model;
    _log.debug(
      'Menyiapkan Genkit.',
      tag: 'AiStore',
      extras: {
        'provider': settings.provider.name,
        'model': modelName,
        'historyCount': history.length,
        'skillCount': skills.length,
        'mcpServerCount': mcpServers.length,
      },
    );
    return _chat.generateReply(
      settings: settings,
      modelName: modelName,
      systemPrompt: systemPrompt(skills),
      message: message,
      history: history,
      mcpServers: mcpServers,
    );
  }

  String systemPrompt(List<AiSkill> skills) {
    if (skills.isEmpty) return kAiSystemInstruction;
    return [
      kAiSystemInstruction,
      'Instruksi skill yang ditambahkan pengguna:',
      for (final skill in skills) '## ${skill.name}\n${skill.instructions}',
    ].join('\n\n');
  }
}
