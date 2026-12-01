import 'package:dompetqu/features/gen_ai/core/model/mcp_server.dart';
import 'package:dompetqu/features/gen_ai/core/sources/mcp_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Otak fitur server MCP: memuat & memutasi daftar server, dengan penjaga
/// mutasi beruntun (dedupe) milik usecase.
class McpUseCase {
  McpUseCase(this._source);

  final McpSource _source;
  AppLogger get _log => AppLogger.instance;
  bool _mutationInFlight = false;

  Future<List<McpServer>> loadAll() async {
    _log.debug('Memuat server MCP.', tag: 'McpStore');
    try {
      final servers = await _source.loadAll();
      _log.info(
        'Server MCP dimuat.',
        tag: 'McpStore',
        extras: {'serverCount': servers.length},
      );
      return servers;
    } catch (error, stackTrace) {
      _log.error(
        'Gagal memuat server MCP.',
        tag: 'McpStore',
        error: error.runtimeType.toString(),
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<List<McpServer>> add({required String name, required String url}) =>
      _mutate((source) => source.add(name: name, url: url));

  Future<List<McpServer>> remove(String id) =>
      _mutate((source) => source.remove(id));

  Future<List<McpServer>> _mutate(
    Future<List<McpServer>> Function(McpSource source) operation,
  ) async {
    if (_mutationInFlight) {
      _log.warn(
        'Perubahan MCP ditolak karena mutasi lain sedang berjalan.',
        tag: 'McpStore',
      );
      throw StateError('Perubahan MCP sedang diproses.');
    }
    _mutationInFlight = true;
    _log.debug('Memulai perubahan server MCP.', tag: 'McpStore');
    try {
      final updated = await operation(_source);
      _log.info(
        'Perubahan server MCP selesai.',
        tag: 'McpStore',
        extras: {'serverCount': updated.length},
      );
      return updated;
    } catch (error, stackTrace) {
      _log.error(
        'Perubahan server MCP gagal.',
        tag: 'McpStore',
        error: error.runtimeType.toString(),
        stackTrace: stackTrace,
      );
      rethrow;
    } finally {
      _mutationInFlight = false;
    }
  }
}
