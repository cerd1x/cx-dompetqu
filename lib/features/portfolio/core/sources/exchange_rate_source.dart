import 'package:dompetqu/features/portfolio/core/model/exchange_rate.dart';

/// Kontrak source untuk nilai tukar mata uang.
abstract interface class ExchangeRateSource {
  /// Mengambil seluruh rate dari [baseCurrency].
  Future<ExchangeRate> getRates(String baseCurrency);

  /// Mengkonversi [amount] dari [from] ke [to].
  ///
  /// Bila rate untuk [to] tidak tersedia, mengembalikan [amount] apa adanya.
  Future<double> convert(
    double amount, {
    required String from,
    required String to,
  });
}
