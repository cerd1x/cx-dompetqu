import 'package:dompetqu/features/auth/core/model/auth_passkey_credential.dart';
import 'package:dompetqu/features/auth/core/model/auth_user.dart';

abstract interface class PasskeyDataSource {
  Future<bool> get isSupported;
  Future<({AuthUser user, String session, String refreshToken})>
  signInWithPasskey();
  Future<void> registerPasskey({String? deviceName});
  Future<List<AuthPasskeyCredential>> passkeys();
  Future<bool> deletePasskey(String credentialId);
}
