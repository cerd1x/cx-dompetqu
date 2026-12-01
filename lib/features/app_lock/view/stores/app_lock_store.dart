import 'dart:async';

import 'package:dompetqu/features/app_lock/core/model/app_lock_state.dart';
import 'package:dompetqu/features/app_lock/core/usecase/app_lock_use_case.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app_lock_use_case_provider.dart';

part 'generated/app_lock_store.g.dart';

/// Store untuk state app lock — hanya memanggil usecase lalu menulis state.
@Riverpod(keepAlive: true)
class AppLockStore extends _$AppLockStore {
  Timer? _lockoutTimer;

  @override
  Future<AppLockState> build() async {
    ref.onDispose(() => _lockoutTimer?.cancel());
    return ref.read(appLockUseCaseProvider).load();
  }

  /// Menyimpan PIN sebagai kredensial utama (opsional ditambah biometrik).
  Future<void> setupPin(String pin, {bool biometricEnabled = false}) async {
    final next = await ref
        .read(appLockUseCaseProvider)
        .setupPin(pin, biometricEnabled: biometricEnabled);
    state = AsyncValue.data(next);
  }

  /// Menyimpan pola sebagai kredensial utama (opsional ditambah biometrik).
  Future<void> setupPattern(
    List<int> pattern, {
    bool biometricEnabled = false,
  }) async {
    final next = await ref
        .read(appLockUseCaseProvider)
        .setupPattern(pattern, biometricEnabled: biometricEnabled);
    state = AsyncValue.data(next);
  }

  /// Mengaktifkan biometrik sebagai opsi buka cepat di atas kredensial.
  Future<void> enableBiometric() async {
    final current = state.value;
    if (current == null) return;
    final next = await ref
        .read(appLockUseCaseProvider)
        .enableBiometric(current);
    state = AsyncValue.data(next);
  }

  /// Menonaktifkan opsi biometrik (kredensial PIN/pola tetap aktif).
  Future<void> disableBiometric() async {
    final current = state.value;
    if (current == null) return;
    final next = await ref
        .read(appLockUseCaseProvider)
        .disableBiometric(current);
    state = AsyncValue.data(next);
  }

  Future<void> disableLock() async {
    final next = await ref.read(appLockUseCaseProvider).disableLock();
    state = AsyncValue.data(next);
  }

  Future<bool> unlockWithPin(String pin) async {
    final current = state.value;
    if (current == null) return false;
    final result = await ref
        .read(appLockUseCaseProvider)
        .unlockWithPin(pin, current);
    state = AsyncValue.data(result.state);
    if (result.lockoutStarted) _startLockoutTimer();
    return result.unlocked;
  }

  Future<bool> unlockWithPattern(List<int> pattern) async {
    final current = state.value;
    if (current == null) return false;
    final result = await ref
        .read(appLockUseCaseProvider)
        .unlockWithPattern(pattern, current);
    state = AsyncValue.data(result.state);
    if (result.lockoutStarted) _startLockoutTimer();
    return result.unlocked;
  }

  /// Autentikasi biometrik penuh (memunculkan prompt OS) lalu membuka kunci.
  Future<bool> unlockWithBiometric() async {
    final current = state.value;
    if (current == null) return false;
    final result = await ref
        .read(appLockUseCaseProvider)
        .unlockWithBiometric(current);
    state = AsyncValue.data(result.state);
    return result.unlocked;
  }

  /// Menyelesaikan unlock tanpa memunculkan prompt autentikasi lagi.
  void completeUnlock() {
    final current = state.value;
    if (current == null) return;
    state = AsyncValue.data(ref.read(appLockUseCaseProvider).completeUnlock(current));
  }

  Future<void> lock() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncValue.data(ref.read(appLockUseCaseProvider).lock(current));
  }

  void _startLockoutTimer() {
    _lockoutTimer?.cancel();
    final current = state.value;
    if (current == null) return;
    _lockoutTimer = Timer(AppLockUseCase.lockoutDuration, () {
      final now = state.value;
      if (now == null) return;
      state = AsyncValue.data(
        ref.read(appLockUseCaseProvider).resetAttempts(now),
      );
    });
  }
}
