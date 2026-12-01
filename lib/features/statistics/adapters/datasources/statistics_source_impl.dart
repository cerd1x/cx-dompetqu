import 'package:dompetqu/utils/balance.dart';
import 'package:dompetqu/features/assets/core/model/asset.dart';
import 'package:dompetqu/features/statistics/core/sources/statistics_source.dart';
import 'package:dompetqu/features/transactions/core/model/transaction.dart';

/// Implementasi [StatisticsSource] — perhitungan sisi klien dari data
/// transaksi dan aset.
class StatisticsSourceImpl implements StatisticsSource {
  @override
  num totalIncome(List<Transaction> transactions) => transactions
      .where((t) => t.type == 'income')
      .fold(0, (sum, t) => sum + t.amountValue);

  @override
  num totalExpense(List<Transaction> transactions) => transactions
      .where((t) => t.type == 'expense')
      .fold(0, (sum, t) => sum + t.amountValue);

  @override
  num totalLoan(List<Transaction> transactions) => transactions
      .where((t) => t.type == 'loan')
      .fold(0, (sum, t) => sum + t.amountValue);

  @override
  num netProfit(List<Transaction> transactions) {
    final income = totalIncome(transactions);
    final expense = totalExpense(transactions);
    return income - expense;
  }

  @override
  num totalCash(List<Transaction> transactions) => transactions
      .where((t) => t.paymentMethod?.type == 'cash')
      .fold(0, (sum, t) => sum + t.amountValue);

  @override
  num totalAsset(List<Asset> assets) => assets.fold(0, (sum, a) {
    try {
      return sum + Balance.parse(a.balance).value;
    } on FormatException {
      return sum;
    }
  });
}
