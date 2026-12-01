import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/assets/adapters/datasources/assets_remote_source.dart';
import 'package:dompetqu/features/contacts/adapters/datasources/contacts_remote_source.dart';
import 'package:dompetqu/features/inventory/adapters/datasources/inventory_remote_source.dart';
import 'package:dompetqu/features/dashboard/adapters/datasources/home_source_impl.dart';
import 'package:dompetqu/features/statistics/adapters/datasources/statistics_remote_source.dart';
import 'package:dompetqu/features/transactions/adapters/datasources/transactions_remote_source.dart';
import 'package:dompetqu/features/dashboard/core/sources/home_source.dart';

final homeSourceProvider = Provider<HomeSource>((ref) {
  return HomeSourceImpl(
    ref.watch(assetsRemoteSourceProvider),
    ref.watch(contactsRemoteSourceProvider),
    ref.watch(inventoryRemoteSourceProvider),
    ref.watch(statisticsRemoteSourceProvider),
    ref.watch(transactionsRemoteSourceProvider),
  );
});
