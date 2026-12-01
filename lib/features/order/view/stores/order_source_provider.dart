import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/order/adapters/datasources/order_remote_source.dart';
import 'package:dompetqu/features/order/adapters/datasources/order_source_impl.dart';
import 'package:dompetqu/features/order/core/sources/order_source.dart';

final orderSourceProvider = Provider<OrderSource>((ref) {
  return OrderSourceImpl(ref.watch(orderRemoteSourceProvider));
});
