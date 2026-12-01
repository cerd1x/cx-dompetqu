// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../finance_overview_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Store gabungan data payment & transaction — panggil usecase lalu tulis state.

@ProviderFor(FinanceOverviewStore)
final financeOverviewStoreProvider = FinanceOverviewStoreProvider._();

/// Store gabungan data payment & transaction — panggil usecase lalu tulis state.
final class FinanceOverviewStoreProvider
    extends $NotifierProvider<FinanceOverviewStore, FinanceOverviewState> {
  /// Store gabungan data payment & transaction — panggil usecase lalu tulis state.
  FinanceOverviewStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeOverviewStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeOverviewStoreHash();

  @$internal
  @override
  FinanceOverviewStore create() => FinanceOverviewStore();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FinanceOverviewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FinanceOverviewState>(value),
    );
  }
}

String _$financeOverviewStoreHash() =>
    r'c6f7b75bc4b3c3fd2286f6b1d982a6ea78ef2c12';

/// Store gabungan data payment & transaction — panggil usecase lalu tulis state.

abstract class _$FinanceOverviewStore extends $Notifier<FinanceOverviewState> {
  FinanceOverviewState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FinanceOverviewState, FinanceOverviewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FinanceOverviewState, FinanceOverviewState>,
              FinanceOverviewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
