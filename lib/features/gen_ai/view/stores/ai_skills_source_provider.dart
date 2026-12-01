import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/gen_ai/view/stores/skill_store_source_provider.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/ai_skill_import_datasource.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/ai_skills_local_datasource.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/local_ai_skills_source_impl.dart';
import 'package:dompetqu/features/gen_ai/core/sources/ai_skills_source.dart';

part 'generated/ai_skills_source_provider.g.dart';

@Riverpod(keepAlive: true)
AiSkillsSource aiSkillsSource(Ref ref) {
  return LocalAiSkillsSourceImpl(
    ref.read(aiSkillsLocalDatasourceProvider),
    ref.read(aiSkillImportDatasourceProvider),
    ref.read(skillStoreSourceProvider),
  );
}
