// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'standard_routing.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Standard, read from the groups and the preferences.

@ProviderFor(standardRouting)
final standardRoutingProvider = StandardRoutingProvider._();

/// Standard, read from the groups and the preferences.

final class StandardRoutingProvider
    extends
        $FunctionalProvider<
          AsyncValue<StandardProjection>,
          StandardProjection,
          Stream<StandardProjection>
        >
    with
        $FutureModifier<StandardProjection>,
        $StreamProvider<StandardProjection> {
  /// Standard, read from the groups and the preferences.
  StandardRoutingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'standardRoutingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$standardRoutingHash();

  @$internal
  @override
  $StreamProviderElement<StandardProjection> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<StandardProjection> create(Ref ref) {
    return standardRouting(ref);
  }
}

String _$standardRoutingHash() => r'a1fb12838e15eb1a1466345caad8f389ed34ea62';

/// Standard's writes. Each lands in the default group, and an addition whose
/// matcher another list of the group already holds moves that rule rather than
/// doubling it.

@ProviderFor(standardRoutingEditor)
final standardRoutingEditorProvider = StandardRoutingEditorProvider._();

/// Standard's writes. Each lands in the default group, and an addition whose
/// matcher another list of the group already holds moves that rule rather than
/// doubling it.

final class StandardRoutingEditorProvider
    extends
        $FunctionalProvider<
          StandardRoutingEditor,
          StandardRoutingEditor,
          StandardRoutingEditor
        >
    with $Provider<StandardRoutingEditor> {
  /// Standard's writes. Each lands in the default group, and an addition whose
  /// matcher another list of the group already holds moves that rule rather than
  /// doubling it.
  StandardRoutingEditorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'standardRoutingEditorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$standardRoutingEditorHash();

  @$internal
  @override
  $ProviderElement<StandardRoutingEditor> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StandardRoutingEditor create(Ref ref) {
    return standardRoutingEditor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StandardRoutingEditor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StandardRoutingEditor>(value),
    );
  }
}

String _$standardRoutingEditorHash() =>
    r'54280b68eb711f225368ad4dc91ec019e387ecc9';
