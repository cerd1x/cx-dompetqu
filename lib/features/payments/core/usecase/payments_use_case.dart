import 'package:dompetqu/features/payments/core/model/payment.dart';
import 'package:dompetqu/features/payments/core/sources/payments_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Otak fitur payment: memuat payment berstatus tertentu, aturan filter bulan,
/// dan retry.
class PaymentsUseCase {
  const PaymentsUseCase(this._source);

  final PaymentsSource _source;
  AppLogger get _log => AppLogger.instance;

  /// Payment `failed` pada [month], terbaru dulu.
  Future<List<Payment>> failedForMonth(DateTime month) async {
    try {
      final payments = await _source.byStatus('failed');
      final start = DateTime(month.year, month.month);
      final end = DateTime(month.year, month.month + 1);
      final items =
          payments
              .where(
                (p) => !p.createdAt.isBefore(start) && p.createdAt.isBefore(end),
              )
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _log.success(
        'payment failed dimuat (${items.length})',
        tag: 'PaymentsStore',
      );
      return items;
    } catch (e) {
      _log.error('Gagal load payment failed', tag: 'PaymentsStore', error: e);
      rethrow;
    }
  }

  /// Coba ulang payment [id] dan kembalikan state terbarunya.
  Future<Payment> retry(String id) => _source.retry(id);

  /// Batas percobaan retry yang ditampilkan UI.
  static const int maxRetries = 3;
}
