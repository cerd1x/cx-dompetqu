import 'package:dompetqu/features/admin_pannel/adapters/killswitch_remote_source.dart';
import 'package:dompetqu/features/admin_pannel/adapters/datasources/killswitch_source_impl.dart';
import 'package:dompetqu/features/admin_pannel/core/sources/killswitch_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final killswitchSourceProvider = Provider<KillswitchSource>((ref) {
  return KillswitchSourceImpl(ref.watch(killswitchRemoteSourceProvider));
});
