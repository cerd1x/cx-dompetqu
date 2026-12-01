import 'package:dompetqu/features/settings/core/model/app_settings.dart';
import 'package:dompetqu/features/settings/core/sources/settings_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Otak fitur pengaturan: memuat & menyimpan preferensi (dark mode, mata uang,
/// indikator FPS) dengan validasi/persistensi lewat [SettingsSource].
class SettingsUseCase {
  const SettingsUseCase(this._source);

  final SettingsSource _source;
  AppLogger get _log => AppLogger.instance;

  Future<AppSettings> load() async {
    try {
      final settings = AppSettings(
        darkMode: await _source.loadDarkMode(),
        currency: await _source.loadCurrency(),
      );
      _log.success('Pengaturan dimuat', tag: 'SettingsStore');
      return settings;
    } catch (e) {
      _log.error('Gagal memuat pengaturan', tag: 'SettingsStore', error: e);
      rethrow;
    }
  }

  Future<AppSettings> saveDarkMode(AppSettings current, bool value) async {
    try {
      await _source.saveDarkMode(value);
      _log.success('Dark mode disimpan: $value', tag: 'SettingsStore');
      return current.copyWith(darkMode: value);
    } catch (e) {
      _log.error('Gagal simpan dark mode', tag: 'SettingsStore', error: e);
      rethrow;
    }
  }

  Future<AppSettings> saveCurrency(AppSettings current, String code) async {
    try {
      await _source.saveCurrency(code);
      _log.success('Mata uang disimpan: $code', tag: 'SettingsStore');
      return current.copyWith(currency: code);
    } catch (e) {
      _log.error('Gagal simpan mata uang', tag: 'SettingsStore', error: e);
      rethrow;
    }
  }

  Future<bool> loadFpsVisible() => _source.loadShowFps();

  Future<bool> saveFpsVisible(bool value) async {
    await _source.saveShowFps(value);
    return value;
  }
}
