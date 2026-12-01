import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/admin_pannel/core/usecase/killswitch_use_case.dart';
import 'package:dompetqu/features/admin_pannel/view/stores/killswitch_source_provider.dart';

/// Batas komposisi: meng-inject [KillswitchSource] ke [KillswitchUseCase].
final killswitchUseCaseProvider = Provider<KillswitchUseCase>((ref) {
  return KillswitchUseCase(ref.watch(killswitchSourceProvider));
});
