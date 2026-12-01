import 'package:dompetqu/features/contacts/core/model/contact.dart';
import 'package:dompetqu/features/contacts/core/model/contact_page.dart';
import 'package:dompetqu/features/dashboard/core/sources/home_source.dart';
import 'package:dompetqu/infra/logger/app_logger.dart';

/// Jenis pengelompokan deteksi duplikat kontak.
enum DuplicateGroupType {
  /// Serangkaian kontak berbagi nomor telepon yang sama (beda nama).
  phone,

  /// Serangkaian kontak berbagi nama yang sama (beda nomor telepon).
  name,
}

/// Sekumpulan kontak yang saling terduplikasi berdasarkan [key].
class ContactDuplicateGroup {
  const ContactDuplicateGroup({
    required this.type,
    required this.key,
    required this.contacts,
  });

  final DuplicateGroupType type;
  final String key;
  final List<Contact> contacts;

  String get reason => switch (type) {
    DuplicateGroupType.phone => 'Nomor sama: $key',
    DuplicateGroupType.name => 'Nama sama: "$key"',
  };
}

/// Status hasil merge kontak.
enum MergeStatus {
  /// Update primary + hapus duplikat sukses.
  success,

  /// Data sudah digabung ke primary, tapi duplikat gagal dihapus.
  duplicateLeft,

  /// Update primary gagal — tidak ada perubahan di server.
  failed,
}

/// Hasil merge kontak beserta pesan error bila ada.
class MergeOutcome {
  const MergeOutcome(this.status, {this.error});

  final MergeStatus status;
  final String? error;
}

/// Hasil memuat daftar kontak penuh.
class ContactsLoadResult {
  const ContactsLoadResult(this.items, {this.error});

  final List<Contact> items;
  final String? error;
}

/// Hasil satu operasi tambah/ubah kontak.
class ContactMutationResult {
  const ContactMutationResult(this.items, {required this.ok, this.error});

  final List<Contact> items;
  final bool ok;
  final String? error;
}

/// Otak fitur kontak: muat (penuh/halaman), merge, deteksi duplikat, dan
/// orkestrasi CRUD.
class ContactsUseCase {
  const ContactsUseCase(this._source);

  final HomeSource _source;
  AppLogger get _log => AppLogger.instance;

  Future<ContactsLoadResult> loadAll() async {
    try {
      final items = await _source.contacts();
      _log.success(
        'contacts dimuat (${items.length})',
        tag: 'ContactsStore',
      );
      return ContactsLoadResult(items);
    } catch (e) {
      _log.error(
        'Gagal load kontak',
        tag: 'ContactsStore',
        error: e,
      );
      return ContactsLoadResult(const [], error: _msg(e));
    }
  }

  Future<ContactPage> loadPage({required int pageSize}) =>
      _source.contactsPage(first: pageSize);

  Future<ContactPage> loadPageAfter({
    required int pageSize,
    required String cursor,
  }) => _source.contactsPage(first: pageSize, after: cursor);

  Future<ContactMutationResult> create(
    List<Contact> current, {
    required String name,
    String? email,
    String? phone,
    List<String>? phones,
    String? group,
  }) async {
    try {
      final created = await _source.createContact(
        name: name,
        email: email,
        phone: phone,
        phones: phones,
        group: group,
      );
      return ContactMutationResult([created, ...current], ok: true);
    } catch (e) {
      _log.error('Gagal buat kontak', tag: 'ContactsStore', error: e);
      return ContactMutationResult(current, ok: false, error: _msg(e));
    }
  }

  Future<ContactMutationResult> update(
    List<Contact> current,
    String id, {
    String? name,
    String? email,
    String? phone,
    List<String>? phones,
  }) async {
    try {
      final updated = await _source.updateContact(
        id,
        name: name,
        email: email,
        phone: phone,
        phones: phones,
      );
      return ContactMutationResult([
        for (final c in current) c.id == id ? updated : c,
      ], ok: true);
    } catch (e) {
      _log.error('Gagal update kontak', tag: 'ContactsStore', error: e);
      return ContactMutationResult(current, ok: false, error: _msg(e));
    }
  }

