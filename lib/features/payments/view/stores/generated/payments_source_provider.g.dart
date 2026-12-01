// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../payments_source_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// DI port payment — memakai generator agar nama provider konsisten dengan
/// fitur lain. `keepAlive` dipertahankan seperti provider manual sebelumnya:
/// source hanya membungkus `paymentsRemoteSourceProvider` (juga keepAlive)
/// dan tidak menyimpan state, jadi tidak perlu dibangun ulang tiap layar.

@ProviderFor(paymentsSource)
final paymentsSourceProvider = PaymentsSourceProvider._();

/// DI port payment — memakai generator agar nama provider konsisten dengan
/// fitur lain. `keepAlive` dipertahankan seperti provider manual sebelumnya:
/// source hanya membungkus `paymentsRemoteSourceProvider` (juga keepAlive)
/// dan tidak menyimpan state, jadi tidak perlu dibangun ulang tiap layar.

final class PaymentsSourceProvider
    extends $FunctionalProvider<PaymentsSource, PaymentsSource, PaymentsSource>
    with $Provider<PaymentsSource> {
  /// DI port payment — memakai generator agar nama provider konsisten dengan
  /// fitur lain. `keepAlive` dipertahankan seperti provider manual sebelumnya:
  /// source hanya membungkus `paymentsRemoteSourceProvider` (juga keepAlive)
  /// dan tidak menyimpan state, jadi tidak perlu dibangun ulang tiap layar.
  PaymentsSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'paymentsSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$paymentsSourceHash();

  @$internal
  @override
  $ProviderElement<PaymentsSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PaymentsSource create(Ref ref) {
    return paymentsSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PaymentsSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PaymentsSource>(value),
    );
  }
}

String _$paymentsSourceHash() => r'08f43cd7917abf9c3f45cd738e433773f74d3503';
