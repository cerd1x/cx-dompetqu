import 'package:dompetqu/features/assets/core/model/asset.dart';
import 'package:dompetqu/features/assets/core/model/asset_mutation.dart';
import 'package:dompetqu/features/dashboard/core/sources/home_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Hasil memuat daftar aset.
class AssetsLoadResult {
  const AssetsLoadResult(this.items, {this.error});

  final List<Asset> items;
  final String? error;
}

/// Hasil satu operasi mutasi aset beserta daftar terbaru.
class AssetsMutationResult {
  const AssetsMutationResult(this.items, {required this.ok, this.error});

  final List<Asset> items;
  final bool ok;
  final String? error;
}

/// Otak fitur aset: gate sesi, dedupe load, pemetaan error, dan orkestrasi
/// create/update/remove/addBalance/swap serta urutan update daftar.
class AssetsUseCase {
  const AssetsUseCase(this._source);

  final HomeSource _source;
  AppLogger get _log => AppLogger.instance;

  Future<AssetsLoadResult> load() async {
    try {
      final items = await _source.assets();
      _log.success('assets dimuat (${items.length})', tag: 'AssetsStore');
      return AssetsLoadResult(items);
    } catch (e) {
      _log.error('Gagal load aset', tag: 'AssetsStore', error: e);
      return AssetsLoadResult(const [], error: _msg(e));
    }
  }

  Future<AssetsMutationResult> create(
    List<Asset> current, {
    required String name,
    required String type,
    required String balance,
  }) async {
    try {
      final created = await _source.createAsset(
        name: name,
        type: type,
        balance: balance,
      );
      return AssetsMutationResult([created, ...current], ok: true);
    } catch (e) {
      _log.error('Gagal create asset', tag: 'AssetsStore', error: e);
      return AssetsMutationResult(current, ok: false, error: _msg(e));
    }
  }

  Future<AssetsMutationResult> update(
    List<Asset> current,
    String id, {
    String? name,
    String? type,
    String? balance,
  }) async {
    try {
      final updated = await _source.updateAsset(
        id,
        name: name,
        type: type,
        balance: balance,
      );
      return AssetsMutationResult([
        for (final a in current) a.id == id ? updated : a,
      ], ok: true);
    } catch (e) {
      _log.error('Gagal update asset', tag: 'AssetsStore', error: e);
      return AssetsMutationResult(current, ok: false, error: _msg(e));
    }
  }

  Future<AssetsMutationResult> remove(List<Asset> current, String name) async {
    try {
      final ok = await _source.deleteAsset(name);
      return AssetsMutationResult(
        ok ? current.where((a) => a.name != name).toList() : current,
        ok: ok,
      );
    } catch (e) {
      _log.error('Gagal hapus asset', tag: 'AssetsStore', error: e);
      return AssetsMutationResult(current, ok: false, error: _msg(e));
    }
  }

  Future<AssetsMutationResult> addBalance(
    List<Asset> current,
    String assetId,
    String amount,
  ) async {
    try {
      final updated = await _source.addBalance(assetId, amount);
      return AssetsMutationResult([
        for (final a in current) a.id == assetId ? updated : a,
      ], ok: true);
    } catch (e) {
      _log.error('Gagal add balance asset', tag: 'AssetsStore', error: e);
      return AssetsMutationResult(current, ok: false, error: _msg(e));
    }
  }

  Future<AssetsMutationResult> swapBalance(
    List<Asset> current,
    String fromAssetId,
    String toAssetId,
    String amount,
  ) async {
    try {
      final result = await _source.swapBalance(
        fromAssetId,
        toAssetId,
        amount,
      );
      return AssetsMutationResult([
        for (final a in current)
          if (a.id == result.from.id)
            result.from
          else if (a.id == result.to.id)
            result.to
          else
            a,
      ], ok: true);
    } catch (e) {
      _log.error('Gagal swap balance asset', tag: 'AssetsStore', error: e);
      return AssetsMutationResult(current, ok: false, error: _msg(e));
    }
  }

  Future<List<AssetMutation>> mutations(String assetId) =>
      _source.assetMutations(assetId);

  static String _msg(Object e) => e is Exception ? e.toString() : '$e';
}
