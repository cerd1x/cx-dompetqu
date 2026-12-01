// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../ai_skills_source_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(aiSkillsSource)
final aiSkillsSourceProvider = AiSkillsSourceProvider._();

final class AiSkillsSourceProvider
    extends $FunctionalProvider<AiSkillsSource, AiSkillsSource, AiSkillsSource>
    with $Provider<AiSkillsSource> {
  AiSkillsSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiSkillsSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiSkillsSourceHash();

  @$internal
  @override
  $ProviderElement<AiSkillsSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AiSkillsSource create(Ref ref) {
    return aiSkillsSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiSkillsSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiSkillsSource>(value),
    );
  }
}

String _$aiSkillsSourceHash() => r'2911b28a5d47663821d8a2017c0ffc9c04aff1f6';
