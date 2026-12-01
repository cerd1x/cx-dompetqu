import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/infra/logger/app_logger.dart';
import 'package:dompetqu/features/auth/core/model/auth_user.dart';
import 'package:dompetqu/features/auth/core/model/auth_failure.dart';
import 'auth_providers.dart';

part 'generated/session_store.g.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class SessionState {
  const SessionState({
    this.status = AuthStatus.unknown,
    this.user,
    this.error,
    this.busy = false,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? error;
  final bool busy;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  SessionState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? error,
    bool? busy,
  }) => SessionState(
    status: status ?? this.status,
    user: user ?? this.user,
    error: error ?? this.error,
    busy: busy ?? this.busy,
  );
}

/// State session global — padanan session/`userStore` di web.
@Riverpod(keepAlive: true)
class SessionStore extends _$SessionStore {
  AppLogger get _log => AppLogger.instance;

  @override
  SessionState build() {
    restore();
    return const SessionState();
  }

  /// Restore session saat app start: cek cookie + ambil profil user.
  Future<void> restore() async {
    state = const SessionState(status: AuthStatus.unknown);
    try {
      final user = await ref.read(authUseCaseProvider).restoreSession();
      // Container bisa di-dispose saat request restore masih berjalan (hot
      // restart atau test yang menutup `ProviderContainer`). Menulis `state`
      // setelah itu hanya melempar `UnmountedRefException`.
      if (!ref.mounted) return;
      if (user == null) {
        state = const SessionState(status: AuthStatus.unauthenticated);
        return;
      }
      state = SessionState(status: AuthStatus.authenticated, user: user);
    } on AuthFailure catch (e) {
      if (!ref.mounted) return;
      state = SessionState(
        status: AuthStatus.unauthenticated,
        error: e.message,
      );
    } catch (e) {
      if (!ref.mounted) return;
      _log.error('Restore sesi error tak terduga', tag: 'Session', error: e);
      state = const SessionState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    state = state.copyWith(busy: true, error: null);
    try {
      final user = await ref
          .read(authUseCaseProvider)
          .signIn(username: username, password: password);
      if (!ref.mounted) return true;
      state = SessionState(status: AuthStatus.authenticated, user: user);
      return true;
    } on AuthFailure catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: e.message);
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String username,
    required String password,
  }) async {
    state = state.copyWith(busy: true, error: null);
    try {
      final user = await ref
          .read(authUseCaseProvider)
          .signUp(name: name, username: username, password: password);
      if (!ref.mounted) return true;
      state = SessionState(status: AuthStatus.authenticated, user: user);
      return true;
    } on AuthFailure catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: e.message);
      return false;
    }
  }

  Future<bool> signInWithPasskey() async {
    state = state.copyWith(busy: true, error: null);
    try {
      final user = await ref.read(authUseCaseProvider).signInWithPasskey();
      if (!ref.mounted) return true;
      state = SessionState(status: AuthStatus.authenticated, user: user);
      return true;
    } on AuthFailure catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: e.message);
      return false;
    } catch (e) {
      if (!ref.mounted) return false;
      _log.error('Passkey sign in error tak terduga', tag: 'Session', error: e);
      state = state.copyWith(
        busy: false,
        error: 'Passkey authentication failed',
      );
      return false;
    }
  }

  Future<void> signOut() async {
    await ref.read(authUseCaseProvider).signOut();
    if (!ref.mounted) return;
    state = const SessionState(status: AuthStatus.unauthenticated);
  }

  void clearError() => state = state.copyWith(error: null);
}
