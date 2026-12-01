import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:dompetqu/features/payments/core/model/payment.dart';
import 'package:dompetqu/features/transactions/core/model/transaction.dart';

import 'dashboard_use_case_provider.dart';

part 'generated/finance_overview_store.freezed.dart';
part 'generated/finance_overview_store.g.dart';

/// State gabungan data keuangan: payment + transaction.
@freezed
abstract class FinanceOverviewState with _$FinanceOverviewState {
  const factory FinanceOverviewState({
    @Default([]) List<Transaction> transactions,
    @Default([]) List<Payment> payments,
    @Default(true) bool loading,
    String? error,
  }) = _FinanceOverviewState;
}

/// Store gabungan data payment & transaction — panggil usecase lalu tulis state.
@Riverpod(keepAlive: true)
class FinanceOverviewStore extends _$FinanceOverviewStore {
  @override
  FinanceOverviewState build() {
    Future.microtask(load);
    return const FinanceOverviewState();
  }

  Future<void>? _inFlight;

  /// Muat payment dan transaction secara paralel, lalu gabungkan ke state.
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
    final result = await ref.read(dashboardUseCaseProvider).loadOverview();
    if (!ref.mounted) return;
    state = state.copyWith(
      transactions: result.transactions,
      payments: result.payments,
      loading: false,
      error: result.error,
    );
  }
}
