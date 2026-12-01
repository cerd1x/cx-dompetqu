import 'package:dompetqu/features/gen_ai/core/model/ai_skill.dart';
import 'package:dompetqu/features/gen_ai/core/model/skill_store_entry.dart';
import 'package:dompetqu/features/gen_ai/core/sources/ai_skills_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Otak fitur skill AI: memuat & memutasi daftar skill, dengan penjaga mutasi
/// beruntun (dedupe) milik usecase.
class AiSkillsUseCase {
  AiSkillsUseCase(this._source);

  final AiSkillsSource _source;
  AppLogger get _log => AppLogger.instance;
  bool _mutationInFlight = false;

  Future<List<AiSkill>> loadAll() async {
    _log.debug('Memuat skill AI.', tag: 'AiSkillsStore');
    try {
      final skills = await _source.loadAll();
      _log.info(
        'Skill AI dimuat.',
        tag: 'AiSkillsStore',
        extras: {'skillCount': skills.length},
      );
      return skills;
    } catch (error, stackTrace) {
      _log.error(
        'Gagal memuat skill AI.',
        tag: 'AiSkillsStore',
        error: error.runtimeType.toString(),
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<List<AiSkill>> create({
    required String name,
    required String instructions,
  }) => _mutate((source) => source.create(name: name, instructions: instructions));

  Future<List<AiSkill>> importFromUrl({
    required String name,
    required String url,
  }) => _mutate((source) => source.importFromUrl(name: name, url: url));

  /// Menambahkan skill dari toko skills.sh (mode scrape atau proxy).
  Future<List<AiSkill>> importFromStore(SkillStoreEntry entry) =>
      _mutate((source) => source.importFromStore(entry));

  Future<List<AiSkill>> remove(String id) =>
      _mutate((source) => source.remove(id));

  Future<List<AiSkill>> _mutate(
    Future<List<AiSkill>> Function(AiSkillsSource source) operation,
  ) async {
    if (_mutationInFlight) {
      _log.warn(
        'Perubahan skill AI ditolak karena mutasi lain sedang berjalan.',
        tag: 'AiSkillsStore',
      );
      throw StateError('Perubahan skill sedang diproses.');
    }
    _mutationInFlight = true;
    _log.debug('Memulai perubahan skill AI.', tag: 'AiSkillsStore');
    try {
      final updated = await operation(_source);
      _log.info(
        'Perubahan skill AI selesai.',
        tag: 'AiSkillsStore',
        extras: {'skillCount': updated.length},
      );
      return updated;
    } catch (error, stackTrace) {
      _log.error(
        'Perubahan skill AI gagal.',
        tag: 'AiSkillsStore',
        error: error.runtimeType.toString(),
        stackTrace: stackTrace,
      );
      rethrow;
    } finally {
      _mutationInFlight = false;
    }
  }
}
