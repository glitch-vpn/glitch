// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quick_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tells Android what the tile and the shortcut need of the interface: whether a
/// server is chosen, its name, and the words. Android only, since no other
/// platform has either.

@ProviderFor(quickActions)
final quickActionsProvider = QuickActionsProvider._();

/// Tells Android what the tile and the shortcut need of the interface: whether a
/// server is chosen, its name, and the words. Android only, since no other
/// platform has either.

final class QuickActionsProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Tells Android what the tile and the shortcut need of the interface: whether a
  /// server is chosen, its name, and the words. Android only, since no other
  /// platform has either.
  QuickActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quickActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quickActionsHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return quickActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$quickActionsHash() => r'74adfa58c8f5635d3db30c62cc215f0a8c61d3bf';
