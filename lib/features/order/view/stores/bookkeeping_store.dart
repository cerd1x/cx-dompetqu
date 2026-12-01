import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/infra/logger/app_logger.dart';
import 'package:dompetqu/features/transactions/core/model/transaction.dart';
import 'package:dompetqu/features/order/core/model/bookkeeping_view.dart';
import 'package:dompetqu/features/order/core/usecase/bookkeeping_use_case.dart';

import 'bookkeeping_use_case_provider.dart';

export 'package:dompetqu/features/order/core/model/bookkeeping_view.dart';

part 'generated/bookkeeping_store.g.dart';

/// State tab Bookkeeping: bulan & filter aktif beserta data turunannya.
class BookkeepingState {
  const BookkeepingState({
    required this.month,
    required this.filter,
    this.items = const [],
    this.income = 0,
    this.expense = 0,
    this.balances = const {},
    this.entries = const [],
    this.counts = const {},
    this.loading = false,
  });

  /// Bulan yang sedang dilihat (selalu tanggal 1).
  final DateTime month;

  /// Filter tipe transaksi yang aktif.
  final BookkeepingFilter filter;

  /// Transaksi bulan terpilih untuk [filter] aktif, terbaru dulu.
  final List<Transaction> items;

  /// Total nominal transaksi `income` pada [items].
  final double income;

  /// Total nominal transaksi `expense` pada [items].
  final double expense;

  /// Saldo berjalan per id transaksi.
  final Map<String, double> balances;

  /// Entri buku besar yang sudah di-flatten (header hari + baris).
  final List<LedgerEntry> entries;
  final Map<BookkeepingFilter, int> counts;

  /// `true` selama daftar transaksi sumber masih dimuat.
  final bool loading;

  /// Selisih [income] dan [expense].
  double get profit => income - expense;

  /// Apakah [month] adalah bulan berjalan (tombol "Next month" dimatikan).
  bool get isCurrentMonth => BookkeepingUseCase.isCurrentMonth(month);

  BookkeepingState copyWith({
    DateTime? month,
    BookkeepingFilter? filter,
    List<Transaction>? items,
    double? income,
    double? expense,
    Map<String, double>? balances,
    List<LedgerEntry>? entries,
    Map<BookkeepingFilter, int>? counts,
    bool? loading,
  }) {
    return BookkeepingState(
      month: month ?? this.month,
      filter: filter ?? this.filter,
      items: items ?? this.items,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      balances: balances ?? this.balances,
      entries: entries ?? this.entries,
      counts: counts ?? this.counts,
      loading: loading ?? this.loading,
    );
  }
}

/// Store tab Bookkeeping — bulan/filter aktif + data turunan buku besar.
@Riverpod(keepAlive: true)
class BookkeepingStore extends _$BookkeepingStore {
  DateTime _month = BookkeepingUseCase.startOfMonth(DateTime.now());
  BookkeepingFilter _filter = BookkeepingFilter.all;

  @override
  BookkeepingState build() {
    // Defer ke microtask untuk load data pertama kali.
    Future.microtask(() {
      if (ref.mounted) {
        _loadLedger();
      }
    });
    return BookkeepingState(month: _month, filter: _filter, loading: true);
  }

  /// Geser bulan yang dilihat sebesar [delta] bulan (-1 mundur, +1 maju).
  void shiftMonth(int delta) {
    _month = BookkeepingUseCase.shiftMonth(_month, delta);
    _refresh();
  }

  /// Kembali ke bulan berjalan.
  void jumpToCurrentMonth() {
    _month = BookkeepingUseCase.startOfMonth(DateTime.now());
    _refresh();
  }

  /// Ganti filter tipe transaksi.
  void selectFilter(BookkeepingFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    _refresh();
  }

  /// Muat ulang data dari server sesuai bulan & filter aktif.
  void _refresh() {
    if (!ref.mounted) return;
    _loadLedger();
  }

  Future<void> _loadLedger() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true);
    try {
      final view = await ref
          .read(bookkeepingUseCaseProvider)
          .load(month: _month, filter: _filter);
      if (!ref.mounted) return;
      state = state.copyWith(
        month: _month,
        filter: _filter,
        items: view.items,
        income: view.income,
        expense: view.expense,
        balances: view.balances,
        entries: view.entries,
        loading: false,
      );
    } catch (e) {
      if (!ref.mounted) return;
      AppLogger.instance.error(
        'Gagal load ledger',
        tag: 'BookkeepingStore',
        error: e,
      );
      state = state.copyWith(loading: false);
    }
  }
}
