import 'package:get_it/get_it.dart';
import 'package:dompetqu/infra/database/objectbox_database.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/ai_settings_crypto_service.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/ai_settings_local_datasource.dart';
import 'package:dompetqu/features/gen_ai/adapters/datasources/ai_settings_source_impl.dart';
import 'package:dompetqu/features/gen_ai/core/model/ai_settings.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryKeyStore implements AiSettingsSecretKeyStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }
}

/// Membuat source di atas ObjectBox in-memory kosong — meniru kondisi nyata
/// saat pengguna menyimpan profil pertama kali.
AiSettingsSourceImpl _source() => AiSettingsSourceImpl(
  ObjectBoxAiSettingsDataSource(),
  AiSettingsCryptoService(keyStore: _MemoryKeyStore()),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await ObjectBoxDatabase.createInMemory();
  });

  group('AiSettingsSource profil', () {
    setUp(() async {
      // Reset ObjectBox in-memory store between tests.
      final db = GetIt.instance.get<ObjectBoxDatabase>();
      db.aiProfileBox.removeAll();
      db.aiProviderSettingBox.removeAll();
      db.aiSettingsMetaBox.removeAll();
    });

    test(
      'createProfile menyimpan profil pertama pada penyimpanan kosong',
      () async {
        final source = _source();

        final collection = await source.createProfile(
          'OpenRouter pribadi',
          const AiSettings(
            provider: AiModelProvider.openAi,
            apiKey: 'test-key',
            model: 'gpt-5-mini',
            baseUrl: 'https://api.openai.com/v1',
          ),
        );

        expect(collection.profiles, hasLength(1));
        expect(collection.profiles.single.name, 'OpenRouter pribadi');
        expect(collection.activeProfileId, collection.profiles.single.id);
      },
    );

    test(
      'pengaturan lama dengan API key dimigrasikan ke profil Default',
      () async {
        // Legacy migration test — set raw provider setting in ObjectBox.
        final ds = ObjectBoxAiSettingsDataSource();
        await ds.saveProvider(AiModelProvider.openAi);
        await ds.saveApiKey(AiModelProvider.openAi, 'legacy-key');
        await ds.saveModel(AiModelProvider.openAi, 'gpt-5');
        final source = _source();

        final collection = await source.loadProfiles();

        expect(collection.profiles, hasLength(1));
        expect(collection.profiles.single.name, 'Default');
        expect(collection.profiles.single.apiKey, 'legacy-key');
        expect(collection.activeProfileId, collection.profiles.single.id);
      },
    );

    test(
      'tidak membuat ulang profil Default setelah semua profil dihapus',
      () async {
        // Seed legacy data.
        final ds = ObjectBoxAiSettingsDataSource();
        await ds.saveProvider(AiModelProvider.openAi);
        await ds.saveApiKey(AiModelProvider.openAi, 'legacy-key');
        final source = _source();
        final initial = await source.loadProfiles();

        final emptied = await source.deleteProfile(
          initial.profiles.single.id,
        );

        expect(emptied.profiles, isEmpty);
        expect(emptied.activeProfileId, isNull);
      },
    );

    test(
      'konfigurasi yang diisi setelah pembukaan pertama jadi profil Default',
      () async {
        final source = _source();
        expect((await source.loadProfiles()).profiles, isEmpty);

        final dataSource = ObjectBoxAiSettingsDataSource();
        await dataSource.saveProvider(AiModelProvider.openAi);
        await dataSource.saveApiKey(AiModelProvider.openAi, 'later-key');

        final collection = await source.loadProfiles();

        expect(collection.profiles, hasLength(1));
        expect(collection.profiles.single.name, 'Default');
        expect(collection.profiles.single.apiKey, 'later-key');
      },
    );

    test('profil bertahan setelah dibaca ulang dan bisa dihapus', () async {
      final source = _source();
      await source.createProfile(
        'Profil A',
        const AiSettings(provider: AiModelProvider.ollama, model: 'llama3.2'),
      );
      await source.createProfile(
        'Profil B',
        const AiSettings(provider: AiModelProvider.anthropic),
      );

      final loaded = await source.loadProfiles();
      expect(loaded.profiles.map((profile) => profile.name), [
        'Profil A',
        'Profil B',
      ]);

      final deleted = await source.deleteProfile(loaded.profiles.first.id);
      expect(deleted.profiles.map((profile) => profile.name), ['Profil B']);
      expect(deleted.activeProfileId, loaded.profiles.last.id);
    });

    test('menghapus semua profil lalu menyimpan lagi tetap berhasil', () async {
      final source = _source();
      final created = await source.createProfile(
        'Sementara',
        const AiSettings(provider: AiModelProvider.googleAi),
      );

      final emptied = await source.deleteProfile(
        created.profiles.single.id,
      );
      expect(emptied.profiles, isEmpty);
      expect(emptied.activeProfileId, isNull);

      final again = await source.createProfile(
        'Setelah kosong',
        const AiSettings(provider: AiModelProvider.googleAi),
      );
      expect(again.profiles.single.name, 'Setelah kosong');
    });

    test('activateProfile mengembalikan pengaturan profil terpilih', () async {
      final source = _source();
      await source.createProfile(
        'Profil A',
        const AiSettings(
          provider: AiModelProvider.openAi,
          model: 'gpt-5',
          apiKey: 'key-a',
        ),
      );
      final second = await source.createProfile(
        'Profil B',
        const AiSettings(
          provider: AiModelProvider.ollama,
          model: 'qwen2.5',
          baseUrl: 'http://localhost:11434/v1',
        ),
      );

      final target = second.profiles.first;
      await source.activateProfile(target.id);
      final settings = await source.load();

      expect(settings.provider, AiModelProvider.openAi);
      expect(settings.model, 'gpt-5');
      expect(settings.apiKey, 'key-a');
    });

    test(
      'updateProfile mempertahankan nama dan mengganti pengaturan profil',
      () async {
        final source = _source();
        final created = await source.createProfile(
          'Profil awal',
          const AiSettings(apiKey: 'old-key'),
        );

        final updated = await source.updateProfile(
          created.profiles.single.id,
          const AiSettings(
            provider: AiModelProvider.anthropic,
            apiKey: 'new-key',
            model: 'claude-sonnet-4-5',
          ),
        );

        expect(updated.profiles.single.name, 'Profil awal');
        expect(updated.profiles.single.provider, AiModelProvider.anthropic);
        expect(updated.profiles.single.apiKey, 'new-key');
        expect(updated.activeProfileId, created.activeProfileId);
      },
    );
  });
}
