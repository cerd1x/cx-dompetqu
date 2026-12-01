import 'package:dompetqu/features/transactions/core/model/transaction.dart';

import 'bookkeeping_ledger.dart' as domain;

/// Filter tipe transaksi pada buku besar — padanan chip di tab Bookkeeping.
///
/// [failed] **bukan** filter `paymentStatus` transaksi lokal: tab Failed
/// mengambil `Payment` langsung dari backend (`paymentsByStatus`).
enum BookkeepingFilter {
  all('All'),
  income('Income'),
  expense('Expense'),
  transfer('Transfer'),
  failed('Failed');

  const BookkeepingFilter(this.label);

  /// Label yang tampil di chip filter.
  final String label;

  /// Nilai `Transaction.type` yang cocok dengan filter ini; `null` berarti
  /// tidak memfilter tipe (atau sumber datanya bukan transaksi).
  String? get transactionType => switch (this) {
    BookkeepingFilter.income => 'income',
    BookkeepingFilter.expense => 'expense',
    BookkeepingFilter.transfer => 'transfer',
    BookkeepingFilter.all || BookkeepingFilter.failed => null,
  };

  /// Filter domain padanan enum GraphQL.
  domain.BookkeepingFilter get domainFilter => switch (this) {
    BookkeepingFilter.all || BookkeepingFilter.failed =>
      domain.BookkeepingFilter.all,
    BookkeepingFilter.income => domain.BookkeepingFilter.income,
    BookkeepingFilter.expense => domain.BookkeepingFilter.expense,
    BookkeepingFilter.transfer => domain.BookkeepingFilter.transfer,
  };
}

/// Satu entri datar pada buku besar: header hari atau baris transaksi.
///
/// Di-flatten supaya `ListView.builder` tetap lazy (header dan baris berbagi
/// satu indeks).
sealed class LedgerEntry {
  const LedgerEntry();
}

/// Header satu hari beserta jumlah transaksi di hari itu.
class LedgerDayHeader extends LedgerEntry {
  const LedgerDayHeader({required this.date, required this.count});

  final DateTime date;
  final int count;
}

/// Baris transaksi pada buku besar.
class LedgerTransactionRow extends LedgerEntry {
  const LedgerTransactionRow(this.transaction);

  final Transaction transaction;
}

/// Hasil olahan sumber buku besar untuk satu bulan/filter.
class BookkeepingView {
  const BookkeepingView({
    this.items = const [],
    this.income = 0,
    this.expense = 0,
    this.balances = const {},
    this.entries = const [],
  });

  /// Transaksi bulan terpilih untuk filter aktif, terbaru dulu.
  final List<Transaction> items;

  /// Total nominal transaksi `income` pada [items].
  final double income;

  /// Total nominal transaksi `expense` pada [items].
  final double expense;

  /// Saldo berjalan per id transaksi.
  final Map<String, double> balances;

  /// Entri buku besar yang sudah di-flatten (header hari + baris).
  final List<LedgerEntry> entries;
}
