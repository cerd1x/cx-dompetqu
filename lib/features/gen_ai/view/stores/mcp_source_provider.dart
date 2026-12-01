import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/gen_ai/adapters/datasources/mcp_local_datasource.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/local_mcp_source_impl.dart';
import 'package:dompetqu/features/gen_ai/core/sources/mcp_source.dart';

part 'generated/mcp_source_provider.g.dart';

@Riverpod(keepAlive: true)
McpSource mcpSource(Ref ref) {
  return LocalMcpSourceImpl(ref.read(mcpLocalDatasourceProvider));
}
