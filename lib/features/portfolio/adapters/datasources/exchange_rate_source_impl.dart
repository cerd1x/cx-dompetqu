import 'package:dompetqu/infra/logger/app_logger.dart';
import 'package:dompetqu/features/portfolio/adapters/datasources/exchange_rate_remote_source.dart';
import 'package:dompetqu/features/portfolio/core/model/exchange_rate.dart';
import 'package:dompetqu/features/portfolio/core/model/exchange_rate_error.dart';
import 'package:dompetqu/features/portfolio/core/sources/exchange_rate_source.dart';

/// Implementasi [ExchangeRateSource] yang mendelegasikan ke [ExchangeRateRemoteSource].
///
/// Lapisan ini menyederhanakan konversi dan caching di masa depan.
class ExchangeRateSourceImpl implements ExchangeRateSource {
  const ExchangeRateSourceImpl(this._source);

  final ExchangeRateRemoteSource _source;
  AppLogger get _log => AppLogger.instance;

  @override
  Future<ExchangeRate> getRates(String baseCurrency) async {
    _log.debug(
      'getRates($baseCurrency) via ${_source.name}',
      tag: 'ExchangeRateRepo',
    );
    return _source.fetchRates(baseCurrency);
  }

  @override
  Future<double> convert(
    double amount, {
    required String from,
    required String to,
  }) async {
    if (from.toUpperCase() == to.toUpperCase()) return amount;

    final rate = await _source.fetchRates(from.toUpperCase());
    final toRate = rate.rates[to.toUpperCase()];
    if (toRate == null) {
      _log.warn(
        'Rate $to tidak tersedia untuk base $from',
        tag: 'ExchangeRateRepo',
      );
      throw ExchangeRateException(
        'Rate $to tidak tersedia',
        source: _source.name,
      );
    }
    return amount * toRate;
  }
}
