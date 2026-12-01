import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/payments/core/model/payment.dart';
import 'package:dompetqu/features/payments/view/stores/payments_use_case_provider.dart';

part 'generated/failed_payments_store.g.dart';

/// Payment berstatus `failed` pada [month] — query langsung ke backend
/// (`paymentsByStatus(status: failed)`), bukan filter transaksi lokal.
///
/// Read-only di tingkat daftar: retry dan report dilakukan dari layar detail
/// (`DetailPaymentFailedView`). Provider auto-dispose, jadi daftar diambil
/// ulang setiap tab Failed dibuka atau bulan diganti.
@riverpod
Future<List<Payment>> failedPayments(Ref ref, DateTime month) {
  return ref.watch(paymentsUseCaseProvider).failedForMonth(month);
}
