import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/reports/core/usecase/reports_use_case.dart';
import 'package:dompetqu/features/reports/view/stores/reports_source_provider.dart';

/// Batas komposisi: meng-inject [ReportsSource] ke [ReportsUseCase].
final reportsUseCaseProvider = Provider<ReportsUseCase>((ref) {
  return ReportsUseCase(ref.watch(reportsSourceProvider));
});
