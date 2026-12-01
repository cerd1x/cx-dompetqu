import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/dashboard/view/stores/home_source_provider.dart';
import 'package:dompetqu/features/statistics/core/usecase/statistics_use_case.dart';
import 'package:dompetqu/features/statistics/view/stores/statistics_source_provider.dart';

/// Batas komposisi: meng-inject [StatisticsSource] + [HomeSource] ke
/// [StatisticsUseCase].
final statisticsUseCaseProvider = Provider<StatisticsUseCase>((ref) {
  return StatisticsUseCase(
    ref.watch(statisticsSourceProvider),
    ref.watch(homeSourceProvider),
  );
});
