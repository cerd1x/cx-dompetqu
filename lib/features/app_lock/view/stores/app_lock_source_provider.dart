import 'package:dompetqu/features/app_lock/adapters/app_lock_storage.dart';
import 'package:dompetqu/features/app_lock/adapters/datasources/local_biometric_datasource.dart';
import 'package:dompetqu/features/app_lock/adapters/datasources/app_lock_source_impl.dart';
import 'package:dompetqu/features/app_lock/core/sources/app_lock_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appLockSourceProvider = Provider<AppLockSource>((ref) {
  return AppLockSourceImpl(
    ref.watch(appLockStorageProvider),
    LocalAppLockBiometricDataSource(),
  );
});
