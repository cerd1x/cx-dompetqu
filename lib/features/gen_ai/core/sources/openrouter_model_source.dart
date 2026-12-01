import 'package:dompetqu/features/gen_ai/core/model/openrouter_model.dart';

abstract interface class OpenRouterModelSource {
  Future<List<OpenRouterModel>> loadModels({
    required String baseUrl,
    required String apiKey,
    Map<String, String> headers = const {},
  });
}
