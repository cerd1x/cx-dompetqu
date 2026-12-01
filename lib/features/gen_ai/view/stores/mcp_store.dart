import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/gen_ai/core/model/mcp_server.dart';
import 'mcp_use_case_provider.dart';

part 'generated/mcp_store.g.dart';

@Riverpod(keepAlive: true)
class McpStore extends _$McpStore {
  @override
  Future<List<McpServer>> build() => ref.read(mcpUseCaseProvider).loadAll();

  Future<void> add({required String name, required String url}) async {
    final updated = await ref
        .read(mcpUseCaseProvider)
        .add(name: name, url: url);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> remove(String id) async {
    final updated = await ref.read(mcpUseCaseProvider).remove(id);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }
}
