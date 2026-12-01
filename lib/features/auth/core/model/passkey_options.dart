import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/passkey_options.freezed.dart';
part 'generated/passkey_options.g.dart';

/// JSON string (W3C WebAuthn Level 3) untuk diteruskan ke platform authenticator.
@freezed
abstract class PasskeyOptions with _$PasskeyOptions {
  const factory PasskeyOptions({
    @JsonKey() required String options,
    @JsonKey() required String challenge,
  }) = _PasskeyOptions;

  const PasskeyOptions._();

  factory PasskeyOptions.fromJson(Map<String, dynamic> json) =>
      _$PasskeyOptionsFromJson(json);
}