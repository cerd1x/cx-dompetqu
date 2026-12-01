import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/dashboard/view/stores/home_source_provider.dart';
import 'package:dompetqu/features/transactions/core/usecase/transactions_use_case.dart';

/// Batas komposisi: meng-inject [HomeSource] ke [TransactionsUseCase].
final transactionsUseCaseProvider = Provider<TransactionsUseCase>((ref) {
  return TransactionsUseCase(ref.watch(homeSourceProvider));
});
