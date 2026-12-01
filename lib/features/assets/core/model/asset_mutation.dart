import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/asset_mutation.freezed.dart';
part 'generated/asset_mutation.g.dart';

@freezed
abstract class AssetMutation with _$AssetMutation {
  const factory AssetMutation({
    @JsonKey(fromJson: _str) required String id,
    @JsonKey(fromJson: _str) required String type,
    @JsonKey(fromJson: _str) required String amount,
    @JsonKey(fromJson: _str) required String currency,
    @JsonKey(fromJson: _str) required String balanceBefore,
    @JsonKey(fromJson: _str) required String balanceAfter,
    required String? description,
    @JsonKey(fromJson: _dateOrNull) required DateTime? createdAt,
  }) = _AssetMutation;

  const AssetMutation._();

  factory AssetMutation.fromJson(Map<String, dynamic> json) =>
      _$AssetMutationFromJson(json);
}

String _str(dynamic v) => v?.toString() ?? '';
DateTime? _dateOrNull(dynamic v) =>
    v == null ? null : DateTime.parse(v as String);