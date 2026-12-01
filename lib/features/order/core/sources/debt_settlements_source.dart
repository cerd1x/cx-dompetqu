abstract interface class DebtSettlementsSource {
  Future<Set<String>> load();
  Future<void> save(Set<String> transactionIds);
}
