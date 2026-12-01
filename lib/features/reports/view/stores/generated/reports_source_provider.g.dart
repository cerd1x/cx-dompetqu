// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../reports_source_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider untuk data source laporan berbasis ObjectBox.

@ProviderFor(reportsObjectboxDataSource)
final reportsObjectboxDataSourceProvider =
    ReportsObjectboxDataSourceProvider._();

/// Provider untuk data source laporan berbasis ObjectBox.

final class ReportsObjectboxDataSourceProvider
    extends
        $FunctionalProvider<
          ReportsObjectboxDataSource,
          ReportsObjectboxDataSource,
          ReportsObjectboxDataSource
        >
    with $Provider<ReportsObjectboxDataSource> {
  /// Provider untuk data source laporan berbasis ObjectBox.
  ReportsObjectboxDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportsObjectboxDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportsObjectboxDataSourceHash();

  @$internal
  @override
  $ProviderElement<ReportsObjectboxDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReportsObjectboxDataSource create(Ref ref) {
    return reportsObjectboxDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReportsObjectboxDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReportsObjectboxDataSource>(value),
    );
  }
}

String _$reportsObjectboxDataSourceHash() =>
    r'94763e28dad983acbdda158902df490efa32d460';

/// Provider untuk source laporan (port).

@ProviderFor(reportsSource)
final reportsSourceProvider = ReportsSourceProvider._();

/// Provider untuk source laporan (port).

final class ReportsSourceProvider
    extends $FunctionalProvider<ReportsSource, ReportsSource, ReportsSource>
    with $Provider<ReportsSource> {
  /// Provider untuk source laporan (port).
  ReportsSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportsSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportsSourceHash();

  @$internal
  @override
  $ProviderElement<ReportsSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReportsSource create(Ref ref) {
    return reportsSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReportsSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReportsSource>(value),
    );
  }
}

String _$reportsSourceHash() => r'f5008820847bb1fa2b57f16574669e91b2d7aacf';
