import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/settings/adapters/datasources/settings_local_datasource.dart';
import 'package:dompetqu/features/settings/adapters/datasources/settings_source_impl.dart';
import 'package:dompetqu/features/settings/core/sources/settings_source.dart';

final settingsSourceProvider = Provider<SettingsSource>((ref) {
  return SettingsSourceImpl(const ObjectBoxSettingsDataSource());
});
