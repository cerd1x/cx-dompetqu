import 'package:dompetqu/features/order/core/usecase/debt_settlements_use_case.dart';
import 'package:dompetqu/features/order/view/stores/debt_settlements_use_case_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:dompetqu/features/order/core/usecase/debt_settlements_use_case.dart'
    show DebtStatus;

/// Status pelunasan yang disimpan lokal — GraphQL tidak menyediakan flag "lunas"
/// pada transaksi, jadi pelunasan dicatat di `SharedPreferences`.
class DebtSettlements extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    Future.microtask(_load);
    return const {};
  }

  bool _loaded = false;

  Future<void> _load() async {
    try {
      final stored = await ref.read(debtSettlementsUseCaseProvider).load();
      if (!ref.mounted) return;
      _loaded = true;
      state = stored;
    } catch (_) {
      if (!ref.mounted) return;
      _loaded = true;
    }
  }

  /// Status [transactionId]: lunas bila id-nya ada di [state].
  DebtStatus statusOf(String transactionId) =>
      ref.read(debtSettlementsUseCaseProvider).statusOf(state, transactionId);

  bool isSettled(String transactionId) =>
      ref.read(debtSettlementsUseCaseProvider).isSettled(state, transactionId);

  /// Tandai utang lunas (dipanggil setelah pembayaran berhasil dicatat).
  Future<void> markSettled(String transactionId) async {
    final next = await ref
        .read(debtSettlementsUseCaseProvider)
        .markSettled(state, transactionId);
    if (!ref.mounted) return;
    state = next;
  }

  /// Batalkan status lunas (mis. salah tandai).
  Future<void> revert(String transactionId) async {
    final next = await ref
        .read(debtSettlementsUseCaseProvider)
        .revert(state, transactionId);
    if (!ref.mounted) return;
    state = next;
  }

  /// Sudah selesai membaca `SharedPreferences`.
  bool get isReady => _loaded;
}

/// Penyimpanan lokal status pelunasan utang — dipakai tab Debt.
final debtSettlementsProvider = NotifierProvider<DebtSettlements, Set<String>>(
  DebtSettlements.new,
);
