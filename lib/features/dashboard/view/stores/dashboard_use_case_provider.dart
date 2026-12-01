import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/dashboard/core/usecase/dashboard_use_case.dart';
import 'package:dompetqu/features/dashboard/view/stores/home_source_provider.dart';
import 'package:dompetqu/features/payments/view/stores/payments_source_provider.dart';

/// Batas komposisi: meng-inject [HomeSource] + [PaymentsSource] ke
/// [DashboardUseCase].
final dashboardUseCaseProvider = Provider<DashboardUseCase>((ref) {
  return DashboardUseCase(
    ref.watch(homeSourceProvider),
    ref.watch(paymentsSourceProvider),
  );
});
