import 'package:dompetqu/features/order/core/model/bookkeeping_failed_payments.dart';
import 'package:dompetqu/features/order/core/model/bookkeeping_ledger.dart';

/// Port source untuk bookkeeping API.
abstract interface class BookkeepingSource {
  /// Ambil buku besar satu bulan.
  Future<BookkeepingLedger> getLedger({
    required String month,
    required BookkeepingFilter filter,
    required int timezoneOffsetMinutes,
  });

  /// Ambil payment yang gagal satu bulan.
  Future<BookkeepingFailedPaymentsResult> getFailedPayments({
    required String month,
    required int timezoneOffsetMinutes,
  });
}
