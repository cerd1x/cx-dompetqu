import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/inventory/core/model/product.dart';
import 'package:dompetqu/features/auth/view/stores/session_store.dart';

import 'inventory_use_case_provider.dart';

part 'generated/inventory_store.g.dart';

/// State inventory — padanan `inventoryStore` di web.
class InventoryState {
  const InventoryState({
    this.items = const [],
    this.loading = true,
    this.error,
    this.searchQuery = '',
  });

  final List<Product> items;
  final bool loading;
  final String? error;
  final String searchQuery;

  List<Product> get filtered {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  int get totalItems => items.length;

  /// Total nilai harga jual (padanan `totalValue` di web).
  num get totalValue => items.fold<num>(0, (sum, p) => sum + p.price);

  /// Estimasi pendapatan (harga jual - modal).
  num get estimateRevenue =>
      items.fold<num>(0, (sum, p) => sum + (p.price - (p.capital ?? 0)));

  InventoryState copyWith({
    List<Product>? items,
    bool? loading,
    String? error,
    String? searchQuery,
  }) => InventoryState(
    items: items ?? this.items,
    loading: loading ?? this.loading,
    error: error ?? this.error,
    searchQuery: searchQuery ?? this.searchQuery,
  );
}

@Riverpod(keepAlive: true)
class InventoryStore extends _$InventoryStore {
  @override
  InventoryState build() {
    // Defer ke microtask: membaca `state` di dalam `build()` (riverpod 3)
    // melempar "uninitialized provider". Auto-load hanya setelah sesi
    // terautentikasi — reload setelah sign-in ditangani bootstrap.
    Future.microtask(() {
      if (ref.mounted && ref.read(sessionStoreProvider).isAuthenticated) {
        load();
      }
    });
    return const InventoryState();
  }

  Future<void>? _inFlight;

  /// Load produk dari server. Fire-and-forget — tidak memblokir frame.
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
    final result = await ref.read(inventoryUseCaseProvider).load();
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
    String? description,
    required num price,
    num? capital,
    int stock = 0,
    bool trackStock = false,
  }) async {
    final result = await ref
        .read(inventoryUseCaseProvider)
        .create(
          state.items,
          name: name,
          description: description,
          price: price,
          capital: capital,
          stock: stock,
          trackStock: trackStock,
        );
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }

  Future<bool> update(
    String id, {
    String? name,
    String? description,
    num? price,
    num? capital,
    int? stock,
    bool? trackStock,
  }) async {
    final result = await ref
        .read(inventoryUseCaseProvider)
        .update(
          state.items,
          id,
          name: name,
          description: description,
          price: price,
          capital: capital,
          stock: stock,
          trackStock: trackStock,
        );
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }

  Future<bool> remove(String id) async {
    final result = await ref
        .read(inventoryUseCaseProvider)
        .remove(state.items, id);
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }
}
