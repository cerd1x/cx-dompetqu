import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/portfolio/core/model/exchange_rate.dart';
import 'package:dompetqu/features/portfolio/view/stores/exchange_rate_use_case_provider.dart';

part 'generated/exchange_rate_store.g.dart';

/// Store nilai tukar aktif.
///
/// Rate di-fetch dari sumber global (Frankfurter) dan dipakai UI untuk
/// konversi tampilan nilai portofolio ke mata uang lain.
@Riverpod(keepAlive: true)
class ExchangeRateStore extends _$ExchangeRateStore {
  @override
  Future<ExchangeRate> build() =>
      ref.watch(exchangeRateUseCaseProvider).load();

  /// Refresh rate dari server (default base USD).
  Future<void> refresh({String baseCurrency = 'USD'}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(exchangeRateUseCaseProvider).refresh(
        baseCurrency: baseCurrency,
      ),
    );
  }

  /// Konversi [amount] dari [from] ke [to] memakai rate aktif.
  double convert(double amount, String from, String to) =>
      ref.read(exchangeRateUseCaseProvider).convert(state.value, amount, from, to);
}
