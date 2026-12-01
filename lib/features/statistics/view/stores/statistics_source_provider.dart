import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/statistics/adapters/datasources/statistics_source_impl.dart';
import 'package:dompetqu/features/statistics/core/sources/statistics_source.dart';

/// Batas komposisi: meng-inject [StatisticsSource] (perhitungan sisi klien).
final statisticsSourceProvider = Provider<StatisticsSource>((ref) {
  return StatisticsSourceImpl();
});
