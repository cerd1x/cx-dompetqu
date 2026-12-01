import 'package:dompetqu/features/gen_ai/core/model/ai_settings.dart';
import 'package:dompetqu/features/gen_ai/core/model/ai_settings_profile_collection.dart';
import 'package:dompetqu/features/gen_ai/core/sources/ai_settings_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Otak fitur pengaturan AI: memuat/mengubah pengaturan dan CRUD profil.
class AiSettingsUseCase {
  const AiSettingsUseCase(this._source);

  final AiSettingsSource _source;
  AppLogger get _log => AppLogger.instance;

  Future<AiSettings> load() async {
    _log.debug('Memuat pengaturan AI.', tag: 'AiSettingsStore');
    try {
      final settings = await _source.load();
      _log.info(
        'Pengaturan AI dimuat.',
        tag: 'AiSettingsStore',
        extras: {'provider': settings.provider.name},
      );
      return settings;
    } catch (error, stackTrace) {
      _log.error(
        'Gagal memuat pengaturan AI.',
        tag: 'AiSettingsStore',
        error: error.runtimeType.toString(),
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<AiSettings> changeProvider(AiModelProvider provider) async {
    final updated = await _source.changeProvider(provider);
    _log.info(
      'Provider AI diganti.',
      tag: 'AiSettingsStore',
      extras: {'provider': provider.name},
    );
    return updated;
  }

  Future<AiSettings> saveApiKey(AiSettings current, String value) async {
    await _source.saveApiKey(current.provider, value);
    final updated = current.copyWith(apiKey: value);
    await _source.syncActiveProfile(updated);
    _log.info('API key AI disimpan.', tag: 'AiSettingsStore');
    return updated;
  }

  Future<AiSettings> saveModel(AiSettings current, String value) async {
    await _source.saveModel(current.provider, value);
    final updated = current.copyWith(model: value);
    await _source.syncActiveProfile(updated);
    _log.info('Model AI disimpan.', tag: 'AiSettingsStore');
    return updated;
  }

  Future<AiSettings> saveBaseUrl(AiSettings current, String value) async {
    await _source.saveBaseUrl(current.provider, value);
    final updated = current.copyWith(baseUrl: value);
    await _source.syncActiveProfile(updated);
    _log.info('Base URL AI disimpan.', tag: 'AiSettingsStore');
    return updated;
  }

  Future<AiSettings> saveCustomHeaders(
    AiSettings current,
    Map<String, String> headers,
  ) async {
    await _source.saveCustomHeaders(current.provider, headers);
    final updated = current.copyWith(customHeaders: headers);
    await _source.syncActiveProfile(updated);
    _log.info(
      'Custom headers AI disimpan.',
      tag: 'AiSettingsStore',
      extras: {'headerCount': headers.length},
    );
    return updated;
  }

  Future<AiSettings> saveIncludeCustomHeaders(
    AiSettings current,
    bool include,
  ) async {
    await _source.saveIncludeCustomHeaders(current.provider, include);
    final updated = current.copyWith(includeCustomHeaders: include);
    await _source.syncActiveProfile(updated);
    _log.info(
      'Opsi custom headers AI disimpan.',
      tag: 'AiSettingsStore',
      extras: {'enabled': include},
    );
    return updated;
  }

  Future<AiSettings> saveUseCustomModel(
    AiSettings current,
    bool useCustom,
  ) async {
    await _source.saveUseCustomModel(current.provider, useCustom);
    final updated = current.copyWith(useCustomModel: useCustom);
    await _source.syncActiveProfile(updated);
    _log.info(
      'Mode model kustom AI diperbarui.',
      tag: 'AiSettingsStore',
      extras: {'enabled': useCustom},
    );
    return updated;
  }

  Future<AiSettings> saveAiBubbleVisibility(
    AiSettings current,
    bool visible,
  ) async {
    await _source.saveAiBubbleVisibility(visible);
    _log.info(
      'Visibilitas AI Bubble diperbarui.',
      tag: 'AiSettingsStore',
      extras: {'visible': visible},
    );
    return current.copyWith(showAiBubble: visible);
  }

  Future<AiSettingsProfileCollection> loadProfiles() async {
    _log.debug('Memuat profil AI.', tag: 'AiSettingsProfilesStore');
    try {
      final collection = await _source.loadProfiles();
      _log.info(
        'Profil AI dimuat.',
        tag: 'AiSettingsProfilesStore',
        extras: {'profileCount': collection.profiles.length},
      );
      return collection;
    } catch (error, stackTrace) {
      _log.error(
        'Gagal memuat profil AI.',
        tag: 'AiSettingsProfilesStore',
        error: error.runtimeType.toString(),
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<AiSettingsProfileCollection> createProfile(
    String name,
    AiSettings settings,
  ) async {
    final collection = await _source.createProfile(name, settings);
    _log.info(
      'Profil AI dibuat.',
      tag: 'AiSettingsProfilesStore',
      extras: {'profileCount': collection.profiles.length},
    );
    return collection;
  }

  Future<AiSettingsProfileCollection> activateProfile(String profileId) async {
    final collection = await _source.activateProfile(profileId);
    _log.info(
      'Profil AI diaktifkan.',
      tag: 'AiSettingsProfilesStore',
      extras: {'profileCount': collection.profiles.length},
    );
    return collection;
  }

  Future<AiSettingsProfileCollection> updateProfile(
    String profileId,
    AiSettings settings,
  ) async {
    final collection = await _source.updateProfile(profileId, settings);
    _log.info(
      'Profil AI diperbarui.',
      tag: 'AiSettingsProfilesStore',
      extras: {'profileCount': collection.profiles.length},
    );
    return collection;
  }

  Future<AiSettingsProfileCollection> deleteProfile(String profileId) async {
    final collection = await _source.deleteProfile(profileId);
    _log.info(
      'Profil AI dihapus.',
      tag: 'AiSettingsProfilesStore',
      extras: {'profileCount': collection.profiles.length},
    );
    return collection;
  }
}
