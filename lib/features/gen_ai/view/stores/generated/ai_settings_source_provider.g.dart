// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../ai_settings_source_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(aiSettingsSource)
final aiSettingsSourceProvider = AiSettingsSourceProvider._();

final class AiSettingsSourceProvider
    extends
        $FunctionalProvider<
          AiSettingsSource,
          AiSettingsSource,
          AiSettingsSource
        >
    with $Provider<AiSettingsSource> {
  AiSettingsSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiSettingsSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiSettingsSourceHash();

  @$internal
  @override
  $ProviderElement<AiSettingsSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AiSettingsSource create(Ref ref) {
    return aiSettingsSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiSettingsSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiSettingsSource>(value),
    );
  }
}

String _$aiSettingsSourceHash() => r'3f4a35a2debaf744ac796fb616d17fb5372dc7c0';

@ProviderFor(openRouterModelSource)
final openRouterModelSourceProvider = OpenRouterModelSourceProvider._();

final class OpenRouterModelSourceProvider
    extends
        $FunctionalProvider<
          OpenRouterModelSource,
          OpenRouterModelSource,
          OpenRouterModelSource
        >
    with $Provider<OpenRouterModelSource> {
  OpenRouterModelSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openRouterModelSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openRouterModelSourceHash();

  @$internal
  @override
  $ProviderElement<OpenRouterModelSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OpenRouterModelSource create(Ref ref) {
    return openRouterModelSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OpenRouterModelSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OpenRouterModelSource>(value),
    );
  }
}

String _$openRouterModelSourceHash() =>
    r'ab25315b8c0b886984199f4b6188db3c62851cea';
