import 'package:dompetqu/features/dashboard/core/sources/home_source.dart';
import 'package:dompetqu/features/transactions/core/model/transaction.dart';
import 'package:dompetqu/features/transactions/core/model/transaction_page.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Hasil memuat daftar transaksi penuh.
class TransactionsLoadResult {
  const TransactionsLoadResult(this.items, {this.error});

  final List<Transaction> items;
  final String? error;
}

/// Hasil memuat satu halaman transaksi.
class TransactionsPageResult {
  const TransactionsPageResult(this.page, {this.error});

  final TransactionPage? page;
  final String? error;
}

/// Hasil append halaman berikutnya.
class TransactionsAppendResult {
  const TransactionsAppendResult(
    this.items, {
    required this.hasNext,
    this.nextCursor,
  });

  final List<Transaction> items;
  final bool hasNext;
  final String? nextCursor;
}

/// Hasil update status pembayaran transaksi.
class PaymentStatusResult {
  const PaymentStatusResult(this.items, {required this.ok});

  final List<Transaction> items;
  final bool ok;
}

/// Otak fitur transaksi: memuat daftar/halaman, aturan dedupe append, dan
/// update status pembayaran optimistis (dengan rollback).
class TransactionsUseCase {
  const TransactionsUseCase(this._source);

  final HomeSource _source;
  AppLogger get _log => AppLogger.instance;

  Future<TransactionsLoadResult> loadAll() async {
    try {
      final items = await _source.transactions();
      _log.success(
        'transactions dimuat (${items.length})',
        tag: 'TransactionsStore',
      );
      return TransactionsLoadResult(items);
    } catch (e) {
      _log.error('Gagal load transaksi', tag: 'TransactionsStore', error: e);
      return TransactionsLoadResult(const [], error: _msg(e));
    }
  }

  Future<TransactionsPageResult> loadPage({required int pageSize}) async {
    try {
      final page = await _source.transactionsPage(first: pageSize);
      _log.success(
        'halaman transaksi dimuat (${page.items.length})',
        tag: 'TransactionsStore',
      );
      return TransactionsPageResult(page);
    } catch (e) {
      _log.error(
        'Gagal load halaman transaksi',
        tag: 'TransactionsStore',
        error: e,
      );
      return TransactionsPageResult(null, error: _msg(e));
    }
  }

  /// Ambil halaman berikutnya dan gabung ke [current] tanpa duplikat id.
  /// Bila gagal, melempar exception agar store memutuskan state error.
  Future<TransactionsAppendResult> loadMore({
    required List<Transaction> current,
    required int pageSize,
    required String cursor,
  }) async {
    try {
      final page = await _source.transactionsPage(
        first: pageSize,
        after: cursor,
      );
      final seen = current.map((c) => c.id).toSet();
      final items = [
        ...current,
        ...page.items.where((c) => !seen.contains(c.id)),
      ];
      _log.success(
        'halaman transaksi berikutnya dimuat (${page.items.length})',
        tag: 'TransactionsStore',
      );
      return TransactionsAppendResult(
        items,
        hasNext: page.hasNextPage,
        nextCursor: page.hasNextPage ? page.nextCursor : null,
      );
    } catch (e) {
      _log.error(
        'Gagal load halaman transaksi berikutnya',
        tag: 'TransactionsStore',
        error: e,
      );
      rethrow;
    }
  }

  /// Ubah status pembayaran satu transaksi (`unpaid` ↔ `paid`).
  ///
  /// Optimistis: daftar lokal langsung diperbarui supaya pill status berubah
  /// tanpa menunggu jaringan; bila mutation gagal nilai lama dikembalikan.
  Future<PaymentStatusResult> updatePaymentStatus(
    List<Transaction> current,
    Transaction tx, {
    required String paymentStatus,
  }) async {
    if (tx.paymentStatus == paymentStatus) {
      return PaymentStatusResult(current, ok: true);
    }
    final previous = tx.paymentStatus;
    try {
      final updated = await _source.updatePaymentStatus(
        tx.id,
        paymentStatus: paymentStatus,
        customerId: tx.customerId,
      );
      _log.success(
        'status pembayaran transaksi diperbarui (${updated.paymentStatus})',
        tag: 'TransactionsStore',
      );
      return PaymentStatusResult(
        _patch(current, tx.id, updated.paymentStatus),
        ok: true,
      );
    } catch (e) {
      _log.error(
        'Gagal mengubah status pembayaran transaksi',
        tag: 'TransactionsStore',
        error: e,
      );
      return PaymentStatusResult(
        _patch(current, tx.id, previous),
        ok: false,
      );
    }
  }

  List<Transaction> _patch(List<Transaction> items, String id, String status) => [
    for (final item in items)
      item.id == id ? item.copyWith(paymentStatus: status) : item,
  ];

  static String _msg(Object e) => e is Exception ? e.toString() : '$e';
}
