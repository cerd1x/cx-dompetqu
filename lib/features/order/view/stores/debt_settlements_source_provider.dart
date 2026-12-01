import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/order/adapters/datasources/debt_settlements_local_datasource.dart';
import 'package:dompetqu/features/order/adapters/datasources/debt_settlements_source_impl.dart';
import 'package:dompetqu/features/order/core/sources/debt_settlements_source.dart';

final debtSettlementsSourceProvider = Provider<DebtSettlementsSource>(
  (ref) =>
      DebtSettlementsSourceImpl(ObjectBoxDebtSettlementsDataSource()),
);
