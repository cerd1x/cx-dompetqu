// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../app_lock_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Store untuk state app lock — hanya memanggil usecase lalu menulis state.

@ProviderFor(AppLockStore)
final appLockStoreProvider = AppLockStoreProvider._();

/// Store untuk state app lock — hanya memanggil usecase lalu menulis state.
final class AppLockStoreProvider
    extends $AsyncNotifierProvider<AppLockStore, AppLockState> {
  /// Store untuk state app lock — hanya memanggil usecase lalu menulis state.
  AppLockStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLockStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLockStoreHash();

  @$internal
  @override
  AppLockStore create() => AppLockStore();
}

String _$appLockStoreHash() => r'9fa24621c3bbf7378dfcd4dec84f9678b6df798a';

/// Store untuk state app lock — hanya memanggil usecase lalu menulis state.

abstract class _$AppLockStore extends $AsyncNotifier<AppLockState> {
  FutureOr<AppLockState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AppLockState>, AppLockState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AppLockState>, AppLockState>,
              AsyncValue<AppLockState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
