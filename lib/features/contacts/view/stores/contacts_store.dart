import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/contacts/core/model/contact.dart';
import 'package:dompetqu/features/auth/view/stores/session_store.dart';
import 'package:dompetqu/features/contacts/core/usecase/contacts_use_case.dart';

import 'contacts_use_case_provider.dart';

export 'package:dompetqu/features/contacts/core/usecase/contacts_use_case.dart'
    show
        DuplicateGroupType,
        ContactDuplicateGroup,
        MergeStatus,
        MergeOutcome;

part 'generated/contacts_store.g.dart';

/// Jumlah kontak per halaman saat mode pagination aktif — cerminan
/// `DEFAULT_PAGE_SIZE` di `services/domain/contacts`.
const int kContactsPageSize = 20;

/// State kontak — padanan `contactStore` di web.
class ContactsState {
  const ContactsState({
    this.items = const [],
    this.loading = true,
    this.error,
    this.searchQuery = '',
    this.pageSize = kContactsPageSize,
    this.nextCursor,
    this.hasMore = false,
    this.loadingMore = false,
  });

  final List<Contact> items;
  final bool loading;
  final String? error;
  final String searchQuery;

  /// Jumlah item per halaman yang diminta ke server.
  final int pageSize;

  /// Cursor opaque untuk halaman berikutnya; `null` = mode pagination tidak
  /// aktif (daftar dimuat penuh) atau sudah tidak ada halaman berikutnya.
  final String? nextCursor;

  /// Apakah masih ada halaman berikutnya di server.
  final bool hasMore;

  /// Sedang mengambil halaman berikutnya (konten lama tetap tampil).
  final bool loadingMore;

