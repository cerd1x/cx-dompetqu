import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dompetqu/features/auth/core/model/auth_user.dart';
import 'package:dompetqu/features/auth/view/stores/session_store.dart';
import 'package:dompetqu/features/transactions/view/stores/transactions_store.dart';
import 'package:dompetqu/features/dashboard/view/stores/home_source_provider.dart';
import 'package:dompetqu/features/transactions/core/model/transaction.dart';
import 'package:dompetqu/features/dashboard/core/sources/home_source.dart';

Transaction _tx() => Transaction(
  id: 't1',
  type: 'income',
  amount: 'IDR 10000',
  category: 'Gaji',
  createdAt: DateTime(2026, 1, 1),
);

/// Sesi authenticated palsu — `build()` store hanya auto-load setelah login,
/// jadi test perlu meng-override state sesi agar tidak memicu restore ke
/// server sungguhan dan tetap menguji auto-load.
Override _authenticatedSession() => sessionStoreProvider.overrideWithValue(
  const SessionState(
    status: AuthStatus.authenticated,
    user: AuthUser(id: 'u1', name: 'Test', username: 'test'),
  ),
);

class FakeTransactionsSource implements HomeSource {
  FakeTransactionsSource({this.error});

  final Object? error;
  int calls = 0;

  @override
  Future<List<Transaction>> transactions() async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (error != null) throw error!;
    return [_tx()];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('cold start: provider load memuat data', () async {
    final source = FakeTransactionsSource();
    final container = ProviderContainer.test(
      overrides: [
        homeSourceProvider.overrideWithValue(source),
        _authenticatedSession(),
      ],
    );

    container.listen(transactionsStoreProvider, (_, _) {});
    // buang waktu untuk microtask + fetch 50ms
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final state = container.read(transactionsStoreProvider);
    expect(state.items, hasLength(1), reason: 'data harus termuat');
    expect(state.loading, isFalse);
    expect(source.calls, 1);
  });

  test('hot-restart-like: container kedua juga harus load', () async {
    final sourceA = FakeTransactionsSource();
    final containerA = ProviderContainer.test(
      overrides: [
        homeSourceProvider.overrideWithValue(sourceA),
        _authenticatedSession(),
      ],
    );
    containerA.listen(transactionsStoreProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(containerA.read(transactionsStoreProvider).items, hasLength(1));
    containerA.dispose();

    // Simulasi hot restart: fresh container baru (state Dart di-reset).
    final sourceB = FakeTransactionsSource();
    final containerB = ProviderContainer.test(
      overrides: [
        homeSourceProvider.overrideWithValue(sourceB),
        _authenticatedSession(),
      ],
    );
    containerB.listen(transactionsStoreProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final stateB = containerB.read(transactionsStoreProvider);
    expect(stateB.items, hasLength(1), reason: 'container baru harus termuat');
    expect(stateB.loading, isFalse);
    expect(sourceB.calls, 1);
  });

  test(
    'query error muncul sebagai error (tidak ditelan jadi list kosong)',
    () async {
      final source = FakeTransactionsSource(
        error: StateError('GraphQL query failed'),
      );
      final container = ProviderContainer.test(
        overrides: [
          homeSourceProvider.overrideWithValue(source),
          _authenticatedSession(),
        ],
      );

      container.listen(transactionsStoreProvider, (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final state = container.read(transactionsStoreProvider);
      expect(state.items, isEmpty);
      expect(
        state.error,
        isNotNull,
        reason: 'error GraphQL harus tampil, bukan diam-diam jadi list kosong',
      );
      expect(state.error, contains('GraphQL query failed'));
    },
  );
}