  /// Gabungkan kontak duplikat ke kontak utama.
  ///
  /// Urutan operasi: update dulu, baru hapus duplikat. Jika update gagal →
  /// [MergeStatus.failed] tanpa efek samping. Jika update sukses tapi delete
  /// gagal → state lokal tetap disinkronkan dan dikembalikan
  /// [MergeStatus.duplicateLeft].
  Future<({MergeOutcome outcome, List<Contact> items})> merge(
    List<Contact> current, {
    required String primaryId,
    required String duplicateId,
    required String name,
    String? email,
    String? phone,
  }) async {
    Contact updated;
    try {
      updated = await _source.updateContact(
        primaryId,
        name: name,
        email: email,
        phone: phone,
      );
    } catch (e) {
      _log.error(
        'Gagal merge update kontak',
        tag: 'ContactsStore',
        error: e,
      );
      return (
        outcome: MergeOutcome(MergeStatus.failed, error: _msg(e)),
        items: current,
      );
    }
    var removed = false;
    try {
      removed = await _source.deleteContact(duplicateId);
    } catch (e) {
      _log.warn(
        'Gagal delete kontak duplikat saat merge',
        tag: 'ContactsStore',
      );
      removed = false;
    }
    var items = [
      for (final c in current) c.id == primaryId ? updated : c,
    ];
    if (removed) {
      items = items.where((c) => c.id != duplicateId).toList();
    }
    return (
      outcome: MergeOutcome(
        removed ? MergeStatus.success : MergeStatus.duplicateLeft,
      ),
      items: items,
    );
  }

  Future<ContactMutationResult> remove(
    List<Contact> current,
    String id,
  ) async {
    try {
      final ok = await _source.deleteContact(id);
      return ContactMutationResult(
        ok ? current.where((c) => c.id != id).toList() : current,
        ok: ok,
      );
    } catch (e) {
      _log.error('Gagal hapus kontak', tag: 'ContactsStore', error: e);
      return ContactMutationResult(current, ok: false, error: _msg(e));
    }
  }

  /// Deteksi kontak duplikat untuk investigasi & penggabungan.
  List<ContactDuplicateGroup> findDuplicates(
    List<Contact> items, {
    String? excludeId,
  }) {
    final filtered = items.where((c) => c.id != excludeId).toList();
    final groups = <ContactDuplicateGroup>[];

    // 1) Nomor sama, nama berbeda.
    final byPhone = <String, List<Contact>>{};
    for (final c in filtered) {
      final p = c.phone?.trim();
      if (p == null || p.isEmpty) continue;
      byPhone.putIfAbsent(p, () => []).add(c);
    }
    for (final entry in byPhone.entries) {
      final contacts = entry.value;
      if (contacts.length < 2) continue;
      final names = contacts.map((c) => c.name.trim().toLowerCase()).toSet();
      if (names.length < 2) continue;
      groups.add(
        ContactDuplicateGroup(
          type: DuplicateGroupType.phone,
          key: entry.key,
          contacts: contacts,
        ),
      );
    }

    // 2) Nama sama, nomor berbeda.
    final byName = <String, List<Contact>>{};
    for (final c in filtered) {
      final n = c.name.trim();
      if (n.isEmpty) continue;
      byName.putIfAbsent(n, () => []).add(c);
    }
    for (final entry in byName.entries) {
      final contacts = entry.value;
      if (contacts.length < 2) continue;
      final phones = contacts
          .map((c) => c.phone?.trim())
          .where((p) => p != null && p.isNotEmpty)
          .toSet();
      if (phones.length < 2) continue;
      groups.add(
        ContactDuplicateGroup(
          type: DuplicateGroupType.name,
          key: entry.key,
          contacts: contacts,
        ),
      );
    }

    return groups;
  }

  /// Cek apakah nomor telepon sudah terdaftar dengan nama berbeda.
  Contact? checkDuplicate(
    List<Contact> items, {
    required String phone,
    String? excludeId,
  }) {
    final normalizedPhone = phone.trim();
    if (normalizedPhone.isEmpty) return null;
    for (final contact in items) {
      if (contact.id == excludeId) continue;
      if (contact.phone == null) continue;
      if (contact.phone!.trim() == normalizedPhone) return contact;
    }
    return null;
  }

  static String _msg(Object e) => e is Exception ? e.toString() : '$e';
}
