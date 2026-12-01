import 'package:dompetqu/features/admin_pannel/core/model/disabled_operation.dart';
import 'package:dompetqu/features/admin_pannel/core/sources/killswitch_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Hasil satu operasi kill switch beserta daftar operation terbaru.
class KillswitchMutationResult {
  const KillswitchMutationResult(this.entries, {required this.ok, this.error});

  final List<DisabledOperation> entries;
  final bool ok;
  final String? error;
}

/// Hasil memuat daftar kill switch.
class KillswitchLoadResult {
  const KillswitchLoadResult(this.entries, {this.error});

  final List<DisabledOperation> entries;
  final String? error;
}

/// Otak fitur admin kill switch: guard token admin, pemetaan error REST, dan
/// urutan enable/disable lalu refresh.
class KillswitchUseCase {
  const KillswitchUseCase(this._source);

  final KillswitchSource _source;
  AppLogger get _log => AppLogger.instance;

  bool get hasToken => _source.hasToken;

  Future<KillswitchLoadResult> load() async {
    try {
      final entries = await _source.list();
      return KillswitchLoadResult(entries);
    } catch (e) {
      _log.error(
        'Gagal memuat kill switch',
        tag: 'KillswitchStore',
        error: e,
      );
      return KillswitchLoadResult(const [], error: _msg(e));
    }
  }

  /// Matikan [operation]. Mengembalikan hasil beserta daftar terbaru.
  Future<KillswitchMutationResult> disable(
    String operation, {
    String? reason,
  }) async {
    try {
      await _source.disable(operation, reason: reason);
      _log.warn('Operation dimatikan: $operation', tag: 'KillswitchStore');
      return await _reload();
    } catch (e) {
      _log.error(
        'Gagal mematikan operation: $operation',
        tag: 'KillswitchStore',
        error: e,
      );
      return KillswitchMutationResult(const [], ok: false, error: _msg(e));
    }
  }

  /// Nyalakan kembali [operation]. Mengembalikan hasil beserta daftar terbaru.
  Future<KillswitchMutationResult> enable(String operation) async {
    try {
      await _source.enable(operation);
      _log.info('Operation dihidupkan: $operation', tag: 'KillswitchStore');
      return await _reload();
    } catch (e) {
      _log.error(
        'Gagal menghidupkan operation: $operation',
        tag: 'KillswitchStore',
        error: e,
      );
      return KillswitchMutationResult(const [], ok: false, error: _msg(e));
    }
  }

  Future<KillswitchMutationResult> _reload() async {
    final result = await load();
    return KillswitchMutationResult(
      result.entries,
      ok: result.error == null,
      error: result.error,
    );
  }

  static String _msg(Object e) => e is Exception ? e.toString() : '$e';
}
