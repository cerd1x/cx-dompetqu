import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/statistics/core/model/statistics.dart';
import 'package:dompetqu/features/auth/view/stores/session_store.dart';

import 'statistics_use_case_provider.dart';

part 'generated/statistics_store.g.dart';

/// State statistik dashboard — padanan bagian `assetStore.queryStatistics` di web.
class StatisticsState {
  const StatisticsState({
    this.statistics = const Statistics(),
    this.loading = true,
    this.error,
  });

  final Statistics statistics;
  final bool loading;
  final String? error;

  StatisticsState copyWith({
    Statistics? statistics,
    bool? loading,
    String? error,
  }) => StatisticsState(
    statistics: statistics ?? this.statistics,
    loading: loading ?? this.loading,
    error: error ?? this.error,
  );
}

@Riverpod(keepAlive: true)
class StatisticsStore extends _$StatisticsStore {
  @override
  StatisticsState build() {
    // Defer ke microtask: membaca `state` di dalam `build()` (riverpod 3)
    // melempar "uninitialized provider". Auto-load hanya setelah sesi
    // terautentikasi — reload setelah sign-in ditangani bootstrap.
    Future.microtask(() {
      if (ref.mounted && ref.read(sessionStoreProvider).isAuthenticated) {
        load();
      }
    });
    return const StatisticsState();
  }

  Future<void>? _inFlight;

  /// Load statistik dari server. Fire-and-forget — tidak memblokir frame.
  Future<void> load() {
    final pending = _inFlight;
    if (pending != null) return pending;
    state = state.copyWith(loading: true, error: null);
    final future = _fetch();
    _inFlight = future;
    future.whenComplete(() {
      if (_inFlight == future) _inFlight = null;
    });
    return future;
  }

  Future<void> _fetch() async {
    final result = await ref.read(statisticsUseCaseProvider).load();
    if (!ref.mounted) return;
    state = state.copyWith(
      statistics: result.statistics,
      loading: false,
      error: result.error,
    );
  }
}
