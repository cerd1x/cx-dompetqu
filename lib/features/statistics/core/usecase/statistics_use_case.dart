import 'package:dompetqu/features/assets/core/model/asset.dart';
import 'package:dompetqu/features/dashboard/core/sources/home_source.dart';
import 'package:dompetqu/features/statistics/core/model/statistics.dart';
import 'package:dompetqu/features/statistics/core/sources/statistics_source.dart';
import 'package:dompetqu/features/transactions/core/model/transaction.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Hasil memuat statistik dari server.
class StatisticsLoadResult {
  const StatisticsLoadResult(this.statistics, {this.error});

  final Statistics statistics;
  final String? error;
}

/// Use case statistik — perhitungan sisi klien + memuat ringkasan dari server.
class StatisticsUseCase {
  const StatisticsUseCase(this._source, this._home);

  final StatisticsSource _source;
  final HomeSource _home;
  AppLogger get _log => AppLogger.instance;

  num totalIncome(List<Transaction> transactions) =>
      _source.totalIncome(transactions);

  num totalExpense(List<Transaction> transactions) =>
      _source.totalExpense(transactions);

  num totalLoan(List<Transaction> transactions) =>
      _source.totalLoan(transactions);

  num netProfit(List<Transaction> transactions) =>
      _source.netProfit(transactions);

  num totalCash(List<Transaction> transactions) =>
      _source.totalCash(transactions);

  num totalAsset(List<Asset> assets) => _source.totalAsset(assets);

  /// Muat ringkasan statistik dari server.
  Future<StatisticsLoadResult> load() async {
    try {
      final statistics = await _home.statistics();
      _log.success('statistics dimuat', tag: 'StatisticsStore');
      return StatisticsLoadResult(statistics);
    } catch (e) {
      _log.error('Gagal load statistik', tag: 'StatisticsStore', error: e);
      return StatisticsLoadResult(
        const Statistics(),
        error: e is Exception ? e.toString() : '$e',
      );
    }
  }
}
