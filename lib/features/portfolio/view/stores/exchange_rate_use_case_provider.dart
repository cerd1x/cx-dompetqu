import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/portfolio/core/usecase/exchange_rate_use_case.dart';
import 'package:dompetqu/features/portfolio/view/stores/exchange_rate_source_provider.dart';

/// Batas komposisi: meng-inject [ExchangeRateSource] ke [ExchangeRateUseCase].
final exchangeRateUseCaseProvider = Provider<ExchangeRateUseCase>((ref) {
  return ExchangeRateUseCase(ref.watch(exchangeRateSourceProvider));
});
