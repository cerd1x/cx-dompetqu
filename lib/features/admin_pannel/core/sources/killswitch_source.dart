import 'package:dompetqu/features/admin_pannel/core/model/disabled_operation.dart';

abstract interface class KillswitchSource {
  bool get hasToken;
  Future<List<DisabledOperation>> list();
  Future<DisabledOperation> disable(String operation, {String? reason});
  Future<bool> enable(String operation);
}
