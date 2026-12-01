import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/assets/core/usecase/assets_use_case.dart';
import 'package:dompetqu/features/dashboard/view/stores/home_source_provider.dart';

/// Batas komposisi: meng-inject [HomeSource] ke [AssetsUseCase].
final assetsUseCaseProvider = Provider<AssetsUseCase>((ref) {
  return AssetsUseCase(ref.watch(homeSourceProvider));
});
