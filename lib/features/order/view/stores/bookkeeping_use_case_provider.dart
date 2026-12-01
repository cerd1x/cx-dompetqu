import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/order/core/usecase/bookkeeping_use_case.dart';
import 'package:dompetqu/features/order/view/stores/bookkeeping_source_provider.dart';

/// Batas komposisi: meng-inject [BookkeepingSource] ke [BookkeepingUseCase].
final bookkeepingUseCaseProvider = Provider<BookkeepingUseCase>((ref) {
  return BookkeepingUseCase(ref.watch(bookkeepingSourceProvider));
});
