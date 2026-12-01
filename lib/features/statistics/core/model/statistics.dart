import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/statistics.freezed.dart';
part 'generated/statistics.g.dart';

/// Ringkasan statistik keuangan sekaligus model wire GraphQL.
@freezed
abstract class Statistics with _$Statistics {
  const factory Statistics({
    @Default(0) num totalIncome,
    @Default(0) num totalExpense,
    @Default(0) num totalProfit,
    @Default(0) num totalLoan,
    @Default(0) num totalCash,
    @Default(0) num totalAsset,
  }) = _Statistics;

  const Statistics._();

  factory Statistics.fromJson(Map<String, dynamic> json) =>
      _$StatisticsFromJson(json);
}
