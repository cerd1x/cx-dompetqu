import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dompetqu/features/gen_ai/core/model/ai_message.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';
import 'ai_chat_use_case_provider.dart';

part 'generated/ai_store.freezed.dart';
part 'generated/ai_store.g.dart';

/// State percakapan AI — daftar pesan + flag menunggu balasan.
@freezed
abstract class AiState with _$AiState {
  const factory AiState({
    @Default([]) List<AiMessage> messages,
    @Default(false) bool sending,
  }) = _AiState;
}

/// Store percakapan AI. Riwayat bersih ketika sheet ditutup.
@Riverpod()
class AiStore extends _$AiStore {
  final AppLogger _log = AppLogger.instance;

  @override
  AiState build() => const AiState();

  /// Kirim pertanyaan user → tampilkan balasan (atau error sebagai
  /// pesan assistant agar feedback tetap terlihat di dalam chat).
  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || state.sending) {
      _log.debug(
        'Pesan AI dilewati karena kosong atau permintaan sedang berjalan.',
        tag: 'AiStore',
      );
      return;
    }
    final history = [
      ...state.messages,
      AiMessage(role: AiRole.user, text: text, at: DateTime.now()),
    ];
    state = AiState(messages: history, sending: true);
    _log.info(
      'Memulai permintaan chat AI.',
      tag: 'AiStore',
      extras: {'historyCount': history.length - 1},
    );
    try {
      // Riwayat TANPA pesan terakhir; pesan terbaru dikirim terpisah.
      final reply = await ref
          .read(aiChatUseCaseProvider)
          .ask(message: text, history: history.sublist(0, history.length - 1));
      if (!ref.mounted) return;
      _append(reply);
      _log.info(
        'Permintaan chat AI selesai.',
        tag: 'AiStore',
        extras: {'responseLength': reply.length},
      );
    } catch (e, stackTrace) {
      _log.error(
        'Permintaan chat AI gagal.',
        tag: 'AiStore',
        error: e.runtimeType.toString(),
        stackTrace: stackTrace,
      );
      if (!ref.mounted) return;
      _append('Maaf, asisten AI gagal menjawab.\n$e');
    }
  }

  void _append(String text) {
    state = state.copyWith(
      messages: [
        ...state.messages,
        AiMessage(role: AiRole.assistant, text: text, at: DateTime.now()),
      ],
      sending: false,
    );
  }
}
