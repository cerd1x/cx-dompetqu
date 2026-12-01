import 'package:dompetqu/features/order/core/model/bookkeeping_ledger.dart';
import 'package:dompetqu/features/order/core/model/bookkeeping_failed_payments.dart';
import 'package:dompetqu/features/order/core/sources/bookkeeping_source.dart';
import 'package:dompetqu/features/order/adapters/datasources/bookkeeping_remote_source.dart';

/// Implementasi BookkeepingSource — delegasi ke remote source.
class BookkeepingSourceImpl implements BookkeepingSource {
  BookkeepingSourceImpl(this._source);

  final BookkeepingRemoteSource _source;

  @override
  Future<BookkeepingLedger> getLedger({
    required String month,
    required BookkeepingFilter filter,
    required int timezoneOffsetMinutes,
  }) {
    return _source.getLedger(
      month: month,
      filter: filter,
      timezoneOffsetMinutes: timezoneOffsetMinutes,
    );
  }

  @override
  Future<BookkeepingFailedPaymentsResult> getFailedPayments({
    required String month,
    required int timezoneOffsetMinutes,
  }) {
    return _source.getFailedPayments(
      month: month,
      timezoneOffsetMinutes: timezoneOffsetMinutes,
    );
  }
}
