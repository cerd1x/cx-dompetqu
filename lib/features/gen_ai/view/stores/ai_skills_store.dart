import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/gen_ai/core/model/ai_skill.dart';
import 'package:dompetqu/features/gen_ai/core/model/skill_store_entry.dart';
import 'ai_skills_use_case_provider.dart';

part 'generated/ai_skills_store.g.dart';

@Riverpod(keepAlive: true)
class AiSkillsStore extends _$AiSkillsStore {
  @override
  Future<List<AiSkill>> build() =>
      ref.read(aiSkillsUseCaseProvider).loadAll();

  Future<void> create({
    required String name,
    required String instructions,
  }) async {
    final updated = await ref
        .read(aiSkillsUseCaseProvider)
        .create(name: name, instructions: instructions);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> importFromUrl({
    required String name,
    required String url,
  }) async {
    final updated = await ref
        .read(aiSkillsUseCaseProvider)
        .importFromUrl(name: name, url: url);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  /// Menambahkan skill dari toko skills.sh (mode scrape atau proxy).
  Future<void> importFromStore(SkillStoreEntry entry) async {
    final updated = await ref
        .read(aiSkillsUseCaseProvider)
        .importFromStore(entry);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }

  Future<void> remove(String id) async {
    final updated = await ref.read(aiSkillsUseCaseProvider).remove(id);
    if (!ref.mounted) return;
    state = AsyncValue.data(updated);
  }
}
