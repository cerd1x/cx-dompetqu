import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/payments/core/usecase/payments_use_case.dart';
import 'package:dompetqu/features/payments/view/stores/payments_source_provider.dart';

/// Batas komposisi: meng-inject [PaymentsSource] ke [PaymentsUseCase].
final paymentsUseCaseProvider = Provider<PaymentsUseCase>((ref) {
  return PaymentsUseCase(ref.watch(paymentsSourceProvider));
});
