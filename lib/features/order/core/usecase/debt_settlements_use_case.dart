import 'package:dompetqu/features/order/core/sources/debt_settlements_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Status pelunasan satu utang — dipakai untuk menandai lunas/tunggakan.
enum DebtStatus { outstanding, settled }

/// Otak fitur pelunasan utang lokal: muat, tandai lunas, batalkan, dan
/// status turunan. Pelunasan dicatat di `SharedPreferences` karena GraphQL
/// tidak menyediakan flag "lunas" pada transaksi.
class DebtSettlementsUseCase {
  const DebtSettlementsUseCase(this._source);

  final DebtSettlementsSource _source;
  AppLogger get _log => AppLogger.instance;

  Future<Set<String>> load() async {
    try {
      final stored = await _source.load();
      _log.success(
        'Debt settlements dimuat (${stored.length})',
        tag: 'DebtSettlements',
      );
      return stored;
    } catch (e) {
      _log.error(
        'Gagal load debt settlements',
        tag: 'DebtSettlements',
        error: e,
      );
      rethrow;
    }
  }

  /// Status [transactionId] berdasarkan himpunan [settled].
  DebtStatus statusOf(Set<String> settled, String transactionId) =>
      settled.contains(transactionId)
      ? DebtStatus.settled
      : DebtStatus.outstanding;

  bool isSettled(Set<String> settled, String transactionId) =>
      settled.contains(transactionId);

  /// Tambahkan [transactionId] ke himpunan pelunasan lalu simpan.
  Future<Set<String>> markSettled(
    Set<String> settled,
    String transactionId,
  ) async {
    if (settled.contains(transactionId)) return settled;
    final next = {...settled, transactionId};
    await _persist(next, 'settle');
    _log.success(
      'Utang ditandai lunas',
      tag: 'DebtSettlements',
      extras: {'txId': transactionId},
    );
    return next;
  }

  /// Hapus [transactionId] dari himpunan pelunasan lalu simpan.
  Future<Set<String>> revert(Set<String> settled, String transactionId) async {
    if (!settled.contains(transactionId)) return settled;
    final next = {...settled}..remove(transactionId);
    await _persist(next, 'revert');
    _log.info(
      'Status lunas utang dibatalkan',
      tag: 'DebtSettlements',
      extras: {'txId': transactionId},
    );
    return next;
  }

  Future<void> _persist(Set<String> next, String action) async {
    try {
      await _source.save(next);
    } catch (e) {
      _log.error(
        'Gagal simpan debt settlements ($action)',
        tag: 'DebtSettlements',
        error: e,
      );
      rethrow;
    }
  }
}
