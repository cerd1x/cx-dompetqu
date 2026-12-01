import 'package:dompetqu/features/gen_ai/core/model/openrouter_model.dart';
import 'package:dompetqu/features/gen_ai/core/sources/openrouter_model_source.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/openrouter_model_remote_datasource.dart';

class OpenRouterModelSourceImpl implements OpenRouterModelSource {
  const OpenRouterModelSourceImpl(this._remoteDataSource);

  final OpenRouterModelRemoteDataSource _remoteDataSource;

  @override
  Future<List<OpenRouterModel>> loadModels({
    required String baseUrl,
    required String apiKey,
    Map<String, String> headers = const {},
  }) {
    return _remoteDataSource.loadModels(
      baseUrl: baseUrl,
      apiKey: apiKey,
      headers: headers,
    );
  }
}
