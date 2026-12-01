import 'package:dompetqu/features/reports/core/sources/reports_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';
import 'package:dompetqu/infra/logger/log_level.dart';
import 'package:dompetqu/infra/logger/log_record.dart';

/// Otak fitur reports: agregasi log, filter level/query, dan pengiriman
/// snapshot ke backend.
class ReportsUseCase {
  const ReportsUseCase(this._source);

  final ReportsSource _source;
  AppLogger get _log => AppLogger.instance;

  List<LogRecord> latest(int maxRecords) => _log.latest(maxRecords);

  /// Saring [records] berdasarkan [level] dan [query] (case-insensitive pada
  /// baris/tag).
  List<LogRecord> filter(
    List<LogRecord> records, {
    LogLevel? level,
    String query = '',
  }) {
    var filtered = records;
    if (level != null) {
      filtered = filtered.where((r) => r.level == level).toList();
    }
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return filtered;
    return filtered.where((r) {
      return r.line.toLowerCase().contains(q) ||
          (r.tag?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  /// Kirim snapshot log ke backend. Mengembalikan `null` bila sukses, atau
  /// pesan error bila gagal.
  Future<String?> submit({
    required String message,
    required String appVersion,
  }) async {
    try {
      await _source.submit(
        message: message,
        logs: _log.exportJson(),
        appVersion: appVersion,
      );
      _log.info('Laporan terkirim.', tag: 'Reports');
      return null;
    } on Exception catch (e) {
      _log.error('Gagal mengirim laporan.', error: e, tag: 'Reports');
      return e.toString();
    }
  }

  void clear() => _log.clear();
}
