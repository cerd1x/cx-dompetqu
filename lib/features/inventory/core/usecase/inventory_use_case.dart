import 'package:dompetqu/features/dashboard/core/sources/home_source.dart';
import 'package:dompetqu/features/inventory/core/model/product.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Hasil memuat daftar produk.
class InventoryLoadResult {
  const InventoryLoadResult(this.items, {this.error});

  final List<Product> items;
  final String? error;
}

/// Hasil satu mutasi produk beserta daftar terbaru.
class InventoryMutationResult {
  const InventoryMutationResult(this.items, {required this.ok, this.error});

  final List<Product> items;
  final bool ok;
  final String? error;
}

/// Otak fitur inventory: load, validasi/orde update, dan pemetaan error.
class InventoryUseCase {
  const InventoryUseCase(this._source);

  final HomeSource _source;
  AppLogger get _log => AppLogger.instance;

  Future<InventoryLoadResult> load() async {
    try {
      final items = await _source.products();
      _log.success(
        'products dimuat (${items.length})',
        tag: 'InventoryStore',
      );
      return InventoryLoadResult(items);
    } catch (e) {
      _log.error('Gagal load inventory', tag: 'InventoryStore', error: e);
      return InventoryLoadResult(const [], error: _msg(e));
    }
  }

  Future<InventoryMutationResult> create(
    List<Product> current, {
    required String name,
    String? description,
    required num price,
    num? capital,
    int stock = 0,
    bool trackStock = false,
  }) async {
    try {
      final created = await _source.createProduct(
        name: name,
        description: description,
        price: price,
        capital: capital,
        stock: stock,
        trackStock: trackStock,
      );
      return InventoryMutationResult([created, ...current], ok: true);
    } catch (e) {
      return InventoryMutationResult(current, ok: false, error: _msg(e));
    }
  }

  Future<InventoryMutationResult> update(
    List<Product> current,
    String id, {
    String? name,
    String? description,
    num? price,
    num? capital,
    int? stock,
    bool? trackStock,
  }) async {
    try {
      final updated = await _source.updateProduct(
        id,
        name: name,
        description: description,
        price: price,
        capital: capital,
        stock: stock,
        trackStock: trackStock,
      );
      return InventoryMutationResult([
        for (final p in current) p.id == id ? updated : p,
      ], ok: true);
    } catch (e) {
      return InventoryMutationResult(current, ok: false, error: _msg(e));
    }
  }

  Future<InventoryMutationResult> remove(List<Product> current, String id) async {
    try {
      final ok = await _source.deleteProduct(id);
      return InventoryMutationResult(
        ok ? current.where((p) => p.id != id).toList() : current,
        ok: ok,
      );
    } catch (e) {
      return InventoryMutationResult(current, ok: false, error: _msg(e));
    }
  }

  static String _msg(Object e) => e is Exception ? e.toString() : '$e';
}
