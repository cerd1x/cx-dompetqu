import 'package:dompetqu/features/portfolio/adapters/datasources/frankfurter_remote_source.dart';
import 'package:dompetqu/features/portfolio/adapters/datasources/exchange_rate_source_impl.dart';
import 'package:dompetqu/features/portfolio/core/sources/exchange_rate_source.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/exchange_rate_source_provider.g.dart';

/// Provider source yang memakai adapter Frankfurter.
///
/// Ganti adapter cukup di sini (mis. sumber lain yang berbayar/berapi-key).
@Riverpod(keepAlive: true)
ExchangeRateSource exchangeRateSource(Ref ref) =>
    ExchangeRateSourceImpl(FrankfurterExchangeRateRemoteSource());
