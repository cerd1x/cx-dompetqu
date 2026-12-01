import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/transactions/core/model/transaction.dart';
import 'package:dompetqu/features/auth/view/stores/session_store.dart';

import 'transactions_use_case_provider.dart';

part 'generated/transactions_store.freezed.dart';
part 'generated/transactions_store.g.dart';

/// Jumlah transaksi per halaman saat mode pagination aktif — cerminan
/// `DEFAULT_PAGE_SIZE` di `services/domain/transactions`.
const int kTransactionsPageSize = 20;

/// State transaksi — padanan `transactionStore` di web.
@freezed
abstract class TransactionsState with _$TransactionsState {
  const factory TransactionsState({
    @Default([]) List<Transaction> items,
    @Default(true) bool loading,
    String? error,
    @Default(kTransactionsPageSize) int pageSize,
    String? nextCursor,
    @Default(false) bool hasMore,
    @Default(false) bool loadingMore,
  }) = _TransactionsState;
}

@Riverpod(keepAlive: true)
class TransactionsStore extends _$TransactionsStore {
  @override
  TransactionsState build() {
    // Defer ke microtask: membaca `state` di dalam `build()` (riverpod 3)
    // melempar "uninitialized provider". Auto-load hanya setelah sesi
    // terautentikasi — reload setelah sign-in ditangani bootstrap.
    Future.microtask(() {
      if (ref.mounted && ref.read(sessionStoreProvider).isAuthenticated) {
        load();
      }
    });
    return const TransactionsState();
  }

  Future<void>? _inFlight;

  /// Apakah [_inFlight] adalah load halaman (bukan daftar penuh).
  bool _inFlightPaged = false;

  /// Mode keyset aktif.
  bool _paged = false;

  /// Apakah daftar sedang dimuat per halaman (bukan seluruhnya sekaligus).
  bool get isPaged => _paged;

  /// Muat transaksi dari server sesuai mode aktif.
  Future<void> load() {
    if (_paged) return loadPage();
    return _deduped(_fetch, paged: false);
  }

  /// Muat **seluruh** transaksi dan matikan mode pagination.
  Future<void> loadAll() {
    _paged = false;
    if (_inFlight != null && _inFlightPaged) _inFlight = null;
    return _deduped(_fetch, paged: false);
  }

  /// Pastikan [TransactionsState.items] memuat seluruh transaksi; no-op bila
  /// daftar sudah dimuat penuh.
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
    final result = await ref.read(transactionsUseCaseProvider).loadAll();
    if (!ref.mounted) return;
    // Sesi pagination yang dimulai selagi request ini berjalan lebih baru —
    // jangan ditimpa dengan daftar penuh.
    if (_paged) return;
    state = state.copyWith(
      items: result.items,
      loading: false,
      error: result.error,
      nextCursor: null,
      hasMore: false,
      loadingMore: false,
    );
  }

  /// Muat **halaman pertama** dan aktifkan mode pagination keyset.
  Future<void> loadPage({int pageSize = kTransactionsPageSize}) {
    _paged = true;
    if (_inFlight != null && !_inFlightPaged) _inFlight = null;
    return _deduped(() => _fetchPage(pageSize), paged: true);
  }

  Future<void> _fetchPage(int pageSize) async {
    final result = await ref
        .read(transactionsUseCaseProvider)
        .loadPage(pageSize: pageSize);
    if (!ref.mounted) return;
    if (result.page == null) {
      state = state.copyWith(
        loading: false,
        nextCursor: null,
        hasMore: false,
        error: result.error,
      );
      return;
    }
    final page = result.page!;
    state = state.copyWith(
      items: page.items,
      loading: false,
      pageSize: pageSize,
      nextCursor: page.hasNextPage ? page.nextCursor : null,
      hasMore: page.hasNextPage,
    );
  }

  /// Ambil halaman berikutnya dan append ke [TransactionsState.items].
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
      final result = await ref
          .read(transactionsUseCaseProvider)
          .loadMore(
            current: state.items,
            pageSize: state.pageSize,
            cursor: cursor,
          );
      if (!ref.mounted) return false;
      state = state.copyWith(
        loadingMore: false,
        items: result.items,
        nextCursor: result.nextCursor,
        hasMore: result.hasNext,
      );
      return true;
    } catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        loadingMore: false,
        error: e is Exception ? e.toString() : '$e',
      );
      return false;
    }
  }

  /// Ubah status pembayaran satu transaksi (`unpaid` ↔ `paid`).
  Future<bool> updatePaymentStatus(
    Transaction tx, {
    required String paymentStatus,
  }) async {
    final result = await ref
        .read(transactionsUseCaseProvider)
        .updatePaymentStatus(
          state.items,
          tx,
          paymentStatus: paymentStatus,
        );
    if (!ref.mounted) return result.ok;
    state = state.copyWith(items: result.items);
    return result.ok;
  }
}
