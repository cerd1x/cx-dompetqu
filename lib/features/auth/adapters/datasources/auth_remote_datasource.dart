import 'package:dompetqu/features/auth/core/model/passkey_options.dart';
import 'package:dompetqu/features/auth/core/model/auth_passkey_credential.dart';
import 'package:dompetqu/features/auth/core/model/auth_user.dart';

abstract interface class AuthRemoteDataSource {
  Future<({AuthUser user, String session, String refreshToken})> signUp({
    required String name,
    required String username,
    required String password,
  });

  Future<({AuthUser user, String session, String refreshToken})> signIn({
    required String username,
    required String password,
  });

  Future<void> signOut();
  Future<bool> checkAuthorized();
  Future<AuthUser?> me();
  Future<PasskeyOptions> passkeyAuthenticationOptions();
  Future<PasskeyOptions> passkeyRegistrationOptions();
  Future<({AuthUser user, String session, String refreshToken})> signInWithPassKey({
    required String challenge,
    required String credentialId,
    required String assertionResponse,
  });
  Future<bool> registerPasskey({
    required String challenge,
    required String attestationResponse,
    String? deviceName,
  });
  Future<List<AuthPasskeyCredential>> passkeys();
  Future<bool> deletePasskey(String credentialId);
}
