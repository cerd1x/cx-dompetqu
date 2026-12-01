# Analisis & Rencana Perbaikan — `dart analyze`

Sumber: `dart analyze` di `cx-dompetqu` setelah migrasi struktur (`domain`→`core`,
`repository`→`source`, ekstraksi `usecase`).

**Hasil awal: 53 issues — 21 error, 5 warning, 27 info.**
**Status akhir: `dart analyze` → No issues found! (0 issue).**

> Catatan aturan: `build_runner` dijalankan **user**; plan ini tidak menyentuh file
> `generated/`, `*.freezed.dart`, `*.g.dart`. Semua perbaikan berupa edit source.

---

## 1. Ringkasan akar masalah

| #  | Akar masalah                                                               | Jenis issue                  | Jml |
|----|---------------------------------------------------------------------------|------------------------------|-----|
| A  | Model Freezed mendeklarasikan `toJson() => _$XToJson(this)` manual di kelas abstrak, padahal Freezed sudah men-generate `toJson()` di kelas konkret `_X`. `this` bertipe `X`, sedangkan `_$XToJson` minta `_X`. | `argument_type_not_assignable` | 13 |
| B  | `contact_page.dart` & `transaction_page.dart` menyimpan `toJson()` + `part '.g.dart'` yang belum pernah di-generate (`_$XToJson` tak ada). Tidak ada pemanggil `toJson()` untuk kedua model ini. | `uri_has_not_been_generated`, `undefined_method` | 4 |
| C  | `export ... show` di `contacts_store.dart` **tidak** memasukkan nama ke scope file itu sendiri — hanya ke importir. Akibatnya `MergeOutcome`/`ContactDuplicateGroup` tak terdefinisi di dalam store. | `non_type_as_type_argument` | 2 |
| D  | Getter `records` dipindah dari `ReportsState` ke `ReportsStore`; `reports_screen.dart` masih membaca `store.records` (tipe `ReportsState`). | `undefined_getter` | 1 |
| E  | `const StatisticsSourceImpl()` — kelas tanpa constructor `const`. | `const_with_non_const` | 1 |
| F  | Sisa warning: `return` Future di dalam `try` tanpa `await`, import tak terpakai, field `_log` tak terpakai. | warning | 5 |
| G  | `import json_annotation` redundan + `toJson` tanpa `@override` di model — hilang otomatis setelah A/B. | info | 27 |

---

## 2. Mapping detail error (wajib)

### A. Manual `toJson()` di kelas abstrak (13 error)

Pola: `Map<String, dynamic> toJson() => _$XToJson(this);` pada `abstract class X`.
**Aksi (semua):** hapus baris `toJson()` manual — Freezed sudah men-generate
`_X.toJson()` yang memanggil `_$XToJson(this)` dengan tipe benar.

| File                                              | Baris |
|---------------------------------------------------|-------|
| `lib/features/assets/core/model/asset.dart`       | 22    |
| `lib/features/assets/core/model/asset_mutation.dart` | 24 |
| `lib/features/auth/core/model/auth_passkey_credential.dart` | 20 |
| `lib/features/auth/core/model/auth_user.dart`     | 21    |
| `lib/features/auth/core/model/passkey_options.dart` | 19  |
| `lib/features/contacts/core/model/contact.dart`   | 26    |
| `lib/features/gen_ai/core/model/ai_settings.dart` | 73    |
| `lib/features/gen_ai/core/model/ai_skill.dart`    | 21    |
| `lib/features/gen_ai/core/model/mcp_server.dart`  | 21    |
| `lib/features/inventory/core/model/product.dart`  | 29    |
| `lib/features/statistics/core/model/statistics.dart` | 24 |
| `lib/features/transactions/core/model/transaction.dart` | 33 (`Transaction`) |
| `lib/features/transactions/core/model/transaction.dart` | 67 (`PaymentMethod`) |

Bukti: `_Asset.toJson()` sudah ada di `generated/asset.freezed.dart`
(`return _$AssetToJson(this, );`), jadi deklarasi manual di base memang redundan.

### B. Page model tanpa `.g.dart` (4 error)

| File | Error |
|------|-------|
| `lib/features/contacts/core/model/contact_page.dart` | 7 `uri_has_not_been_generated`, 42 `undefined_method _$ContactPageToJson` |
| `lib/features/transactions/core/model/transaction_page.dart` | 9 `uri_has_not_been_generated`, 32 `undefined_method _$TransactionPageToJson` |

**Aksi (konservatif, tanpa codegen):** tidak ada pemanggil `toJson()` untuk kedua
model (dicek via `grep`). Hapus:
- `part 'generated/<x>.g.dart';`
- baris `Map<String, dynamic> toJson() => _$XToJson(this);`
- `import 'package:json_annotation/json_annotation.dart';`

`fromJson` (dan `fromJsonAsync` untuk `TransactionPage`) tetap dipertahankan apa
adanya. (Alternatif: biarkan dan minta user jalankan codegen — tapi karena tak
dipakai, menghapus lebih deterministik.)

