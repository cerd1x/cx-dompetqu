import 'package:dompetqu/features/auth/core/model/auth_passkey_credential.dart';
import 'package:dompetqu/features/auth/core/model/auth_user.dart';
import 'package:dompetqu/features/auth/core/sources/auth_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Otak fitur auth: restore sesi, sign in/up, passkey, dan logout.
///
/// Pemetaan error -> kegagalan domain dan logging event bisnis dilakukan di
/// sini; store hanya menulis hasilnya ke state.
class AuthUseCase {
  const AuthUseCase(this._source);

  final AuthSource _source;
  AppLogger get _log => AppLogger.instance;

  /// Restore sesi saat app start: cek cookie + ambil profil user.
  Future<AuthUser?> restoreSession() async {
    try {
      final user = await _source.restoreSession();
      if (user == null) {
        _log.debug('Sesi tidak terotorisasi', tag: 'Session');
        return null;
      }
      _log.debug('Sesi direstore: ${user.username}', tag: 'Session');
      return user;
    } catch (e) {
      _log.warn('Restore sesi gagal: $e', tag: 'Session');
      rethrow;
    }
  }

  Future<AuthUser> signIn({
    required String username,
    required String password,
  }) async {
    final user = await _source.signIn(username: username, password: password);
    _log.success('Sign in: ${user.username}', tag: 'Session');
    return user;
  }

  Future<AuthUser> signUp({
    required String name,
    required String username,
    required String password,
  }) async {
    final user = await _source.signUp(
      name: name,
      username: username,
      password: password,
    );
    _log.success('Sign up: ${user.username}', tag: 'Session');
    return user;
  }

  Future<AuthUser> signInWithPasskey() async {
    final user = await _source.signInWithPasskey();
    _log.success('Passkey sign in: ${user.username}', tag: 'Session');
    return user;
  }

  Future<void> signOut() async {
    try {
      await _source.signOut();
      _log.info('Sign out server OK', tag: 'Session');
    } catch (e) {
      _log.warn('Sign out server gagal: $e', tag: 'Session');
      // tetap lanjut logout lokal walaupun server menolak
    }
  }

  Future<bool> isPasskeySupported() => _source.isPasskeySupported();

  Future<void> registerPasskey({String? deviceName}) =>
      _source.registerPasskey(deviceName: deviceName);

  Future<List<AuthPasskeyCredential>> passkeys() => _source.passkeys();

  Future<bool> deletePasskey(String credentialId) =>
      _source.deletePasskey(credentialId);
}
