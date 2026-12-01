import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/order/core/usecase/debt_settlements_use_case.dart';
import 'package:dompetqu/features/order/view/stores/debt_settlements_source_provider.dart';

/// Batas komposisi: meng-inject [DebtSettlementsSource] ke
/// [DebtSettlementsUseCase].
final debtSettlementsUseCaseProvider = Provider<DebtSettlementsUseCase>((ref) {
  return DebtSettlementsUseCase(ref.watch(debtSettlementsSourceProvider));
});
