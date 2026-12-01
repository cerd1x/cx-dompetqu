import 'package:dompetqu/features/admin_pannel/core/model/disabled_operation.dart';

import 'package:dompetqu/features/admin_pannel/core/sources/killswitch_source.dart';
import 'package:dompetqu/features/admin_pannel/adapters/killswitch_remote_source.dart';

class KillswitchSourceImpl implements KillswitchSource {
  const KillswitchSourceImpl(this._remote);

  final KillswitchDataSource _remote;

  @override
  bool get hasToken => _remote.hasToken;

  @override
  Future<List<DisabledOperation>> list() async =>
      (await _remote.list()).map(_toEntity).toList();

  @override
  Future<DisabledOperation> disable(String operation, {String? reason}) async =>
      _toEntity(await _remote.disable(operation, reason: reason));

  @override
  Future<bool> enable(String operation) => _remote.enable(operation);

  DisabledOperation _toEntity(KillswitchEntry model) => DisabledOperation(
    operation: model.operation,
    reason: model.reason,
    disabledAt: model.disabledAt,
  );
}
