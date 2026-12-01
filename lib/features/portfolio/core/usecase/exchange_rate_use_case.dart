import 'package:dompetqu/features/portfolio/core/model/exchange_rate.dart';
import 'package:dompetqu/features/portfolio/core/sources/exchange_rate_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Otak fitur nilai tukar: ambil rate dan konversi tampilan nilai portofolio.
class ExchangeRateUseCase {
  const ExchangeRateUseCase(this._source);

  final ExchangeRateSource _source;
  AppLogger get _log => AppLogger.instance;

  Future<ExchangeRate> load({String baseCurrency = 'USD'}) =>
      _source.getRates(baseCurrency);

  /// Muat rate dengan pemetaan error ke log (state ditulis store).
  Future<ExchangeRate> refresh({String baseCurrency = 'USD'}) async {
    try {
      return await _source.getRates(baseCurrency);
    } catch (e, stackTrace) {
      _log.error(
        'Refresh exchange rates gagal',
        tag: 'ExchangeRateStore',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Konversi [amount] dari [from] ke [to] memakai [rate] aktif.
  ///
  /// Bila [rate] null atau [to] tidak tersedia, mengembalikan [amount] apa
  /// adanya (fallback aman).
  double convert(ExchangeRate? rate, double amount, String from, String to) {
    if (rate == null || from.toUpperCase() == to.toUpperCase()) return amount;
    final toRate = rate.rates[to.toUpperCase()];
    if (toRate == null) return amount;
    return amount * toRate;
  }
}
