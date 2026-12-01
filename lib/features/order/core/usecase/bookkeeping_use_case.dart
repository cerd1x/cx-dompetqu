import 'package:dompetqu/features/order/core/model/bookkeeping_ledger.dart' as domain;
import 'package:dompetqu/features/order/core/model/bookkeeping_view.dart';
import 'package:dompetqu/features/order/core/sources/bookkeeping_source.dart';
import 'package:dompetqu/features/transactions/core/model/transaction.dart';

/// Otak tab Bookkeeping: memuat ledger, menghitung ringkasan, saldo berjalan,
/// dan entri ter-flatten untuk bulan/filter aktif.
class BookkeepingUseCase {
  const BookkeepingUseCase(this._source);

  final BookkeepingSource _source;

  /// Normalisasi ke awal bulan (tanggal 1).
  static DateTime startOfMonth(DateTime date) => DateTime(date.year, date.month);

  /// Geser [month] sebesar [delta] bulan.
  static DateTime shiftMonth(DateTime month, int delta) =>
      DateTime(month.year, month.month + delta);

  /// Apakah [month] adalah bulan berjalan.
  static bool isCurrentMonth(DateTime month) {
    final now = DateTime.now();
    return month.year == now.year && month.month == now.month;
  }

  /// Muat dan olah ledger untuk [month]/[filter].
  ///
  /// Filter [BookkeepingFilter.failed] memakai API terpisah, sehingga
  /// mengembalikan hasil kosong.
  Future<BookkeepingView> load({
    required DateTime month,
    required BookkeepingFilter filter,
    int timezoneOffsetMinutes = 420,
  }) async {
    if (filter == BookkeepingFilter.failed) {
      return const BookkeepingView();
    }
    final ledger = await _source.getLedger(
      month: _formatMonth(month),
      filter: filter.domainFilter,
      timezoneOffsetMinutes: timezoneOffsetMinutes,
    );
    return _buildView(ledger);
  }

  BookkeepingView _buildView(domain.BookkeepingLedger ledger) {
    final allTx = <Transaction>[];
    final balances = <String, double>{};
    final entries = <LedgerEntry>[];

    for (final group in ledger.groups) {
      entries.add(
        LedgerDayHeader(
          date: DateTime.parse(group.date),
          count: group.transactionCount,
        ),
      );
      for (final entry in group.entries) {
        allTx.add(entry.transaction);
        balances[entry.transaction.id] = _parseMoneyAmount(
          entry.runningBalance,
        );
        entries.add(LedgerTransactionRow(entry.transaction));
      }
    }

    double totalIncome = 0;
    double totalExpense = 0;
    for (final summary in ledger.summaries) {
      totalIncome += _parseMoneyAmount(summary.income);
      totalExpense += _parseMoneyAmount(summary.expense);
    }

    return BookkeepingView(
      items: allTx,
      income: totalIncome,
      expense: totalExpense,
      balances: balances,
      entries: entries,
    );
  }

  /// Parse Money string "IDR 15000" → 15000.0
  static double _parseMoneyAmount(String money) {
    final parts = money.split(' ');
    if (parts.length >= 2) {
      return double.tryParse(parts.sublist(1).join(' ')) ?? 0.0;
    }
    return 0.0;
  }

  /// Format DateTime to YYYY-MM string for API
  static String _formatMonth(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}';
}
