import 'package:material_ui/material_ui.dart';

/// Tipe aset — padanan nilai kolom `type` aset di backend
/// (`bank`/`ewallet`/`cash`/`crypto`/`loan`).
///
/// [rawValue] harus sama persis dengan wire value backend karena dikirim apa
/// adanya ke GraphQL dan disimpan apa adanya. Nilai baru di backend wajib
/// dicocokkan di sini, bukan sebaliknya.
enum AssetType {
  bank('bank', Icons.account_balance_outlined),
  ewallet('ewallet', Icons.account_balance_wallet_outlined),
  cash('cash', Icons.payments_outlined),
  crypto('crypto', Icons.currency_bitcoin),
  loan('loan', Icons.request_quote_outlined);

  const AssetType(this.rawValue, this.icon);

  /// Nilai wire ke backend (lowercase, tanpa spasi).
  final String rawValue;

  /// Ikon default tipe aset untuk picker, daftar, dan detail.
  ///
  /// Memakai `Icons` langsung (bukan `CxIcons`) supaya domain tidak
  /// bergantung pada layer UI (`lib/widgets/`).
  final IconData icon;

  /// Label Bahasa Indonesia untuk ditampilkan di UI.
  String get label => switch (this) {
    AssetType.bank => 'Bank',
    AssetType.ewallet => 'E-Wallet',
    AssetType.cash => 'Cash',
    AssetType.crypto => 'Crypto',
    AssetType.loan => 'Loan',
  };

  IconData iconFromType(AssetType ty) {
    return switch (ty) {
      AssetType.cash => AssetType.cash.icon,
      AssetType.bank => AssetType.bank.icon,
      AssetType.ewallet => AssetType.ewallet.icon,
      AssetType.crypto => AssetType.crypto.icon,
      AssetType.loan => AssetType.loan.icon,
    };
  }

  /// Parse wire value dari backend; `null` bila nilainya belum dikenal.
  ///
  /// Sengaja tidak fallback ke nilai default: bila backend menambah tipe baru,
  /// data lama harus tetap terbaca apa adanya daripada disamarkan jadi tipe lain.
  static AssetType? fromRaw(String? raw) {
    final value = raw?.toLowerCase();
    for (final type in AssetType.values) {
      if (type.rawValue == value) return type;
    }
    return null;
  }
}
