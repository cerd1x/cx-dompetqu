import 'package:flutter/foundation.dart';

import 'package:dompetqu/features/dashboard/core/sources/home_source.dart';
import 'package:dompetqu/features/payments/core/model/payment.dart';
import 'package:dompetqu/features/payments/core/sources/payments_source.dart';
import 'package:dompetqu/features/transactions/core/model/transaction.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Hasil agregasi data keuangan dashboard.
class FinanceOverviewResult {
  const FinanceOverviewResult({
    required this.transactions,
    required this.payments,
    this.error,
  });

  final List<Transaction> transactions;
  final List<Payment> payments;
  final String? error;
}

/// Otak dashboard: memuat transaksi + payment gagal secara paralel, lalu
/// menormalisasi/mendedupe transaksi di isolate terpisah.
class DashboardUseCase {
  const DashboardUseCase(this._home, this._payments);

  final HomeSource _home;
  final PaymentsSource _payments;
  AppLogger get _log => AppLogger.instance;

  Future<FinanceOverviewResult> loadOverview() async {
    try {
      final results = await Future.wait([
        _home.transactions(),
        _payments.byStatus('failed'),
      ]);
      final rawTransactions = results[0] as List<Transaction>;
      final payments = results[1] as List<Payment>;

      // Normalisasi & dedupe transaksi di isolate terpisah — payload besar
      // tidak memblokir UI isolate.
      final normalized = await compute(
        normalizeTransactions,
        rawTransactions.map(transactionToMap).toList(),
      );
      final transactions = normalized
          .map(transactionFromMap)
          .toList(growable: false);

      _log.success(
        'finance overview dimuat (transaksi ${rawTransactions.length}, '
        'payment ${payments.length})',
        tag: 'FinanceOverviewStore',
      );
      return FinanceOverviewResult(
        transactions: transactions,
        payments: payments,
      );
    } catch (e) {
      _log.error(
        'Gagal load finance overview',
        tag: 'FinanceOverviewStore',
        error: e,
      );
      return FinanceOverviewResult(
        transactions: const [],
        payments: const [],
        error: e.toString(),
      );
    }
  }

  /// Konversi domain [Transaction] ke `Map` untuk dikirim ke isolate.
  static Map<String, dynamic> transactionToMap(Transaction t) => {
    'id': t.id,
    'type': t.type,
    'amount': t.amount,
    'capital': t.capital,
    'description': t.description,
    'category': t.category,
    'paymentMethod': t.paymentMethod?.type,
    'customerId': t.customerId,
    'status': t.status,
    'paymentStatus': t.paymentStatus,
    'createdAt': t.createdAt.toIso8601String(),
  };

  /// Konversi `Map` kembali menjadi domain [Transaction].
  static Transaction transactionFromMap(Map<String, dynamic> m) => Transaction(
    id: m['id'] as String,
    type: (m['type'] as String?) ?? 'income',
    amount: (m['amount'] as String?) ?? 'IDR 0',
    capital: m['capital'] as String?,
    description: m['description'] as String?,
    category: m['category'] as String?,
    paymentMethod: (m['paymentMethod'] as String?) != null
        ? PaymentMethod(type: m['paymentMethod'] as String)
        : null,
    customerId: m['customerId'] as String?,
    status: (m['status'] as String?) ?? 'success',
    paymentStatus: (m['paymentStatus'] as String?) ?? 'unpaid',
    createdAt:
        DateTime.tryParse(m['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}

/// Normalisasi daftar transaksi di isolate — buang duplikat berdasarkan id
/// dan urutkan terbaru dulu. [items] berupa `List<Map<String, dynamic>>`.
List<Map<String, dynamic>> normalizeTransactions(
  List<Map<String, dynamic>> items,
) {
  final seen = <String>{};
  final result = <Map<String, dynamic>>[];
  for (final item in items) {
    final id = item['id'] as String?;
    if (id == null || seen.contains(id)) continue;
    seen.add(id);
    result.add(item);
  }
  result.sort((a, b) {
    final da = DateTime.tryParse(a['createdAt'] as String? ?? '');
    final db = DateTime.tryParse(b['createdAt'] as String? ?? '');
    if (da == null && db == null) return 0;
    if (da == null) return 1;
    if (db == null) return -1;
    return db.compareTo(da);
  });
  return result;
}
