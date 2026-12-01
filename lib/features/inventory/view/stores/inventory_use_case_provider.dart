import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/dashboard/view/stores/home_source_provider.dart';
import 'package:dompetqu/features/inventory/core/usecase/inventory_use_case.dart';

/// Batas komposisi: meng-inject [HomeSource] ke [InventoryUseCase].
final inventoryUseCaseProvider = Provider<InventoryUseCase>((ref) {
  return InventoryUseCase(ref.watch(homeSourceProvider));
});
