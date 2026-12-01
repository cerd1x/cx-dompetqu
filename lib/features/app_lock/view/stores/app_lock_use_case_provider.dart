import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/app_lock/core/usecase/app_lock_use_case.dart';
import 'package:dompetqu/features/app_lock/view/stores/app_lock_source_provider.dart';

/// Batas komposisi: meng-inject [AppLockSource] ke [AppLockUseCase].
final appLockUseCaseProvider = Provider<AppLockUseCase>((ref) {
  return AppLockUseCase(ref.watch(appLockSourceProvider));
});