  List<Contact> get filtered {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((c) {
      return c.name.toLowerCase().contains(q) ||
          (c.phone?.contains(q) ?? false) ||
          (c.email?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  ContactsState copyWith({
    List<Contact>? items,
    bool? loading,
    Object? error = _keep,
    String? searchQuery,
    int? pageSize,
    Object? nextCursor = _keep,
    bool? hasMore,
    bool? loadingMore,
  }) => ContactsState(
    items: items ?? this.items,
    loading: loading ?? this.loading,
    error: identical(error, _keep) ? this.error : error as String?,
    searchQuery: searchQuery ?? this.searchQuery,
    pageSize: pageSize ?? this.pageSize,
    nextCursor: identical(nextCursor, _keep)
        ? this.nextCursor
        : nextCursor as String?,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
  );

  /// Sentinel `copyWith` — bedakan "tidak diubah" dari "di-set jadi `null`".
  static const Object _keep = Object();
}

@Riverpod(keepAlive: true)
class ContactsStore extends _$ContactsStore {
  @override
  ContactsState build() {
    // Defer ke microtask: membaca `state` di dalam `build()` (riverpod 3)
    // melempar "uninitialized provider". Auto-load hanya setelah sesi
    // terautentikasi — reload setelah sign-in ditangani bootstrap.
    Future.microtask(() {
      if (ref.mounted && ref.read(sessionStoreProvider).isAuthenticated) {
        load();
      }
    });
    return const ContactsState();
  }

  Future<void>? _inFlight;

  /// Apakah [_inFlight] adalah load halaman (bukan daftar penuh).
  bool _inFlightPaged = false;

  /// Mode keyset aktif.
  bool _paged = false;

  /// Apakah daftar sedang dimuat per halaman (bukan seluruhnya sekaligus).
  bool get isPaged => _paged;

  /// Muat ulang kontak dari server sesuai mode aktif.
  Future<void> load() {
    if (_paged) return loadPage();
    return _deduped(_fetch, paged: false);
  }

  /// Muat **seluruh** kontak sekali saja, matikan mode pagination.
  Future<void> loadAll() {
    _paged = false;
    if (_inFlight != null && _inFlightPaged) _inFlight = null;
    return _deduped(_fetch, paged: false);
  }

  /// Pastikan [ContactsState.items] memuat seluruh kontak; no-op bila daftar
  /// sudah dimuat penuh.
  Future<void> ensureAllLoaded() {
    if (!_paged) return Future.value();
    return loadAll();
  }

  Future<void> _deduped(Future<void> Function() task, {required bool paged}) {
    final pending = _inFlight;
    if (pending != null) return pending;
    state = state.copyWith(loading: true, error: null, loadingMore: false);
    final future = task();
    _inFlight = future;
    _inFlightPaged = paged;
    future.whenComplete(() {
      if (_inFlight == future) {
        _inFlight = null;
        _inFlightPaged = false;
      }
    });
    return future;
  }

  Future<void> _fetch() async {
    final result = await ref.read(contactsUseCaseProvider).loadAll();
    if (!ref.mounted) return;
    // Sesi pagination yang dimulai selagi request ini berjalan lebih baru —
    // jangan ditimpa dengan daftar penuh.
    if (_paged) return;
    state = state.copyWith(
      items: result.items,
      loading: false,
      nextCursor: null,
      hasMore: false,
      loadingMore: false,
      error: result.error,
    );
  }

  /// Muat **halaman pertama** dan aktifkan mode pagination keyset.
  Future<void> loadPage({int pageSize = kContactsPageSize}) {
    _paged = true;
    if (_inFlight != null && !_inFlightPaged) _inFlight = null;
    return _deduped(() => _fetchPage(pageSize), paged: true);
  }

  Future<void> _fetchPage(int pageSize) async {
    try {
      final page = await ref
          .read(contactsUseCaseProvider)
          .loadPage(pageSize: pageSize);
      if (!ref.mounted) return;
      state = state.copyWith(
        items: page.items,
        loading: false,
        pageSize: pageSize,
        nextCursor: page.hasNextPage ? page.nextCursor : null,
        hasMore: page.hasNextPage,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        nextCursor: null,
        hasMore: false,
        error: e is Exception ? e.toString() : '$e',
      );
    }
  }

  /// Ambil halaman berikutnya dan append ke [ContactsState.items].
  Future<bool> loadMore() {
    if (state.loading || state.loadingMore || !state.hasMore) {
      return Future.value(false);
    }
    final cursor = state.nextCursor;
    if (cursor == null || cursor.isEmpty) return Future.value(false);
    state = state.copyWith(loadingMore: true);
    return _loadMore(cursor);
  }

  Future<bool> _loadMore(String cursor) async {
    try {
      final page = await ref
          .read(contactsUseCaseProvider)
          .loadPageAfter(pageSize: state.pageSize, cursor: cursor);
      if (!ref.mounted) return false;
      final seen = state.items.map((c) => c.id).toSet();
      state = state.copyWith(
        loadingMore: false,
        items: [
          ...state.items,
          ...page.items.where((c) => !seen.contains(c.id)),
        ],
        nextCursor: page.hasNextPage ? page.nextCursor : null,
        hasMore: page.hasNextPage,
      );
      return true;
    } catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        loadingMore: false,
        error: state.items.isEmpty
            ? (e is Exception ? e.toString() : '$e')
            : null,
      );
      return false;
    }
  }

  void setSearch(String query) => state = state.copyWith(searchQuery: query);

  Future<bool> create({
    required String name,
    String? email,
    String? phone,
    List<String>? phones,
    String? group,
  }) async {
    final result = await ref
        .read(contactsUseCaseProvider)
        .create(
          state.items,
          name: name,
          email: email,
          phone: phone,
          phones: phones,
          group: group,
        );
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }

  Future<bool> update(
    String id, {
    String? name,
    String? email,
    String? phone,
    List<String>? phones,
  }) async {
    final result = await ref
        .read(contactsUseCaseProvider)
        .update(
          state.items,
          id,
          name: name,
          email: email,
          phone: phone,
          phones: phones,
        );
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }

  /// Gabungkan kontak duplikat ke kontak utama.
  Future<MergeOutcome> merge({
    required String primaryId,
    required String duplicateId,
    required String name,
    String? email,
    String? phone,
  }) async {
    final result = await ref
        .read(contactsUseCaseProvider)
        .merge(
          state.items,
          primaryId: primaryId,
          duplicateId: duplicateId,
          name: name,
          email: email,
          phone: phone,
        );
    if (!ref.mounted) return result.outcome;
    state = state.copyWith(items: result.items);
    return result.outcome;
  }

  Future<bool> remove(String id) async {
    final result = await ref
        .read(contactsUseCaseProvider)
        .remove(state.items, id);
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items, error: result.error);
    return result.ok;
  }

  /// Deteksi kontak duplikat untuk investigasi & penggabungan.
  List<ContactDuplicateGroup> findDuplicates({String? excludeId}) =>
      ref.read(contactsUseCaseProvider).findDuplicates(
        state.items,
        excludeId: excludeId,
      );

  /// Cek apakah nomor telepon sudah terdaftar dengan nama berbeda.
  Contact? checkContactsDuplicate({required String phone, String? excludeId}) =>
      ref.read(contactsUseCaseProvider).checkDuplicate(
        state.items,
        phone: phone,
        excludeId: excludeId,
      );
}