### C. `contacts_store.dart` (2 error)

Baris 284 (`MergeOutcome`) & 316 (`ContactDuplicateGroup`).

**Aksi:** tambahkan `import 'package:dompetqu/features/contacts/core/usecase/contacts_use_case.dart';`
di `contacts_store.dart`. `export ... show ...` tetap dipertahankan agar widget
yang mengonsumsi lewat `contacts_store.dart` tidak berubah.

### D. `reports_screen.dart` (1 error)

Baris 85 `store.records` — `records` kini getter di `ReportsStore`, bukan state.

**Aksi:** ganti menjadi:
```dart
final store = ref.watch(reportsStoreProvider);
final records = ref.read(reportsStoreProvider.notifier).records;
```
`ref.watch(reportsStoreProvider)` tetap memicu rebuild saat `_onLoggerChanged`
menulis state. Tidak perlu memindahkan logika kembali ke state.

### E. `statistics_source_provider.dart` (1 error)

Baris 8 `return const StatisticsSourceImpl();` — constructor tidak const.

**Aksi:** hapus `const` → `return StatisticsSourceImpl();`.

---

## 3. Mapping warning (5)

| File | Baris | Warning | Aksi |
|------|-------|---------|------|
| `lib/features/admin_pannel/core/usecase/killswitch_use_case.dart` | 54, 70 | `unawaited_return_in_try_block` | ubah `return _reload();` → `return await _reload();` |
| `lib/features/auth/adapters/datasources/passkey_datasource.dart` | 1 | `unused_import` passkey_options | hapus import |
| `lib/features/auth/adapters/datasources/passkey_service.dart` | 10 | `unused_import` passkey_options | hapus import |
| `lib/features/order/core/usecase/bookkeeping_use_case.dart` | 13 | `unused_element _log` | hapus getter `_log` (tak dipakai) |
| `lib/features/order/view/stores/debt_settlements.dart` | 12 | `unused_field _log` | hapus field `_log` |

---

## 4. Mapping info (27) — otomatis hilang

Semua info berikut selesai bersamaan dengan A/B:

- `unnecessary_import` `json_annotation` (13 file model) → hapus import (disediakan
  ulang oleh `freezed_annotation`).
- `annotate_overrides` pada `toJson` (13 file + 2 baris `transaction.dart`) →
  hilang saat `toJson` manual dihapus.

File terdampak = daftar pada bagian A + `contact_page.dart`, `transaction_page.dart`.

---

## 5. Rencana eksekusi (bertahap, per batch)

Aturan: tampilkan command, satu per satu, tunggu konfirmasi; jangan edit
`generated/`; codegen oleh user.

### Batch 1 — Model JSON (A + B + G)
1. Untuk 13 file model pada bagian A: hapus baris `toJson() manual` dan
   `import 'package:json_annotation/json_annotation.dart';`.
2. Untuk 2 file page (B): hapus `part '.g.dart'`, `toJson()`, dan import
   `json_annotation`.
3. Gate: `dart analyze` — target `argument_type_not_assignable`,
   `uri_has_not_been_generated`, `undefined_method`, `unnecessary_import`,
   `annotate_overrides` = 0.

### Batch 2 — Store & provider source
1. `contacts_store.dart`: tambah `import` usecase (C).
2. `statistics_source_provider.dart`: hapus `const` (E).
3. `reports_screen.dart`: baca `records` dari notifier (D).
4. Gate: `dart analyze` — `non_type_as_type_argument`, `const_with_non_const`,
   `undefined_getter` = 0.

### Batch 3 — Warning cleanup (F)
1. `killswitch_use_case.dart`: `await _reload()`.
2. Hapus import `passkey_options` di `passkey_datasource.dart` &
   `passkey_service.dart`.
3. Hapus `_log` di `bookkeeping_use_case.dart` dan `debt_settlements.dart`.
4. Gate: `dart analyze` — warning = 0.

### Batch 4 — Verifikasi akhir
1. `dart analyze` → target **0 issue**.
2. Minta user jalankan codegen bila ada model yang butuh regenerasi:
   `dart run build_runner build --delete-conflicting-outputs`
   (khususnya memastikan `_$XToJson` tetap tergenerate pada model A).
3. Setelah codegen, jalankan `dart analyze` sekali lagi (konfirmasi user).
4. Opsional (konfirmasi user): `flutter test`.

---

## 6. Guardrails

- Tidak mengedit `generated/`, `*.freezed.dart`, `*.g.dart`.
- Tidak menjalankan `build_runner`/`flutter test`/`flutter run` tanpa perintah user.
- Tidak mengubah perilaku: penghapusan `toJson` hanya pada yang **tidak dipakai**
  (dicek) atau yang **diregenerasi Freezed**.
- Setelah migrasi selesai, `AGENTS.md` disesuaikan (Fase 7) — di luar scope
  perbaikan analyzer ini, dicatat sebagai lanjutan.
