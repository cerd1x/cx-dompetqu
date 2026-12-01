# Prompt: Rekonstruksi Struktur per-Fitur

**`domain` → `core`, `repository` → `source`, dan sentralisasi logika bisnis ke `usecase`**

> Dokumen ini adalah instruksi kerja untuk coding agent di repo Flutter
> `cx-dompetqu`. Baca seluruh dokumen sebelum mulai. Kerjakan per fase, satu
> batch per fase, dan berhenti untuk melapor setelah setiap gate.

---

## Daftar Isi

0. [Peran & aturan kerja](#0-peran--aturan-kerja)
1. [Tujuan (keadaan akhir)](#1-tujuan-keadaan-akhir)
2. [Fakta hasil audit (baseline)](#2-fakta-hasil-audit-baseline)
3. [Keputusan final](#3-keputusan-final)
4. [Spesifikasi target per fitur](#4-spesifikasi-target-per-fitur)
5. [Aturan penamaan](#5-aturan-penamaan)
6. [Peta migrasi](#6-peta-migrasi)
7. [Kasus khusus](#7-kasus-khusus)
8. [Aturan rewrite import](#8-aturan-rewrite-import)
9. [Fase eksekusi & gate](#9-fase-eksekusi--gate)
10. [Larangan (guardrails)](#10-larangan-guardrails)
11. [Definisi selesai (acceptance)](#11-definisi-selesai-acceptance)
12. [Catatan penutup](#12-catatan-penutup)

---

## 0. Peran & aturan kerja

### 0.1 Peran

Anda adalah coding agent di repo Flutter `cx-dompetqu` (Hexagonal Architecture,
Riverpod 3 codegen, Freezed 4).

Tugas terdiri dari dua bagian, dikerjakan **berurutan**:

1. **Refactor struktur folder dan penamaan** di `lib/features/**`.
2. **Memindahkan seluruh logika bisnis ke `core/usecase/`** sehingga store
   hanya memanggil usecase lalu menulis state.

Ini **bukan** perubahan perilaku fitur. Bila ragu antara "perbaikan" dan
"perubahan perilaku", pilih yang paling konservatif dan laporkan.

### 0.2 Aturan kerja yang tidak bisa ditawar (dari `AGENTS.md`)

- Tampilkan setiap command sebelum dijalankan, lalu tunggu konfirmasi user.
- Jalankan command **satu per satu**, jangan menggabungkan beberapa command.
- Jangan pernah menjalankan `build_runner`; codegen dijalankan oleh user.
- Jangan mengedit file `generated/`, `*.freezed.dart`, atau `*.g.dart`.
- Jangan mengubah perilaku, kontrak GraphQL/backend, build/run/deploy, dan
  jangan melakukan commit/push.
- Satu fase = satu batch perubahan. Setelah fase selesai, jalankan gate yang
  ditentukan, berhenti, lalu laporkan hasilnya sebelum lanjut.

### 0.3 Format laporan per fase

Setiap akhir fase, laporkan:

- file yang dipindah / dihapus / dibuat;
- simbol yang di-rename;
- hasil gate (`grep` / `find` / `analyze`) — sertakan **angka**, bukan hanya "oke";
- hal yang masih perlu keputusan user (mis. codegen, `flutter test`).

---

## 1. Tujuan (keadaan akhir)

Setiap fitur memiliki inti (`core/`) berisi **model, port, dan usecase**;
implementasi teknis tetap di `adapters/`; UI tetap di `view/`. Istilah
"repository" diganti "source" agar konsisten dengan konsep _data source_.

Tiga keputusan inti:

1. **Satu tempat model.** `adapters/models/` dihapus; isinya di-merge ke model
   domain di `core/model/` yang sudah Freezed. Satu konsep = satu kelas dengan
   `fromJson`/`toJson` dari Freezed + json_serializable. Tidak ada kelas kembar
   (`Asset` domain vs `Asset` data model).
2. **Satu tempat konversi.** `adapters/mappers/` dihapus; mapper `data.X →
   domain.X` tidak punya pekerjaan lagi setelah model melebur. Konversi yang
   benar-benar diperlukan menempel di file model yang sama.
3. **Satu otak per fitur.** `core/usecase/` adalah satu-satunya tempat logika
   bisnis, validasi domain, orkestrasi, dan pemetaan error. Store hanya
   memanggil usecase lalu menulis hasilnya ke state. Implementasi port
   `core/sources/` diletakkan **langsung di `adapters/datasources/` yang sudah
   ada** — jangan membuat folder baru.

**Alur wajib:**

```
view/store  →  core/usecase  →  core/sources (port)  ←  adapters/datasources (impl)
```

Store **tidak** boleh melompat langsung ke `core/sources` atau `adapters/`.

---

## 2. Fakta hasil audit (baseline)

Angka berikut adalah kondisi saat audit. Perbarui angka gate berdasarkan
kondisi aktual bila ada file baru dibuat sejak audit.

| Metrik                                                      | Jumlah                      |
| ----------------------------------------------------------- | --------------------------- |
| File di `lib/features/*/domain/**`                          | 75 (25 generated)           |
| Interface di `domain/repositories/`                         | 18                          |
| Implementasi di `adapters/repositories/`                    | 18                          |
| Occurrence `domain/models`                                  | 181 di 114 file             |
| Occurrence `adapters/models`                                | 57 di 28 file               |
| File `adapters/models/*.dart`                               | 15 (8 fitur)                |
| **Tabrakan nama file** `domain/models` vs `adapters/models` | **12**                      |
| File `adapters/mappers/*.dart`                              | 3 (auth, dashboard, gen_ai) |
| Occurrence `adapters/mappers`                               | 4 di 4 file (import)        |
| Occurrence `domain/repositories`                            | 45 di 43 file               |
| Occurrence `adapters/repositories`                          | 18 di 17 file               |
| Occurrence `domain/usecases`                                | 2 di 2 file                 |
| Occurrence kata `Repository` (path + simbol)                | 380 di 96 file              |
| Store yang mengimpor `adapters/repositories`                | 16 file                     |
| Store yang mengimpor `adapters/datasources`                 | 7 file (gen_ai)             |
| File `*_store.dart`                                         | 23                          |
| Fitur yang sudah punya usecase                              | 2 (`auth`, `statistics`)    |

---

## 3. Keputusan final

Sudah dikonfirmasi user — **jangan ditanya lagi**.

1. `domain/models/` → `core/model/` (singular), termasuk subfolder `generated/`.
   `adapters/models/` **dihapus**; isinya di-merge ke `core/model/` (§4.3, §6.0).
   Satu model hanya punya satu kelas Freezed + `fromJson`/`toJson`. Field model
   domain lama dipertahankan.
2. `domain/repositories/` → `core/sources/`; kelas `XRepository` → `XSource`.
   Implementasi port menjadi `adapters/datasources/<x>_source_impl.dart`; kelas
   `XRepositoryImpl` → `XSourceImpl`.
3. Nama **folder, file, kelas, dan simbol provider** ikut di-rename.
   `adapters/models/` **dan** `adapters/mappers/` dihapus; model beserta
   konversinya hidup di file yang sama di `core/model/`.
4. Nama yang sudah "salah" (`admin_pannel`, `KillswitchControllScreen`)
   dipertahankan apa adanya.
5. **`core/usecase/` adalah satu-satunya tempat logika bisnis.** Store hanya
   memanggil method usecase lalu menyimpan hasilnya ke state — tanpa aturan
   bisnis, validasi, perhitungan, atau akses source langsung. Berlaku untuk
   **semua fitur ber-store** (23 file, §6.5), bukan hanya fitur besar.

---

## 4. Spesifikasi target per fitur

### 4.1 Struktur folder

Struktur target setiap fitur berdomain:

```
<fitur>/
├── core/
│   ├── model/
│   │   ├── <x>.dart              # model Freezed + @JsonKey + fromJson/toJson
│   │   └── generated/           # .freezed.dart + .g.dart (json_serializable)
│   ├── sources/                 # port interface (XSource)
│   └── usecase/                 # satu-satunya tempat logika bisnis (XUseCase)
├── adapters/
│   ├── datasources/             # datasource lama + impl port (*_source_impl.dart)
│   └── generated/               # bila ada
└── view/
    ├── screens/
    ├── widgets/
    └── stores/                  # store tipis + provider usecase + provider source
```

**Yang hilang** dari seluruh fitur setelah migrasi: `domain/`,
`adapters/models/`, `adapters/mappers/`, `adapters/repositories/`.

**Yang tidak pernah dibuat:** `adapters/sources/`, atau folder bernama `models`
/ `mappers` di luar `core/model/`.

Di dalam `adapters/datasources/` hidup dua kelompok kelas:

- datasource teknis yang sudah ada (`AssetsRemoteSource`,
  `AuthRemoteDataSource`, `SettingsLocalDataSource`, dst.);
- implementasi port core (`XSourceImpl`) yang memanggil datasource teknis itu.

Keduanya dibedakan lewat suffix `_impl`. Jangan menggabungkan atau menghapus
salah satu.

### 4.2 Tanggung jawab `usecase` vs `store`

`usecase` = otak fitur. `store` = wadah state. Pembagian ini **wajib** untuk
semua fitur, termasuk yang saat ini logikanya kecil. Store hanya bicara dengan
`<x>UseCaseProvider` — tidak boleh ada akses source, import datasource, atau
panggilan datasource langsung dari `*_store.dart`.

| Lapisan         | Boleh berisi                                                                                                                                                                                           | Dilarang berisi                                                                                                                              |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------- |
| `core/usecase/` | Validasi domain (nominal > 0, PIN 6 digit, transisi status, saldo cukup), aturan keputusan, orkestrasi beberapa source, pemetaan error jadi kegagalan domain, urutan operasi (mis. simpan lalu refresh) | Akses `Widget`, `ref`, atau state Riverpod; import `adapters/`; tipe DTO/JSON di luar `core/model/`                                          |
| `view/stores/`  | `state` + `build()`, memanggil method usecase, menulis hasil ke `state`, guard `ref.mounted`, `ref.invalidate` setelah operasi sukses                                                                  | `if`/`switch` berisi aturan bisnis, validasi, `tryParse`, ambang batas (`_kMaxFailedAttempts`), perhitungan agregasi, pemetaan aturan status |

Pola store yang diharapkan (tipis: panggil usecase → tulis state):

```dart
@Riverpod(keepAlive: true)
class AssetsStore extends _$AssetsStore {
  @override
  AssetsState build() {
    Future.microtask(() async {
      if (!ref.mounted) return;
      final items = await ref.read(assetsUseCaseProvider).load();
      if (ref.mounted) state = state.copyWith(items: items, loading: false);
    });
    return const AssetsState();
  }

  Future<bool> create({required String name, required String type, required String balance}) async {
    final result = await ref.read(assetsUseCaseProvider).create(
      name: name, type: type, balance: balance,
    );
    if (ref.mounted) state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }
}
```

Aturan praktis:

- Satu method store idealnya ≤ 6 baris.
- **Semua** keputusan penting milik usecase: validasi domain, ambang batas,
  aturan status, urutan operasi, optimistic update, rollback, retry, dedupe
  request, pemetaan error, dan perhitungan agregasi.
- Logging event bisnis (`AppLogger`) dipindah ke usecase; store cukup log
  transisi state bila perlu.
- Validasi **format input** (keyboard type, `inputFormatters`, panjang field)
  tetap di widget; validasi **domain** (nilai sah, batas, status) di usecase.
  Store tidak memvalidasi apa pun.
- Error: usecase mengembalikan hasil domain / melempar exception domain; store
  hanya menaruh pesan ke `state.error`.
- Kelas state (Freezed/Notifier state) hanya berisi data + getter tampilan
  sederhana. Getter pengambil keputusan bisnis (`canRetry`, `isAllowed`,
  agregasi saldo) pindah ke usecase/model.
- File `*_provider.dart` bukan store — itu batas komposisi yang meng-inject
  source ke usecase. Larangan "tidak boleh akses source" berlaku untuk
  `*_store.dart`.

### 4.3 Aturan merge model (`adapters/models/` → `core/model/`)

Satu konsep = satu kelas Freezed di `core/model/`. Data model di
`adapters/models/` **bukan** dipindah sebagai kelas terpisah; isinya digabung
ke model domain yang sudah ada.

Bentuk akhir setiap file model:

```dart
import 'package:flutter/material.dart';              // IconData
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'generated/asset.freezed.dart';
part 'generated/asset.g.dart';

@freezed
abstract class Asset with _$Asset {
  const factory Asset({
    @JsonKey(fromJson: _toId) required String id,      // converter dari data model
    required String name,
    @Default('ewallet') String type,
    @Default('IDR 0') String balance,
    @JsonKey(includeFromJson: false, includeToJson: false)
    IconData? icon,                                    // field domain, tidak di-JSON-kan
  }) = _Asset;

  const Asset._();

  factory Asset.fromJson(Map<String, dynamic> json) => _$AssetFromJson(json);
  Map<String, dynamic> toJson() => _$AssetToJson(this);
}

String _toId(dynamic v) => v.toString();               // helper ikut pindah
```

Aturan merge:

1. Pertahankan **semua** field model domain yang ada (tipe, `@Default`,
   getter, method, constructor privat `._()`).
2. Tambahkan anotasi/konverter JSON dari data model: `@JsonKey(fromJson:...)`,
   `@JsonKey(toJson:...)`, dan helper privat (`_toId`, `_date`, `_dateOrNow`,
   `_stockFromJson`, `_paymentMethodToId`, dst.) di file model yang sama.
3. Tambahkan `part 'generated/<nama>.g.dart';`, factory `fromJson`, dan
   `toJson()`.
4. Field yang tidak bisa di-JSON-kan (mis. `IconData? icon` di `Asset`) diberi
   `@JsonKey(includeFromJson: false, includeToJson: false)` dan tetap `null`
   setelah `fromJson`. **Jangan menghapus field itu.**
5. Bila data model punya field yang tidak ada di domain dengan nama sama,
   tambahkan field itu ke domain (jangan buang data backend).
6. Konflik bentuk (§6.0): bentuk domain adalah acuan publik; data model
   menyumbang parsing. Contoh `TransactionPage` domain
   (`items/hasNextPage/nextCursor`) tetap, parsing `edges/pageInfo` ditulis di
   `fromJson` model itu, dan kelas bantu (`TransactionEdge`,
   `TransactionPageInfo`) menjadi model di `core/model/`.
7. Setelah merge, `adapters/models/` dihapus. Datasource mengimpor
   `core/model/...` dan memanggil `X.fromJson(...)` pada model yang sama.
8. Konversi menempel di file model: extension, factory tambahan (mis.
   `AiSettingsProfile.fromJson`, `fromEntity`), atau `toJson`. Tidak ada file
   mapper terpisah.
9. Semua isi `adapters/mappers/` dihapus, bukan dipindah. Setelah model
   melebur, `data.X → domain.X` menjadi identitas: call site `.toEntity()`
   dibuang dan langsung memakai model core.
10. Penyusunan agregat lintas fitur (mis. `HomeData`) bukan konversi model;
    tempatnya di `HomeSourceImpl` atau usecase.

---

## 5. Aturan penamaan

| Objek           | Sebelum                          | Sesudah                    |
| --------------- | -------------------------------- | -------------------------- |
| Folder inti     | `domain/`                        | `core/`                    |
| Folder model    | `models/` (+ `adapters/models/`) | `model/` (satu-satunya)    |
| Kelas model     | domain `X` + data `X` (kembar)   | satu `X` Freezed + JSON    |
| Folder port     | `repositories/`                  | `sources/`                 |
| Folder usecase  | `usecases/`                      | `usecase/`                 |
| File usecase    | `<x>_use_cases.dart`             | `<x>_use_case.dart`        |
| Kelas usecase   | `<X>UseCases`                    | `<X>UseCase`               |
| File port       | `<x>_repository.dart`            | `<x>_source.dart`          |
| File impl       | `<x>_repository_impl.dart`       | `<x>_source_impl.dart`     |
| Kelas port      | `<X>Repository`                  | `<X>Source`                |
| Kelas impl      | `<X>RepositoryImpl`              | `<X>SourceImpl`            |
| File provider   | `<x>_repository_provider.dart`   | `<x>_source_provider.dart` |
| Simbol provider | `<x>RepositoryProvider`          | `<x>SourceProvider`        |
| Variabel lokal  | `storeRepository`                | `storeSource`              |
| Fake test       | `FakeTransactionsRepository`     | `FakeTransactionsSource`   |

Doc comment: ubah istilah "repository" / "port repository" menjadi
"source" / "port source" **hanya** untuk kode aplikasi ini. Rujukan backend
(`cx-services/domain/.../core/ports/...`) **jangan** diubah.

---

## 6. Peta migrasi

### 6.0 Model — merge `adapters/models/` ke `core/model/`

Tidak ada file yang sekadar dipindah utuh; setiap file digabung ke model domain
bernama sama. File yang hanya re-export (`gen_ai/ai_message.dart`) dihapus.

| Fitur        | File lama (adapters/models)      | Kelas lama                                                  | Tujuan di core/model           | Aksi                                                                                                                                                                            |
| ------------ | -------------------------------- | ----------------------------------------------------------- | ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| assets       | `asset.dart`                     | `Asset`                                                     | `asset.dart`                   | merge; tambah `@JsonKey(fromJson: _toId)` untuk `id`, `fromJson`/`toJson`, `icon` di-exclude dari JSON                                                                          |
| assets       | `asset_mutation.dart`            | `AssetMutation`                                             | `asset_mutation.dart`          | merge; `AssetMutation` jadi Freezed + JSON (bentuk field sama)                                                                                                                  |
| auth         | `user.dart`                      | `User`                                                      | `auth_user.dart`               | merge ke `AuthUser`; semua pemakaian `User` → `AuthUser`                                                                                                                        |
| auth         | `passkey.dart`                   | `PasskeyOptions`                                            | `passkey_options.dart` (baru)  | pindah sebagai model core Freezed + JSON                                                                                                                                        |
| auth         | `passkey.dart`                   | `PasskeyCredential`                                         | `auth_passkey_credential.dart` | merge ke `AuthPasskeyCredential`; pemakaian `PasskeyCredential` → `AuthPasskeyCredential`                                                                                       |
| contacts     | `contact.dart`                   | `Contact`                                                   | `contact.dart`                 | merge; `@JsonKey(fromJson: _toId/_date)` ikut pindah                                                                                                                            |
| contacts     | `contact_page.dart`              | `ContactPageInfo`, `ContactEdge`, `ContactPage`             | `contact_page.dart`            | `ContactPage` domain dipertahankan (`items/hasNextPage/nextCursor`); `fromJson` mem-parse `edges/pageInfo`; `ContactPageInfo` & `ContactEdge` jadi model core di file yang sama |
| gen_ai       | `ai_message.dart`                | — (re-export)                                               | —                              | **hapus**, import langsung ke `core/model/ai_message.dart`                                                                                                                      |
| gen_ai       | `ai_settings.dart`               | `AiSettings`                                                | `ai_settings.dart`             | merge; field domain (provider, baseUrl, customHeaders, dst.) dipertahankan, anotasi JSON ditambahkan                                                                            |
| gen_ai       | `ai_settings_profile_model.dart` | `AiSettingsProfileModel`                                    | `ai_settings_profile.dart`     | merge ke `AiSettingsProfile`; `fromJson`/`fromEntity` pindah, pemakaian `AiSettingsProfileModel` → `AiSettingsProfile`                                                          |
| gen_ai       | `ai_skill.dart`                  | `AiSkill`                                                   | `ai_skill.dart`                | merge + JSON                                                                                                                                                                    |
| gen_ai       | `mcp_server.dart`                | `McpServer`                                                 | `mcp_server.dart`              | merge + JSON                                                                                                                                                                    |
| inventory    | `product.dart`                   | `Product`                                                   | `product.dart`                 | merge; `@JsonKey(fromJson: _toId/_stockFromJson/_date)` ikut pindah                                                                                                             |
| statistics   | `statistics.dart`                | `Statistics`                                                | `statistics.dart`              | merge + JSON                                                                                                                                                                    |
| transactions | `transaction.dart`               | `Transaction`, `PaymentMethod`                              | `transaction.dart`             | merge keduanya + JSON (`_toId`, `_dateOrNow`, `_paymentMethodToId`)                                                                                                             |
| transactions | `transaction_page.dart`          | `TransactionPageInfo`, `TransactionEdge`, `TransactionPage` | `transaction_page.dart`        | `TransactionPage` domain dipertahankan; helper page-info/edge jadi model core; `fromJson`/`fromJsonAsync` (isolate) tetap di model                                              |

Rename simbol yang wajib disapu setelah merge:

| Lama                                      | Baru                       |
| ----------------------------------------- | -------------------------- |
| `User` (data model auth)                  | `AuthUser`                 |
| `PasskeyCredential` (data model auth)     | `AuthPasskeyCredential`    |
| `AiSettingsProfileModel`                  | `AiSettingsProfile`        |
| `ContactPageInfo` / `ContactEdge`         | tetap (kini di core/model) |
| `TransactionPageInfo` / `TransactionEdge` | tetap (kini di core/model) |

### 6.1 Port (interface) — `domain/repositories/` → `core/sources/`

Pola mekanis: `<x>_repository.dart` → `<x>_source.dart`,
`<X>Repository` → `<X>Source`.

| Fitur        | File lama                          | Kelas lama → baru                                     |
| ------------ | ---------------------------------- | ----------------------------------------------------- |
| admin_pannel | `killswitch_repository.dart`       | `KillswitchRepository` → `KillswitchSource`           |
| app_lock     | `app_lock_repository.dart`         | `AppLockRepository` → `AppLockSource`                 |
| auth         | `auth_repository.dart`             | `AuthRepository` → `AuthSource`                       |
| dashboard    | `home_repository.dart`             | `HomeRepository` → `HomeSource`                       |
| gen_ai       | `ai_chat_repository.dart`          | `AiChatRepository` → `AiChatSource`                   |
| gen_ai       | `ai_settings_repository.dart`      | `AiSettingsRepository` → `AiSettingsSource`           |
| gen_ai       | `ai_skills_repository.dart`        | `AiSkillsRepository` → `AiSkillsSource`               |
| gen_ai       | `mcp_repository.dart`              | `McpRepository` → `McpSource`                         |
| gen_ai       | `openrouter_model_repository.dart` | `OpenRouterModelRepository` → `OpenRouterModelSource` |
| gen_ai       | `skill_store_repository.dart`      | `SkillStoreRepository` → `SkillStoreSource`           |
| order        | `bookkeeping_repository.dart`      | `BookkeepingRepository` → `BookkeepingSource`         |
| order        | `debt_settlements_repository.dart` | `DebtSettlementsRepository` → `DebtSettlementsSource` |
| order        | `order_repository.dart`            | `OrderRepository` → `OrderSource`                     |
| payments     | `payments_repository.dart`         | `PaymentsRepository` → `PaymentsSource`               |
| portfolio    | `exchange_rate_repository.dart`    | `ExchangeRateRepository` → `ExchangeRateSource`       |
| reports      | `reports_repository.dart`          | `ReportsRepository` → `ReportsSource`                 |
| settings     | `settings_repository.dart`         | `SettingsRepository` → `SettingsSource`               |
| statistics   | `statistics_repository.dart`       | `StatisticsRepository` → `StatisticsSource`           |

### 6.2 Implementasi — `adapters/repositories/` → `adapters/datasources/`

Pola mekanis (pindah **per file**, bukan folder utuh):

```
adapters/repositories/<x>_repository_impl.dart
  → adapters/datasources/<x>_source_impl.dart
```

Kelas impl — apa pun nama asalnya — berakhir menjadi `<Nama>SourceImpl`.
Folder `adapters/repositories/` dihapus setelah 18 file dipindah;
`adapters/sources/` jangan dibuat.

**Pengecualian (nama file ≠ nama kelas, wajib dicek manual):**

| File lama (di `adapters/repositories/`) | Kelas lama                | File baru (di `adapters/datasources/`) | Kelas baru                |
| --------------------------------------- | ------------------------- | -------------------------------------- | ------------------------- |
| `genkit_ai_chat_repository.dart`        | `GenkitAiChatRepository`  | `genkit_ai_chat_source_impl.dart`      | `GenkitAiChatSourceImpl`  |
| `ai_skills_repository_impl.dart`        | `LocalAiSkillsRepository` | `local_ai_skills_source_impl.dart`     | `LocalAiSkillsSourceImpl` |
| `mcp_repository_impl.dart`              | `LocalMcpRepository`      | `local_mcp_source_impl.dart`           | `LocalMcpSourceImpl`      |

Sisanya mengikuti pola mekanis: `Killswitch`, `AppLock`, `Auth`, `Home`,
`AiSettings`, `OpenRouterModel`, `Bookkeeping`, `DebtSettlements`, `Order`,
`Payments`, `ExchangeRate`, `Reports`, `Settings`, `Statistics`, `SkillStore`.

Hasil audit: **0 tabrakan nama file** antara 18 file impl dan file yang sudah
ada di `adapters/datasources/`. Semua import di file impl memakai prefix
`package:`, jadi tidak ada import relatif yang rusak setelah pindah folder.

### 6.3 Usecase — `domain/usecases/` → `core/usecase/`

| File lama                                              | File baru                                          | Kelas baru          |
| ------------------------------------------------------ | -------------------------------------------------- | ------------------- |
| `auth/domain/usecases/auth_use_cases.dart`             | `auth/core/usecase/auth_use_case.dart`             | `AuthUseCase`       |
| `statistics/domain/usecases/statistics_use_cases.dart` | `statistics/core/usecase/statistics_use_case.dart` | `StatisticsUseCase` |

Setelah dipindah, isi usecase **wajib ditambah** logika bisnis yang saat ini
masih di store (§4.2, §6.5). Usecase menerima `XSource` lewat constructor;
provider-nya dibuat di `view/stores/<x>_use_case_provider.dart` dengan simbol
`<x>UseCaseProvider`; store hanya `ref.read` provider itu.

### 6.4 Provider di `view/stores/`

Rename file + simbol:

| File lama                                               | File baru                               | Simbol lama → baru                                                    |
| ------------------------------------------------------- | --------------------------------------- | --------------------------------------------------------------------- |
| `killswitch_repository_provider.dart`                   | `killswitch_source_provider.dart`       | `killswitchRepositoryProvider` → `killswitchSourceProvider`           |
| `app_lock_repository_provider.dart`                     | `app_lock_source_provider.dart`         | `appLockRepositoryProvider` → `appLockSourceProvider`                 |
| `auth_providers.dart` (isinya `authRepositoryProvider`) | tetap nama file                         | `authRepositoryProvider` → `authSourceProvider`                       |
| `home_repository_provider.dart`                         | `home_source_provider.dart`             | `homeRepositoryProvider` → `homeSourceProvider`                       |
| `ai_chat_repository_provider.dart`                      | `ai_chat_source_provider.dart`          | `aiChatRepositoryProvider` → `aiChatSourceProvider`                   |
| `ai_settings_repository_provider.dart`                  | `ai_settings_source_provider.dart`      | `aiSettingsRepositoryProvider` → `aiSettingsSourceProvider`           |
| `ai_skills_repository.dart`                             | `ai_skills_source_provider.dart`        | `aiSkillsRepositoryProvider` → `aiSkillsSourceProvider`               |
| `mcp_repository.dart`                                   | `mcp_source_provider.dart`              | `mcpRepositoryProvider` → `mcpSourceProvider`                         |
| `skill_store_repository_provider.dart`                  | `skill_store_source_provider.dart`      | `skillStoreRepositoryProvider` → `skillStoreSourceProvider`           |
| `openrouter_model_repository_provider.dart`             | `openrouter_model_source_provider.dart` | `openRouterModelRepositoryProvider` → `openRouterModelSourceProvider` |
| `bookkeeping_repository_provider.dart`                  | `bookkeeping_source_provider.dart`      | `bookkeepingRepositoryProvider` → `bookkeepingSourceProvider`         |
| `debt_settlements_repository_provider.dart`             | `debt_settlements_source_provider.dart` | `debtSettlementsRepositoryProvider` → `debtSettlementsSourceProvider` |
| `order_repository_provider.dart`                        | `order_source_provider.dart`            | `orderRepositoryProvider` → `orderSourceProvider`                     |
| `payments_repository_provider.dart`                     | `payments_source_provider.dart`         | `paymentsRepositoryProvider` → `paymentsSourceProvider`               |
| `exchange_rate_repository_provider.dart`                | `exchange_rate_source_provider.dart`    | `exchangeRateRepositoryProvider` → `exchangeRateSourceProvider`       |
| `reports_repository_provider.dart`                      | `reports_source_provider.dart`          | `reportsRepositoryProvider` → `reportsSourceProvider`                 |
| `settings_repository_provider.dart`                     | `settings_source_provider.dart`         | `settingsRepositoryProvider` → `settingsSourceProvider`               |

### 6.5 Peta ekstraksi logika `store` → `usecase`

Ini pekerjaan bertahap, **bukan rename**. Kerjakan per fitur dan pindahkan
logika apa adanya (move, bukan rewrite), lalu pastikan perilaku identik.

Semua store wajib punya usecase pasangan. Daftar lengkap (23 file
`*_store.dart`; file `*_provider.dart` tidak dihitung):

| Fitur          | Store (`view/stores/`)            | Logika yang dipindah                                                                                            | Usecase target                                 |
| -------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------- | ---------------------------------------------- |
| `admin_pannel` | `killswitch_store.dart`           | guard token admin, urutan enable/disable, pemetaan error REST                                                   | `KillswitchUseCase`                            |
| `app_lock`     | `app_lock_store.dart`             | ambang `_kMaxFailedAttempts = 5`, cek `isLockedOut`, verifikasi PIN/biometrik, enable/disable                   | `AppLockUseCase`                               |
| `assets`       | `assets_store.dart`               | gate sesi, dedupe `_inFlight`, pemetaan error → pesan, create/update/remove/addBalance/swap, urutan update list | `AssetsUseCase`                                |
| `auth`         | `session_store.dart`              | restore sesi, validasi sesi, logout bila cookie invalid                                                         | `AuthUseCase` (sudah ada, dilengkapi)          |
| `auth`         | `app_theme.dart`                  | **tidak ada logika bisnis** (ThemeData murni)                                                                   | tidak perlu usecase                            |
| `contacts`     | `contacts_store.dart`             | merge kontak, validasi data kontak, dedupe                                                                      | `ContactsUseCase`                              |
| `dashboard`    | `bootstrap.dart`                  | urutan bootstrap lintas fitur (assets → contacts → inventory → statistics → transactions)                       | `DashboardUseCase`                             |
| `dashboard`    | `finance_overview_store.dart`     | agregasi pemasukan/pengeluaran/profit, aturan periode                                                           | `DashboardUseCase`                             |
| `gen_ai`       | `ai_store.dart`                   | orkestrasi chat, pilih profil, urutan kirim pesan, pemetaan error AI                                            | `AiChatUseCase`                                |
| `gen_ai`       | `ai_settings_store.dart`          | validasi konfigurasi provider/model/baseUrl, urutan simpan                                                      | `AiSettingsUseCase`                            |
| `gen_ai`       | `ai_settings_profiles_store.dart` | CRUD profil, aturan profil aktif, validasi profil                                                               | `AiSettingsUseCase`                            |
| `gen_ai`       | `ai_skills_store.dart`            | CRUD skill, validasi instruksi, urutan persist                                                                  | `AiSkillsUseCase`                              |
| `gen_ai`       | `mcp_store.dart`                  | CRUD server MCP, validasi URL, aturan koneksi                                                                   | `McpUseCase`                                   |
| `inventory`    | `inventory_store.dart`            | validasi produk (nama wajib, harga/stok sah), urutan update                                                     | `InventoryUseCase`                             |
| `order`        | `bookkeeping_store.dart`          | agregasi ledger per bulan, filter status, aturan retry pembayaran                                               | `BookkeepingUseCase`                           |
| `order`        | `debt_settlements.dart`           | aturan lunas/tunggakan, urutan tandai settlement                                                                 | `DebtSettlementsUseCase`                       |
| `payments`     | `failed_payments_store.dart`      | aturan retry, batas `maxRetries`, refresh status                                                                | `PaymentsUseCase`                              |
| `portfolio`    | `exchange_rate_store.dart`        | ambil rate, aturan cache, pemetaan error kurs                                                                   | `ExchangeRateUseCase`                          |
| `reports`      | `reports_store.dart`              | agregasi data laporan, filter periode                                                                           | `ReportsUseCase`                               |
| `settings`     | `settings_store.dart`             | validasi + simpan preferensi                                                                                    | `SettingsUseCase`                              |
| `settings`     | `fps_indicator_store.dart`        | baca/tulis preferensi `show_fps` (persistensi)                                                                  | `SettingsUseCase`                              |
| `statistics`   | `statistics_store.dart`           | sudah ada `StatisticsUseCase`                                                                                   | `StatisticsUseCase` (lengkapi bila ada logika) |
| `transactions` | `transactions_store.dart`         | paginasi/aturan muat halaman, dedupe request, aturan refresh                                                    | `TransactionsUseCase`                          |

Fitur tanpa store (`analytics`, `charts`, `struct`) tidak perlu usecase baru.
Fitur yang hanya punya file provider (`*_provider.dart`) wajib menyediakan
usecase bila nanti ada store-nya.

Setiap usecase baru wajib punya provider
`view/stores/<x>_use_case_provider.dart` dengan simbol `<x>UseCaseProvider`;
provider itu yang meng-inject `XSource` ke constructor usecase.

Aturan saat memindahkan:

1. Pindahkan **keputusan**, bukan I/O: `if` aturan bisnis, ambang batas,
   validasi, urutan langkah, pemetaan error → usecase.
2. Sisakan di store hanya: `state`, `build()`, panggilan usecase, penulisan
   `state`, dan guard `ref.mounted`.
3. Jangan pindahkan `Future.microtask`, `ref.listen`, atau `ref.invalidate`
   ke usecase — itu urusan siklus hidup Riverpod dan tetap di store.
4. Jangan mengubah signature publik store yang dipakai widget; bungkus
   perubahan di dalam method yang sama.
5. Satu fitur = satu batch: jalankan gate + `flutter analyze` sebelum lanjut.
6. **Tidak ada pengecualian "logika kecil tetap di store".** Bila method store
   punya `if`, `switch`, `tryParse`, `throw`, ambang batas, atau perhitungan →
   pindahkan ke usecase.
7. Store tidak boleh mengimpor `core/sources/` atau `adapters/`; hanya provider
   usecase. File `*_provider.dart` tetap boleh (batas komposisi).
8. Urutan kerja per fitur: buat `XUseCase` + provider → pindahkan logika →
   tipiskan store → gate → lanjut fitur berikutnya.
9. Jangan mengubah perilaku: hasil akhir method store harus sama persis
   (nilai state, error, urutan efek samping).

### 6.6 Mapper — hapus `adapters/mappers/`, konversi menempel di model

| File lama                                           | Isi                                                                                                                                       | Aksi                                                                                                 |
| --------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `auth/adapters/mappers/user_mapper.dart`            | `data.User → AuthUser`                                                                                                                    | **hapus**; setelah `User` → `AuthUser`, call site `.toEntity()` dibuang                              |
| `dashboard/adapters/mappers/home_model_mapper.dart` | extension `toEntity()` untuk Asset, AssetMutation, Contact, ContactPage, Product, Statistics, Transaction, PaymentMethod, TransactionPage | **hapus**; `home_repository_impl.dart` memakai model core langsung tanpa `.toEntity()`               |
| `gen_ai/adapters/mappers/gen_ai_model_mapper.dart`  | `data.AiSkill → AiSkill`, `data.McpServer → McpServer`                                                                                    | **hapus**; `ai_skills_repository_impl.dart` & `mcp_repository_impl.dart` memakai model core langsung |

Aturan:

1. Mapper yang hanya menerjemahkan dua kelas kembar **dihapus**, bukan dipindah.
   Tidak ada file pengganti.
2. Bila masih ada konversi bentuk nyata (bukan identitas), tulis sebagai
   extension/factory di file model `core/model/` yang bersangkutan.
   Pengecualian: penyusunan agregat lintas fitur (mis. `HomeData`) bukan
   konversi model — tempatnya di `HomeSourceImpl` atau usecase.
3. Import `adapters/mappers/...` dihapus dari seluruh `lib/` dan `test/`.
4. Jangan mempertahankan `toEntity()` hanya agar import lama tidak berubah;
   hapus pemanggilnya sekalian.

---

## 7. Kasus khusus

Wajib ditangani:

1. **Tabrakan nama `ExchangeRateSource`.** Nama itu sudah dipakai kontrak
   adapter di `portfolio/adapters/datasources/exchange_rate_source.dart`
   (diimplementasikan `FrankfurterExchangeRateSource`, 7 occurrence di 4 file).
   Sebelum memindahkan port, rename sisi adapter:
   `ExchangeRateSource` → `ExchangeRateRemoteSource`,
   `FrankfurterExchangeRateSource` → `FrankfurterExchangeRateRemoteSource`,
   file `exchange_rate_source.dart` → `exchange_rate_remote_source.dart`,
   `frankfurter_source.dart` → `frankfurter_remote_source.dart`.
   Setelah itu baru `core/sources/exchange_rate_source.dart` berisi
   `ExchangeRateSource` (port). File impl
   `exchange_rate_repository_impl.dart` (pindah ke `adapters/datasources/`
   sebagai `exchange_rate_source_impl.dart`) ikut menyesuaikan: field dan
   import-nya memakai `ExchangeRateRemoteSource`, bukan port `ExchangeRateSource`.
2. **`HomeRepository` adalah port agregat** (assets, contacts, inventory,
   statistics, transactions). Tetap satu port → `HomeSource`. Jangan dipecah;
   perilaku tidak berubah.
3. **`contacts/domain/entities/`** kosong → hapus direktorinya.
4. **`analytics/`** punya folder `domain/` kosong semua → pilih yang paling
   sedikit menimbulkan noise: hapus folder kosong itu, atau isi struktur
   `core/model`, `core/sources`, `core/usecase` hanya bila memang akan dipakai.
   `charts/` dan `struct/` tidak punya domain → lewati.
5. **Store yang mengimpor `adapters/repositories` (16 file)** adalah kondisi
   awal, bukan izin akhir. Pada Fase 2–3 yang diubah hanya path dan nama kelas;
   pada Fase 4.1 impor langsung itu **dihapus total** karena store wajib lewat
   usecase.
6. **Provider `gen_ai` yang mengimpor `adapters/datasources` (7 file)**
   dibiarkan sebagai batas komposisi; hanya path yang menyesuaikan. Larangan
   ini hanya untuk `*_store.dart`.
7. **Doc comment** yang menyebut "repository", data model di
   `adapters/models/`, atau mapper di `adapters/mappers/` pada kode aplikasi
   ikut diperbarui (mis. komentar "padanan data model ... tanpa JSON" di model
   domain dihapus/disesuaikan); rujukan `cx-services` jangan disentuh.
8. **Test** (`test/`) ikut di-rename: `FakeTransactionsRepository` →
   `FakeTransactionsSource` dan path import-nya.
9. **`TransactionPage.fromJsonAsync`** memakai isolate (`compute` +
   `lib/utils/isolate_utils.dart`). Setelah merge, method itu tetap di
   `core/model/transaction_page.dart` karena dipakai datasource; jangan
   dipindah ke store/widget. `fromJson` sinkron tetap tersedia.
10. **Field domain non-JSON** (mis. `IconData? icon` pada `Asset`) tidak boleh
    dihapus. Pakai `@JsonKey(includeFromJson: false, includeToJson: false)`
    agar codegen JSON tidak gagal.
11. **`adapters/mappers/` dihapus seluruhnya** (3 file, §6.6). Tidak ada mapper
    agregat yang dipertahankan: `home_model_mapper.dart` dibubarkan,
    `home_repository_impl.dart` memakai model core langsung.

---

## 8. Aturan rewrite import

Urutan eksekusi penting: **A lebih dulu daripada B** agar `domain/models` dan
`domain/repositories` tidak saling tertukar. Rewrite memakai `sed` per pola,
lalu diverifikasi dengan `grep` (harus 0). Setelah rename kelas, jalankan
`grep -rn "Repository" lib test` untuk menangkap sisa simbol (variabel lokal,
doc comment, nama fake).

| #   | Pola lama                                         | Pola baru                                                |
| --- | ------------------------------------------------- | -------------------------------------------------------- |
| A   | `features/<f>/domain/models/`                     | `features/<f>/core/model/`                               |
| B   | `features/<f>/domain/repositories/`               | `features/<f>/core/sources/`                             |
| C   | `features/<f>/domain/usecases/`                   | `features/<f>/core/usecase/`                             |
| D   | `features/<f>/adapters/repositories/`             | `features/<f>/adapters/datasources/`                     |
| E   | `part 'generated/....freezed.dart'` / `.g.dart`   | tidak berubah (relatif)                                  |
| F   | import relatif di dalam folder yang dipindah utuh | tidak berubah                                            |
| G   | `features/<f>/adapters/models/<x>.dart`           | `features/<f>/core/model/<x>.dart`                       |
| H   | `features/<f>/adapters/mappers/<x>.dart`          | **dihapus** (import + pemanggilan `.toEntity()` dibuang) |

**Aturan G tidak boleh `sed` buta** karena beberapa file tujuan berubah nama
dan satu file lama dipecah:

| Import lama                                      | Import baru                                                                                        |
| ------------------------------------------------ | -------------------------------------------------------------------------------------------------- |
| `adapters/models/asset.dart`                     | `core/model/asset.dart`                                                                            |
| `adapters/models/asset_mutation.dart`            | `core/model/asset_mutation.dart`                                                                   |
| `adapters/models/user.dart`                      | `core/model/auth_user.dart`                                                                        |
| `adapters/models/passkey.dart`                   | `core/model/passkey_options.dart` + `core/model/auth_passkey_credential.dart` (manual, dua import) |
| `adapters/models/contact.dart`                   | `core/model/contact.dart`                                                                          |
| `adapters/models/contact_page.dart`              | `core/model/contact_page.dart`                                                                     |
| `adapters/models/ai_message.dart`                | `core/model/ai_message.dart`                                                                       |
| `adapters/models/ai_settings.dart`               | `core/model/ai_settings.dart`                                                                      |
| `adapters/models/ai_settings_profile_model.dart` | `core/model/ai_settings_profile.dart`                                                              |
| `adapters/models/ai_skill.dart`                  | `core/model/ai_skill.dart`                                                                         |
| `adapters/models/mcp_server.dart`                | `core/model/mcp_server.dart`                                                                       |
| `adapters/models/product.dart`                   | `core/model/product.dart`                                                                          |
| `adapters/models/statistics.dart`                | `core/model/statistics.dart`                                                                       |
| `adapters/models/transaction.dart`               | `core/model/transaction.dart`                                                                      |
| `adapters/models/transaction_page.dart`          | `core/model/transaction_page.dart`                                                                 |

Urutan aman: merge isi model dulu → baru rewrite import G → hapus folder
`adapters/models/`. Bila import di-rewrite lebih dulu, file tujuan belum punya
kelas/`fromJson` hasil merge dan analyzer akan menampilkan error yang
menyesatkan.

---

## 9. Fase eksekusi & gate

> Setiap command ditampilkan dulu; user mengonfirmasi; jalankan satu per satu.
> Setelah gate lolos, berhenti dan laporkan (§0.3) sebelum memulai fase
> berikutnya.

### Fase 1 — `domain/models` → `core/model` + merge `adapters/models` + hapus mapper

```bash
git mv lib/features/<f>/domain/models lib/features/<f>/core/model   # per fitur
grep -rl "features/[a-z_]*/domain/models/" lib test \
  | xargs sed -i -E 's|features/([a-z_]+)/domain/models/|features/\1/core/model/|g'
```

Lalu, per fitur, kerjakan §4.3 + §6.0 + §6.6:

1. Merge anotasi/konverter JSON dan helper dari `adapters/models/` ke file
   model di `core/model/`.
2. Tambahkan `part 'generated/<nama>.g.dart';`, `fromJson`, `toJson`.
3. Pindahkan kelas bantu (`ContactPageInfo`, `ContactEdge`,
   `TransactionPageInfo`, `TransactionEdge`, `PasskeyOptions`) ke `core/model/`.
4. Rename simbol menurut §6.0 (`User`→`AuthUser`,
   `PasskeyCredential`→`AuthPasskeyCredential`,
   `AiSettingsProfileModel`→`AiSettingsProfile`).
5. Rewrite import aturan G (manual, tabel §8), lalu hapus `adapters/models/`.
6. Hapus `adapters/mappers/`: buang import mapper dan seluruh pemanggilan
   `.toEntity()`; bila ada konversi nyata, pindahkan ke file model di
   `core/model/`.

**Gate Fase 1:**

```bash
grep -rn "adapters/models\|domain/models\|adapters/mappers" lib test       # 0
find lib/features -type d \( -name models -o -name mappers \)              # kosong
```

Lalu minta user menjalankan codegen (Fase 6) dan, setelah itu,
`flutter analyze` dengan konfirmasi.

### Fase 2 — port: `domain/repositories` → `core/sources`

```bash
git mv lib/features/<f>/domain/repositories lib/features/<f>/core/sources
# rename file: *_repository.dart → *_source.dart
# rename kelas: XRepository → XSource
grep -rl "features/[a-z_]*/domain/repositories/" lib test \
  | xargs sed -i -E 's|features/([a-z_]+)/domain/repositories/|features/\1/core/sources/|g'
```

**Gate Fase 2:** `grep -rn "domain/repositories" lib test` = 0.

### Fase 3 — impl: `adapters/repositories` → `adapters/datasources`

```bash
# pindah per file (bukan folder utuh)
git mv lib/features/<f>/adapters/repositories/<x>_repository_impl.dart \
       lib/features/<f>/adapters/datasources/<x>_source_impl.dart
# rename kelas: XRepositoryImpl → XSourceImpl (termasuk 3 pengecualian §6.2)
rmdir lib/features/<f>/adapters/repositories
grep -rl "features/[a-z_]*/adapters/repositories/" lib test \
  | xargs sed -i -E 's|features/([a-z_]+)/adapters/repositories/|features/\1/adapters/datasources/|g'
```

**Gate Fase 3:**

```bash
grep -rn "adapters/repositories" lib test                  # 0
find lib/features -type d -name repositories               # kosong
```

### Fase 4 — usecase lama

```bash
git mv lib/features/auth/domain/usecases lib/features/auth/core/usecase
git mv lib/features/statistics/domain/usecases lib/features/statistics/core/usecase
grep -rl "domain/usecases/" lib test \
  | xargs sed -i -E 's|features/([a-z_]+)/domain/usecases/|features/\1/core/usecase/|g'
```

**Gate Fase 4:** `grep -rn "domain/usecases" lib test` = 0.

### Fase 4.1 — ekstrak logika bisnis store → usecase

Kerjakan **setelah** Fase 1–4 stabil, satu fitur per batch, mengikuti §6.5.

Cakupan: **semua fitur ber-store** (23 file). Tidak ada yang dilewati. Urutan
prioritas: `app_lock`, `gen_ai`, `order`, `assets`, `dashboard`, `settings`,
lalu sisanya.

Per fitur:

1. Buat `<X>UseCase` di `core/usecase/` yang menerima `XSource`.
2. Pindahkan aturan bisnis/validasi dari store ke usecase tanpa mengubah
   perilaku (move, bukan rewrite).
3. Tambahkan `<x>_use_case_provider.dart` di `view/stores/`; store memakai
   `ref.read(<x>UseCaseProvider)`.
4. Tipiskan method store menjadi: panggil usecase → tulis `state`.
5. Jalankan gate di bawah, lalu `flutter analyze` (konfirmasi user).

**Gate per fitur (wajib sebelum lanjut):**

```bash
# 1. tidak ada akses source/datasource langsung dari store
grep -rn "core/sources\|adapters/" lib/features/<f>/view/stores/*_store.dart   # 0
# 2. tidak ada aturan bisnis tersisa
grep -rn "tryParse\|RegExp\|_kMax\|isValid\|validate(\|throw\|switch (" \
  lib/features/<f>/view/stores/*_store.dart                                    # 0
# 3. usecase + provider ada
test -d lib/features/<f>/core/usecase || echo "MISSING usecase: <f>"
grep -rq "UseCaseProvider" lib/features/<f>/view/stores || echo "MISSING provider: <f>"
```

### Fase 5 — provider store + simbol

Rename file provider menurut §6.4, lalu rewrite simbol
`<x>RepositoryProvider` → `<x>SourceProvider`, `<X>Repository` → `<X>Source`,
`<X>RepositoryImpl` → `<X>SourceImpl` di `lib/` dan `test/`.

**Gate Fase 5:**
`grep -rn "Repository\|repository" lib test` → hanya boleh menyisakan rujukan
backend `cx-services` (cek satu per satu, jangan buta).

### Fase 6 — codegen (USER)

```bash
dart run build_runner build --delete-conflicting-outputs
```

AI tidak menjalankan ini. Setelah selesai, review diff `generated/` dan
pastikan tidak ada folder `domain/` atau `adapters/models/` yang dibuat ulang.
Setiap model Freezed yang dipakai datasource harus memiliki pasangan
`.freezed.dart` + `.g.dart` di `core/model/generated/`.

### Fase 7 — dokumentasi & verifikasi

Perbarui:

- `AGENTS.md` (**wajib**): tree fitur, istilah domain→core,
  repository→source, hilangnya `adapters/models` & `adapters/mappers`,
  tabel status migrasi, bagian Hexagonal Architecture — lihat §12.
- `README.md` bila menyebut `domain/`.
- `docs-dev/*.md` dan `.agents/skills/action-ai-rules-execution/SKILL.md`
  bila menyebut path fitur/domain/repository.

---

## 10. Larangan (guardrails)

- Jangan mengubah GraphQL query/mutation, nama field backend, atau perilaku UI.
- Jangan mengedit `generated/`, `*.freezed.dart`, `*.g.dart`.
- Jangan menjalankan `build_runner`, `flutter run`, commit, atau push.
- Jangan memindahkan `view/**`. `adapters/datasources` tidak dipindah — hanya
  menerima file impl source.
- Jangan membuat folder `adapters/models/`, `adapters/mappers/`,
  `adapters/sources/`, atau `adapters/repositories/`. Model dan konversinya
  hanya boleh ada di `core/model/`.
- Jangan mempertahankan dua kelas untuk satu konsep (`Asset` domain + `Asset`
  data model). Merge, bukan alias.
- Jangan "memperbaiki" typo `admin_pannel` / `KillswitchControllScreen`.
- Jangan menambah fitur, refactor lain, atau memperbaiki utang boundary di luar
  rename yang diminta.
- Jangan menaruh aturan bisnis, validasi, atau perhitungan di `view/stores/`
  atau widget. Semua itu milik `core/usecase/`.
- Jangan memindahkan logika bisnis ke widget hanya agar store terlihat tipis.
- Jangan biarkan store memanggil `core/sources/`, `adapters/`, atau datasource
  langsung; store hanya boleh `ref.read(<x>UseCaseProvider)`.
- Jangan melewati satu fitur pun: semua `*_store.dart` wajib delegasi ke
  usecase (kecuali controller presentasi murni tanpa logika, mis.
  `auth/app_theme.dart`).

---

## 11. Definisi selesai (acceptance)

Jalankan semua gate berikut dan laporkan hasilnya.

```bash
# struktur
find lib/features -maxdepth 2 -type d -name domain          # kosong
find lib/features -maxdepth 3 -type d -name model           # ada di tiap fitur berdomain
find lib/features -maxdepth 3 -type d -name sources         # hanya core/sources
find lib/features -maxdepth 3 -type d -name usecase
find lib/features -type d -name models                      # kosong
find lib/features -type d -name mappers                     # kosong

# path & simbol
grep -rn "domain/models\|domain/repositories\|domain/usecases" lib test   # 0
grep -rn "adapters/models\|adapters/mappers" lib test                     # 0
grep -rn "adapters/mappers" AGENTS.md docs-dev .agents                    # 0
grep -rn "adapters/repositories" lib test                                 # 0
find lib/features -type d \( -name repositories -o -path '*/adapters/sources' \)  # kosong
grep -rnE "class [A-Za-z]+Repository" lib test                            # 0
grep -rn "RepositoryProvider" lib test                                    # 0
grep -rn "lib/features/[a-z_]*/domain" AGENTS.md README.md docs-dev       # 0

# store tipis (review manual per file, bukan grep buta)
grep -rn "tryParse\|RegExp\|_kMax\|isValid\|validate(\|throw\|switch (" \
  lib/features/*/view/stores/*_store.dart                                  # 0
grep -rn "core/sources\|adapters/" lib/features/*/view/stores/*_store.dart # 0

# setiap fitur ber-store punya usecase + provider
for d in lib/features/*/view/stores; do
  f=$(basename "$(dirname "$(dirname "$d")")")
  if find "$d" -maxdepth 1 -name '*_store.dart' | grep -q .; then
    test -d "lib/features/$f/core/usecase" || echo "MISSING usecase: $f"
    grep -rq "UseCaseProvider" "$d" || echo "MISSING provider: $f"
  fi
done
# output harus kosong (auth/app_theme.dart bukan *_store.dart)

# model hasil merge lengkap
find lib/features -path '*/core/model/generated/*.g.dart' | wc -l   # sesuai jumlah model
grep -rn "adapters/models" lib/features/*/core/model                # 0

# kualitas (butuh konfirmasi user)
flutter analyze
flutter test
```

Aplikasi harus berjalan identik dengan sebelumnya (`flutter run -d linux`,
dijalankan oleh user).

---

## 12. Catatan penutup

Jika prompt ini dieksekusi dan mengubah struktur folder, penamaan, atau
arsitektur layer, **`AGENTS.md` wajib disesuaikan pada fase yang sama**
(Fase 7). Jangan menunda pembaruan dokumentasi ke sesi berikutnya.
