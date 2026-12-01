import 'package:dompetqu/features/order/core/sources/debt_settlements_source.dart';
import 'package:dompetqu/features/order/adapters/datasources/debt_settlements_local_datasource.dart';

class DebtSettlementsSourceImpl implements DebtSettlementsSource {
  const DebtSettlementsSourceImpl(this._local);

  final DebtSettlementsLocalDataSource _local;

  @override
  Future<Set<String>> load() => _local.load();

  @override
  Future<void> save(Set<String> transactionIds) => _local.save(transactionIds);
}
