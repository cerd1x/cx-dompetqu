import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/order/adapters/datasources/bookkeeping_remote_source.dart';
import 'package:dompetqu/features/order/adapters/datasources/bookkeeping_source_impl.dart';
import 'package:dompetqu/features/order/core/sources/bookkeeping_source.dart';

final bookkeepingSourceProvider = Provider<BookkeepingSource>((ref) {
  return BookkeepingSourceImpl(ref.watch(bookkeepingRemoteSourceProvider));
});
