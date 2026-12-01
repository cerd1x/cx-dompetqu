import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/gen_ai/adapters/datasources/genkit_ai_chat_source_impl.dart';
import 'package:dompetqu/features/gen_ai/core/sources/ai_chat_source.dart';

final aiChatSourceProvider = Provider<AiChatSource>(
  (ref) => GenkitAiChatSourceImpl(),
  name: 'aiChatSource',
);
