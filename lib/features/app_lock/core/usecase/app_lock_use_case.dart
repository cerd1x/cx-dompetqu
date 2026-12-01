import 'package:dompetqu/features/app_lock/core/model/app_lock_state.dart';
import 'package:dompetqu/features/app_lock/core/sources/app_lock_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Hasil percobaan membuka kunci beserta state baru yang harus ditulis store.
class AppLockUnlockResult {
  const AppLockUnlockResult({
    required this.unlocked,
    required this.state,
    required this.lockoutStarted,
  });

  /// `true` bila kredensial benar (atau biometrik berhasil).
  final bool unlocked;

  /// State terkini setelah percobaan (termasuk penghitung gagal/lockout).
  final AppLockState state;

  /// `true` bila percobaan gagal ini memicu periode lockout baru — store perlu
  /// memulai timer reset.
  final bool lockoutStarted;
}

/// Otak fitur app lock: ambang percobaan, aturan lockout, verifikasi kredensial,
/// dan orkestrasi setup/enable/disable.
class AppLockUseCase {
  const AppLockUseCase(this._source);

  final AppLockSource _source;
  AppLogger get _log => AppLogger.instance;

  /// Ambang percobaan gagal sebelum lockout — padanan perilaku web.
  static const int maxFailedAttempts = 5;

  /// Lama periode lockout setelah melewati [maxFailedAttempts].
  static const Duration lockoutDuration = Duration(minutes: 1);

  Future<AppLockState> load() async {
    try {
      await _source.ensureUsable();
      final enabled = await _source.isEnabled();
      final credential = await _source.getCredential();
      final biometricEnabled = await _source.isBiometricEnabled();
      _log.success(
        'App lock dimuat (enabled: $enabled, biometric: $biometricEnabled)',
        tag: 'AppLockStore',
      );
      return AppLockState(
        isEnabled: enabled,
        credential: credential,
        biometricEnabled: biometricEnabled,
        locked: enabled,
      );
    } catch (e) {
      _log.error('Gagal memuat app lock', tag: 'AppLockStore', error: e);
      rethrow;
    }
  }

  Future<AppLockState> setupPin(
    String pin, {
    bool biometricEnabled = false,
  }) async {
    try {
      await _source.savePin(pin);
      await _source.setBiometricEnabled(biometricEnabled);
      await _source.setEnabled(true);
    } catch (e) {
      _log.error('Gagal setup PIN', tag: 'AppLockStore', error: e);
      rethrow;
    }
    _log.success('PIN berhasil disimpan', tag: 'AppLockStore');
    return AppLockState(
      isEnabled: true,
      credential: LockCredential.pin,
      biometricEnabled: biometricEnabled,
      locked: false,
    );
  }

  Future<AppLockState> setupPattern(
    List<int> pattern, {
    bool biometricEnabled = false,
  }) async {
    try {
      await _source.savePattern(pattern);
      await _source.setBiometricEnabled(biometricEnabled);
      await _source.setEnabled(true);
    } catch (e) {
      _log.error('Gagal setup pola', tag: 'AppLockStore', error: e);
      rethrow;
    }
    _log.success('Pola berhasil disimpan', tag: 'AppLockStore');
    return AppLockState(
      isEnabled: true,
      credential: LockCredential.pattern,
      biometricEnabled: biometricEnabled,
      locked: false,
    );
  }

  Future<AppLockState> enableBiometric(AppLockState current) async {
    if (!current.isEnabled) return current;
    try {
      await _source.setBiometricEnabled(true);
    } catch (e) {
      _log.error('Gagal aktifkan biometrik', tag: 'AppLockStore', error: e);
      rethrow;
    }
    return current.copyWith(biometricEnabled: true);
  }

  Future<AppLockState> disableBiometric(AppLockState current) async {
    try {
      await _source.setBiometricEnabled(false);
    } catch (e) {
      _log.error('Gagal matikan biometrik', tag: 'AppLockStore', error: e);
      rethrow;
    }
    return current.copyWith(biometricEnabled: false);
  }

  Future<AppLockState> disableLock() async {
    try {
      await _source.clearAll();
    } catch (e) {
      _log.error('Gagal nonaktifkan lock', tag: 'AppLockStore', error: e);
      rethrow;
    }
    _log.warn('App lock dinonaktifkan', tag: 'AppLockStore');
    return const AppLockState();
  }

  Future<AppLockUnlockResult> unlockWithPin(
    String pin,
    AppLockState current,
  ) async {
    if (current.isLockedOut) {
      return AppLockUnlockResult(
        unlocked: false,
        state: current,
        lockoutStarted: false,
      );
    }
    final ok = await _source.verifyPin(pin);
    return _applyCredentialResult(ok, current, logMessage: 'PIN salah');
  }

  Future<AppLockUnlockResult> unlockWithPattern(
    List<int> pattern,
    AppLockState current,
  ) async {
    if (current.isLockedOut) {
      return AppLockUnlockResult(
        unlocked: false,
        state: current,
        lockoutStarted: false,
      );
    }
    final ok = await _source.verifyPattern(pattern);
    return _applyCredentialResult(ok, current, logMessage: 'Pola salah');
  }

  Future<AppLockUnlockResult> unlockWithBiometric(AppLockState current) async {
    if (current.isLockedOut) {
      return AppLockUnlockResult(
        unlocked: false,
        state: current,
        lockoutStarted: false,
      );
    }
    final ok = await _source.authenticateBiometric();
    if (!ok) {
      _log.warn('Biometrik gagal', tag: 'AppLockStore');
      return AppLockUnlockResult(
        unlocked: false,
        state: current,
        lockoutStarted: false,
      );
    }
    _log.success('Biometrik berhasil', tag: 'AppLockStore');
    return AppLockUnlockResult(
      unlocked: true,
      state: _resetAttempts(current).copyWith(locked: false),
      lockoutStarted: false,
    );
  }

  /// Menyelesaikan unlock tanpa memunculkan prompt autentikasi lagi.
  AppLockState completeUnlock(AppLockState current) {
    if (current.isLockedOut) return current;
    return _resetAttempts(current).copyWith(locked: false);
  }

  AppLockState lock(AppLockState current) {
    if (!current.isEnabled) return current;
    return current.copyWith(locked: true);
  }

  /// Mereset penghitung percobaan & lockout tanpa mengubah status kunci —
  /// dipakai timer saat periode lockout berakhir.
  AppLockState resetAttempts(AppLockState current) => _resetAttempts(current);

  AppLockUnlockResult _applyCredentialResult(
    bool ok,
    AppLockState current, {
    required String logMessage,
  }) {
    if (ok) {
      return AppLockUnlockResult(
        unlocked: true,
        state: _resetAttempts(current).copyWith(locked: false),
        lockoutStarted: false,
      );
    }
    _log.warn(logMessage, tag: 'AppLockStore');
    final attempts = current.failedAttempts + 1;
    if (attempts >= maxFailedAttempts) {
      final lockoutUntil = DateTime.now().add(lockoutDuration);
      return AppLockUnlockResult(
        unlocked: false,
        state: current.copyWith(
          failedAttempts: attempts,
          lockoutUntil: lockoutUntil,
        ),
        lockoutStarted: true,
      );
    }
    return AppLockUnlockResult(
      unlocked: false,
      state: current.copyWith(failedAttempts: attempts),
      lockoutStarted: false,
    );
  }

  AppLockState _resetAttempts(AppLockState current) =>
      current.copyWith(failedAttempts: 0, clearLockout: true);
}
