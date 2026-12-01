import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/payments/adapters/datasources/payments_remote_source.dart';
import 'package:dompetqu/features/payments/adapters/datasources/payments_source_impl.dart';
import 'package:dompetqu/features/payments/core/sources/payments_source.dart';

part 'generated/payments_source_provider.g.dart';

/// DI port payment — memakai generator agar nama provider konsisten dengan
/// fitur lain. `keepAlive` dipertahankan seperti provider manual sebelumnya:
/// source hanya membungkus `paymentsRemoteSourceProvider` (juga keepAlive)
/// dan tidak menyimpan state, jadi tidak perlu dibangun ulang tiap layar.
@Riverpod(keepAlive: true)
PaymentsSource paymentsSource(Ref ref) {
  return PaymentsSourceImpl(ref.watch(paymentsRemoteSourceProvider));
}
