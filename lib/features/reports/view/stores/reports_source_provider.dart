import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/reports/adapters/datasources/reports_objectbox_datasource.dart';
import 'package:dompetqu/features/reports/adapters/datasources/reports_source_impl.dart';
import 'package:dompetqu/features/reports/core/sources/reports_source.dart';

part 'generated/reports_source_provider.g.dart';

/// Provider untuk data source laporan berbasis ObjectBox.
@Riverpod(keepAlive: true)
ReportsObjectboxDataSource reportsObjectboxDataSource(Ref ref) {
  return ReportsObjectboxDataSource();
}

/// Provider untuk source laporan (port).
@Riverpod(keepAlive: true)
ReportsSource reportsSource(Ref ref) {
  return ReportsSourceImpl(ref.watch(reportsObjectboxDataSourceProvider));
}
