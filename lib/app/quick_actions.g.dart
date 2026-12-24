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

String _$quickActionsHash() => r'daac1d5ceb6254762719fdc48d23587ee1789d49';

/// Completes when Connect on launch declined for want of the VPN consent.

@ProviderFor(launchLacksConsent)
final launchLacksConsentProvider = LaunchLacksConsentProvider._();

/// Completes when Connect on launch declined for want of the VPN consent.

final class LaunchLacksConsentProvider
    extends
        $FunctionalProvider<Completer<void>, Completer<void>, Completer<void>>
    with $Provider<Completer<void>> {
  /// Completes when Connect on launch declined for want of the VPN consent.
  LaunchLacksConsentProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'launchLacksConsentProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$launchLacksConsentHash();

  @$internal
  @override
  $ProviderElement<Completer<void>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Completer<void> create(Ref ref) {
    return launchLacksConsent(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Completer<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Completer<void>>(value),
    );
  }
}

String _$launchLacksConsentHash() =>
    r'4580a2fef8a84d7ae1e50dd3d9dd08c05b24a18c';

/// Completes when a launch at sign-in declined Connect on launch for want of
/// administrator rights.

@ProviderFor(launchNeedsAdministrator)
final launchNeedsAdministratorProvider = LaunchNeedsAdministratorProvider._();

/// Completes when a launch at sign-in declined Connect on launch for want of
/// administrator rights.

final class LaunchNeedsAdministratorProvider
    extends
        $FunctionalProvider<Completer<void>, Completer<void>, Completer<void>>
    with $Provider<Completer<void>> {
  /// Completes when a launch at sign-in declined Connect on launch for want of
  /// administrator rights.
  LaunchNeedsAdministratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'launchNeedsAdministratorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$launchNeedsAdministratorHash();

  @$internal
  @override
  $ProviderElement<Completer<void>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Completer<void> create(Ref ref) {
    return launchNeedsAdministrator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Completer<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Completer<void>>(value),
    );
  }
}

String _$launchNeedsAdministratorHash() =>
    r'db0c715e3c51bb37c4a58f450afe86e4ba973873';

/// Completes when a launch at sign-in ends without a connect because Connect on
/// launch is off.

@ProviderFor(launchSignedInUnconnected)
final launchSignedInUnconnectedProvider = LaunchSignedInUnconnectedProvider._();

/// Completes when a launch at sign-in ends without a connect because Connect on
/// launch is off.

final class LaunchSignedInUnconnectedProvider
    extends
        $FunctionalProvider<Completer<void>, Completer<void>, Completer<void>>
    with $Provider<Completer<void>> {
  /// Completes when a launch at sign-in ends without a connect because Connect on
  /// launch is off.
  LaunchSignedInUnconnectedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'launchSignedInUnconnectedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$launchSignedInUnconnectedHash();

  @$internal
  @override
  $ProviderElement<Completer<void>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Completer<void> create(Ref ref) {
    return launchSignedInUnconnected(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Completer<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Completer<void>>(value),
    );
  }
}

String _$launchSignedInUnconnectedHash() =>
    r'72961aa0d173cfc95d279ab88e4531777f0c5e72';

/// A press on the tile or the shortcut that needs Android's consent opens the
/// app and asks it to connect. A launch that lacks the consent asks the same
/// way, unless the question has stood in this process already. Each request is
/// a number, so two in a row both reach a listener. A press that takes back a
/// Connect still waiting for a stop disconnects here, since Android's service
/// is already stopping the session. Only Android has either.

@ProviderFor(quickConnectRequests)
final quickConnectRequestsProvider = QuickConnectRequestsProvider._();

/// A press on the tile or the shortcut that needs Android's consent opens the
/// app and asks it to connect. A launch that lacks the consent asks the same
/// way, unless the question has stood in this process already. Each request is
/// a number, so two in a row both reach a listener. A press that takes back a
/// Connect still waiting for a stop disconnects here, since Android's service
/// is already stopping the session. Only Android has either.

final class QuickConnectRequestsProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// A press on the tile or the shortcut that needs Android's consent opens the
  /// app and asks it to connect. A launch that lacks the consent asks the same
  /// way, unless the question has stood in this process already. Each request is
  /// a number, so two in a row both reach a listener. A press that takes back a
  /// Connect still waiting for a stop disconnects here, since Android's service
  /// is already stopping the session. Only Android has either.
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
    r'aa6d52a1256be0ade76e7dc427d0fc3d18b2a08a';
