import 'package:dompetqu/features/admin_pannel/core/model/disabled_operation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'killswitch_use_case_provider.dart';

part 'generated/killswitch_store.freezed.dart';
part 'generated/killswitch_store.g.dart';

typedef KillswitchEntry = DisabledOperation;

/// State layar kill switch — daftar operation yang dimatikan beserta status
/// loading/mutating dan pesan error.
@freezed
abstract class KillswitchState with _$KillswitchState {
  const factory KillswitchState({
    /// Daftar operation yang sedang dimatikan.
    @Default([]) List<DisabledOperation> entries,

    /// `true` saat memuat daftar (pertama kali / refresh).
    @Default(true) bool loading,

    /// `true` saat operasi disable/enable sedang berjalan.
    @Default(false) bool mutating,

    /// Pesan error terakhir (untuk ditampilkan di UI).
    String? error,
  }) = _KillswitchState;
}

/// Kontrol kill switch: memuat daftar, mematikan, dan menghidupkan operation
/// GraphQL melalui endpoint REST `{baseUrl}/admin/killswitch`.
@Riverpod(keepAlive: true)
class KillswitchStore extends _$KillswitchStore {
  @override
  KillswitchState build() {
    Future.microtask(load);
    return const KillswitchState();
  }

  Future<void>? _inFlight;

  /// Muat daftar operation yang dimatikan. Panggilan beruntun di-dedupe.
  Future<void> load() {
    final pending = _inFlight;
    if (pending != null) return pending;
    state = state.copyWith(loading: true, error: null);
    final future = _fetch();
    _inFlight = future;
    future.whenComplete(() {
      if (_inFlight == future) _inFlight = null;
    });
    return future;
  }

  Future<void> _fetch() async {
    final result = await ref.read(killswitchUseCaseProvider).load();
    if (!ref.mounted) return;
    state = state.copyWith(
      entries: result.entries,
      loading: false,
      error: result.error,
    );
  }

  /// Matikan [operation]. Mengembalikan `true` bila sukses.
  Future<bool> disable(String operation, {String? reason}) async {
    state = state.copyWith(mutating: true, error: null);
    final result = await ref
        .read(killswitchUseCaseProvider)
        .disable(operation, reason: reason);
    if (!ref.mounted) return result.ok;
    state = state.copyWith(
      mutating: false,
      error: result.error,
      entries: result.ok ? result.entries : state.entries,
    );
    return result.ok;
  }

  /// Nyalakan kembali [operation]. Mengembalikan `true` bila sukses.
  Future<bool> enable(String operation) async {
    state = state.copyWith(mutating: true, error: null);
    final result = await ref
        .read(killswitchUseCaseProvider)
        .enable(operation);
    if (!ref.mounted) return result.ok;
    state = state.copyWith(
      mutating: false,
      error: result.error,
      entries: result.ok ? result.entries : state.entries,
    );
    return result.ok;
  }

  /// Ambil token admin aktif (untuk indikator di UI).
  bool get hasToken => ref.read(killswitchUseCaseProvider).hasToken;
}
