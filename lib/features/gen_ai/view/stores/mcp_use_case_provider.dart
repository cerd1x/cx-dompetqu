import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/gen_ai/core/usecase/mcp_use_case.dart';
import 'package:dompetqu/features/gen_ai/view/stores/mcp_source_provider.dart';

/// Batas komposisi: meng-inject [McpSource] ke [McpUseCase].
final mcpUseCaseProvider = Provider<McpUseCase>((ref) {
  return McpUseCase(ref.watch(mcpSourceProvider));
});
