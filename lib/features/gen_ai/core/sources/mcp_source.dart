import 'package:dompetqu/features/gen_ai/core/model/mcp_server.dart';

abstract interface class McpSource {
  Future<List<McpServer>> loadAll();
  Future<List<McpServer>> add({required String name, required String url});
  Future<List<McpServer>> remove(String id);
}
