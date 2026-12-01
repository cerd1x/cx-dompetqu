// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../exchange_rate_source_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider source yang memakai adapter Frankfurter.
///
/// Ganti adapter cukup di sini (mis. sumber lain yang berbayar/berapi-key).

@ProviderFor(exchangeRateSource)
final exchangeRateSourceProvider = ExchangeRateSourceProvider._();

/// Provider source yang memakai adapter Frankfurter.
///
/// Ganti adapter cukup di sini (mis. sumber lain yang berbayar/berapi-key).

final class ExchangeRateSourceProvider
    extends
        $FunctionalProvider<
          ExchangeRateSource,
          ExchangeRateSource,
          ExchangeRateSource
        >
    with $Provider<ExchangeRateSource> {
  /// Provider source yang memakai adapter Frankfurter.
  ///
  /// Ganti adapter cukup di sini (mis. sumber lain yang berbayar/berapi-key).
  ExchangeRateSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exchangeRateSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exchangeRateSourceHash();

  @$internal
  @override
  $ProviderElement<ExchangeRateSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExchangeRateSource create(Ref ref) {
    return exchangeRateSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExchangeRateSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExchangeRateSource>(value),
    );
  }
}

String _$exchangeRateSourceHash() =>
    r'0630af698309cefc4ddf73a38744190ef90c6ce8';
