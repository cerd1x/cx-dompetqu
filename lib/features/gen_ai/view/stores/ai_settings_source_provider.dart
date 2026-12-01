import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/gen_ai/adapters/datasources/ai_settings_crypto_service.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/ai_settings_local_datasource.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/openrouter_model_remote_datasource.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/ai_settings_source_impl.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/openrouter_model_source_impl.dart';
import 'package:dompetqu/features/gen_ai/core/sources/ai_settings_source.dart';
import 'package:dompetqu/features/gen_ai/core/sources/openrouter_model_source.dart';

part 'generated/ai_settings_source_provider.g.dart';

@Riverpod(keepAlive: true)
AiSettingsSource aiSettingsSource(Ref ref) {
  return AiSettingsSourceImpl(
    ObjectBoxAiSettingsDataSource(),
    AiSettingsCryptoService(
      keyStore: const FlutterSecureStorageAiSettingsKeyStore(),
    ),
  );
}

@Riverpod(keepAlive: true)
OpenRouterModelSource openRouterModelSource(Ref ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return OpenRouterModelSourceImpl(
    HttpOpenRouterModelRemoteDataSource(client),
  );
}
