// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../mcp_source_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(mcpSource)
final mcpSourceProvider = McpSourceProvider._();

final class McpSourceProvider
    extends $FunctionalProvider<McpSource, McpSource, McpSource>
    with $Provider<McpSource> {
  McpSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mcpSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mcpSourceHash();

  @$internal
  @override
  $ProviderElement<McpSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  McpSource create(Ref ref) {
    return mcpSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(McpSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<McpSource>(value),
    );
  }
}

String _$mcpSourceHash() => r'36a7ea112251dd65d71ca77e30a47ce28298dfc5';
