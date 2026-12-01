import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/assets/core/model/asset.dart';
import 'package:dompetqu/features/auth/view/stores/session_store.dart';
import 'package:dompetqu/features/transactions/view/stores/transactions_store.dart';

import 'assets_use_case_provider.dart';

part 'generated/assets_store.freezed.dart';
part 'generated/assets_store.g.dart';

/// State aset — padanan `assetStore` di web.
@freezed
abstract class AssetsState with _$AssetsState {
  const factory AssetsState({
    @Default(<Asset>[]) List<Asset> items,
    @Default(true) bool loading,
    String? error,
    @Default('') String searchQuery,
  }) = _AssetsState;

  /// Diperlukan agar getter custom di bawah ikut di-generate.
  const AssetsState._();

  /// Daftar aset yang cocok dengan [searchQuery] (nama atau tipe).
  List<Asset> get filtered {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((a) {
      return a.name.toLowerCase().contains(q) ||
          a.type.toLowerCase().contains(q);
    }).toList();
  }
}

@Riverpod(keepAlive: true)
class AssetsStore extends _$AssetsStore {
  @override
  AssetsState build() {
    // Defer ke microtask: membaca `state` di dalam `build()` (riverpod 3)
    // melempar "uninitialized provider". Auto-load hanya setelah sesi
    // terautentikasi — query tanpa cookie membuat backend menolak dan error
    // basi menempel di state (keepAlive).
    Future.microtask(() {
      if (ref.mounted && ref.read(sessionStoreProvider).isAuthenticated) {
        load();
      }
    });
    return const AssetsState();
  }

  Future<void>? _inFlight;

  /// Load aset dari server. Fire-and-forget — tidak memblokir frame.
  ///
  /// Panggilan beruntun saat startup di-dedupe: jika sudah ada load berjalan,
  /// panggilan berikut menunggu load tersebut tanpa mengirim query ganda.
  Future<void> load() {
    final pending = _inFlight;
    if (pending != null) return pending;
    state = state.copyWith(loading: true, error: null);
    final future = _fetch();
    _inFlight = future;
    future.whenComplete(() {
      if (_inFlight == future) _inFlight = null;
    });
    return future;
  }

  Future<void> _fetch() async {
    final result = await ref.read(assetsUseCaseProvider).load();
    if (!ref.mounted) return;
    state = state.copyWith(
      items: result.items,
      loading: false,
      error: result.error,
    );
  }

  void setSearch(String query) => state = state.copyWith(searchQuery: query);

  Future<bool> create({
    required String name,
    required String type,
    required String balance,
  }) async {
    final result = await ref
        .read(assetsUseCaseProvider)
        .create(state.items, name: name, type: type, balance: balance);
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }

  Future<bool> update(
    String id, {
    String? name,
    String? type,
    String? balance,
  }) async {
    final result = await ref
        .read(assetsUseCaseProvider)
        .update(state.items, id, name: name, type: type, balance: balance);
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }

  Future<bool> remove(String name) async {
    final result = await ref
        .read(assetsUseCaseProvider)
        .remove(state.items, name);
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }

  Future<bool> addBalance(String assetId, String amount) async {
    final result = await ref
        .read(assetsUseCaseProvider)
        .addBalance(state.items, assetId, amount);
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }

  Future<bool> swapBalance(
    String fromAssetId,
    String toAssetId,
    String amount,
  ) async {
    final result = await ref
        .read(assetsUseCaseProvider)
        .swapBalance(state.items, fromAssetId, toAssetId, amount);
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    if (result.ok) ref.invalidate(transactionsStoreProvider);
    return result.ok;
  }
}
