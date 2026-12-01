import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/infra/network/cookie_aware_client.dart';
import 'package:dompetqu/features/auth/adapters/datasources/auth_session_local_datasource.dart';
import 'package:dompetqu/features/auth/adapters/datasources/auth_remote_source.dart';
import 'package:dompetqu/features/auth/adapters/datasources/passkey_service.dart';
import 'package:dompetqu/features/auth/adapters/datasources/auth_source_impl.dart';
import 'package:dompetqu/features/auth/core/sources/auth_source.dart';
import 'package:dompetqu/features/auth/core/usecase/auth_use_case.dart';

final authSourceProvider = Provider<AuthSource>((ref) {
  return AuthSourceImpl(
    ref.watch(authRemoteSourceProvider),
    ref.watch(passkeyServiceProvider),
    CookieAuthSessionLocalDataSource(ref.watch(cookieAwareClientProvider)),
  );
});

final authUseCaseProvider = Provider<AuthUseCase>((ref) {
  return AuthUseCase(ref.watch(authSourceProvider));
});
