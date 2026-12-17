// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quick_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tells Android what the tile and the shortcut need of the interface: whether a
/// server is saved, the chosen one's name, and the words. Android only, since no other
/// platform has either.

@ProviderFor(quickActions)
final quickActionsProvider = QuickActionsProvider._();

/// Tells Android what the tile and the shortcut need of the interface: whether a
/// server is saved, the chosen one's name, and the words. Android only, since no other
/// platform has either.

final class QuickActionsProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Tells Android what the tile and the shortcut need of the interface: whether a
  /// server is saved, the chosen one's name, and the words. Android only, since no other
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

String _$quickActionsHash() => r'64f77a4d494a7b086cec9358257486c09db504af';

/// A press on the tile or the shortcut that needs Android's consent opens the
/// app and asks it to connect. Each request is a number, so two in a row both
/// reach a listener. Only Android has either.

@ProviderFor(quickConnectRequests)
final quickConnectRequestsProvider = QuickConnectRequestsProvider._();

/// A press on the tile or the shortcut that needs Android's consent opens the
/// app and asks it to connect. Each request is a number, so two in a row both
/// reach a listener. Only Android has either.

final class QuickConnectRequestsProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// A press on the tile or the shortcut that needs Android's consent opens the
  /// app and asks it to connect. Each request is a number, so two in a row both
  /// reach a listener. Only Android has either.
  QuickConnectRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quickConnectRequestsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quickConnectRequestsHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return quickConnectRequests(ref);
  }
}

String _$quickConnectRequestsHash() =>
    r'5f130b7c1b06a925cc0b7945e028286aed540d53';
