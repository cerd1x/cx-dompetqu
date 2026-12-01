import 'package:dompetqu/features/payments/adapters/datasources/payments_remote_source.dart';
import 'package:dompetqu/features/payments/core/model/payment.dart';
import 'package:dompetqu/features/payments/core/sources/payments_source.dart';

/// Implementasi port payment di atas [PaymentsRemoteSource] (GraphQL).
class PaymentsSourceImpl implements PaymentsSource {
  PaymentsSourceImpl(this._source);

  final PaymentsRemoteSource _source;

  @override
  Future<List<Payment>> byStatus(String status) => _source.byStatus(status);

  @override
  Future<Payment> retry(String id) => _source.retry(id);
}
