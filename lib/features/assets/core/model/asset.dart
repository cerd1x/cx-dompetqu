import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'generated/asset.freezed.dart';
part 'generated/asset.g.dart';

@freezed
abstract class Asset with _$Asset {
  const factory Asset({
    @JsonKey(fromJson: _toId) required String id,
    required String name,
    @Default('ewallet') String type,
    @Default('IDR 0') String balance,
    @JsonKey(includeFromJson: false, includeToJson: false)
    IconData? icon,
  }) = _Asset;

  const Asset._();

  factory Asset.fromJson(Map<String, dynamic> json) => _$AssetFromJson(json);
}

String _toId(dynamic v) => v.toString();