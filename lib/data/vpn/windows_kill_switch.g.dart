// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'windows_kill_switch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Unknown state and connecting are not a hold here.
/// [windowsAutomaticTrafficAllowed] is false for both.

@ProviderFor(windowsKillSwitchHolds)
final windowsKillSwitchHoldsProvider = WindowsKillSwitchHoldsProvider._();

/// Unknown state and connecting are not a hold here.
/// [windowsAutomaticTrafficAllowed] is false for both.

final class WindowsKillSwitchHoldsProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Unknown state and connecting are not a hold here.
  /// [windowsAutomaticTrafficAllowed] is false for both.
  WindowsKillSwitchHoldsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsKillSwitchHoldsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsKillSwitchHoldsHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsKillSwitchHolds(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsKillSwitchHoldsHash() =>
    r'a390bba0db20340232a5f3e0689dd42c1f179bd9';

@ProviderFor(windowsAutomaticTrafficAllowed)
final windowsAutomaticTrafficAllowedProvider =
    WindowsAutomaticTrafficAllowedProvider._();

final class WindowsAutomaticTrafficAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  WindowsAutomaticTrafficAllowedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsAutomaticTrafficAllowedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsAutomaticTrafficAllowedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsAutomaticTrafficAllowed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsAutomaticTrafficAllowedHash() =>
    r'a1ec148d6b245dd163c88de707977919ef441a16';

/// Whether the app may by itself have servers pinged or a relay opened, which
/// goes round the tunnel: under a kill switch that is on, a session whose link
/// is lost counts as none.

@ProviderFor(windowsTrafficPastTunnelAllowed)
final windowsTrafficPastTunnelAllowedProvider =
    WindowsTrafficPastTunnelAllowedProvider._();

/// Whether the app may by itself have servers pinged or a relay opened, which
/// goes round the tunnel: under a kill switch that is on, a session whose link
/// is lost counts as none.

final class WindowsTrafficPastTunnelAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the app may by itself have servers pinged or a relay opened, which
  /// goes round the tunnel: under a kill switch that is on, a session whose link
  /// is lost counts as none.
  WindowsTrafficPastTunnelAllowedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsTrafficPastTunnelAllowedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsTrafficPastTunnelAllowedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsTrafficPastTunnelAllowed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsTrafficPastTunnelAllowedHash() =>
    r'9792878772361eab205bb0b70c6b1b276d2a1d7b';

/// Whether the app's downloads are known to get out. A session under a kill
/// switch that is on has to have carried something first: in its first seconds
/// Auto may lead to a server that is dead, and the core then takes a connection
/// and closes it. It reports no `linkUp` until it knows.

@ProviderFor(windowsDownloadsKnownToPass)
final windowsDownloadsKnownToPassProvider =
    WindowsDownloadsKnownToPassProvider._();

/// Whether the app's downloads are known to get out. A session under a kill
/// switch that is on has to have carried something first: in its first seconds
/// Auto may lead to a server that is dead, and the core then takes a connection
/// and closes it. It reports no `linkUp` until it knows.

final class WindowsDownloadsKnownToPassProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the app's downloads are known to get out. A session under a kill
  /// switch that is on has to have carried something first: in its first seconds
  /// Auto may lead to a server that is dead, and the core then takes a connection
  /// and closes it. It reports no `linkUp` until it knows.
  WindowsDownloadsKnownToPassProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsDownloadsKnownToPassProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsDownloadsKnownToPassHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsDownloadsKnownToPass(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsDownloadsKnownToPassHash() =>
    r'53f425d1280f503e5b303ba3576781359524d879';

/// Whether the core's service opens relays past the kill switch now: it is on
/// and kept, and no session stands, a dead one included.

@ProviderFor(windowsServiceCarriesRelays)
final windowsServiceCarriesRelaysProvider =
    WindowsServiceCarriesRelaysProvider._();

/// Whether the core's service opens relays past the kill switch now: it is on
/// and kept, and no session stands, a dead one included.

final class WindowsServiceCarriesRelaysProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the core's service opens relays past the kill switch now: it is on
  /// and kept, and no session stands, a dead one included.
  WindowsServiceCarriesRelaysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsServiceCarriesRelaysProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsServiceCarriesRelaysHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsServiceCarriesRelays(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsServiceCarriesRelaysHash() =>
    r'3803696556ef3d2a17c1b6ac3a0f53ad3ed475bb';

/// How a download may leave now.

@ProviderFor(windowsDownloadsOut)
final windowsDownloadsOutProvider = WindowsDownloadsOutProvider._();

/// How a download may leave now.

final class WindowsDownloadsOutProvider
    extends $FunctionalProvider<DownloadsOut, DownloadsOut, DownloadsOut>
    with $Provider<DownloadsOut> {
  /// How a download may leave now.
  WindowsDownloadsOutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsDownloadsOutProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsDownloadsOutHash();

  @$internal
  @override
  $ProviderElement<DownloadsOut> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DownloadsOut create(Ref ref) {
    return windowsDownloadsOut(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DownloadsOut value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DownloadsOut>(value),
    );
  }
}

String _$windowsDownloadsOutHash() =>
    r'765d70187102bf9b818e863f483b6be787e836e9';

/// Whether downloads go «Through a server» and the choice holds one that carries
/// them past the kill switch ([carriesPastKillSwitch]) on an engine allowed here.

@ProviderFor(chosenServerCarriesPastKillSwitch)
final chosenServerCarriesPastKillSwitchProvider =
    ChosenServerCarriesPastKillSwitchProvider._();

/// Whether downloads go «Through a server» and the choice holds one that carries
/// them past the kill switch ([carriesPastKillSwitch]) on an engine allowed here.

final class ChosenServerCarriesPastKillSwitchProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether downloads go «Through a server» and the choice holds one that carries
  /// them past the kill switch ([carriesPastKillSwitch]) on an engine allowed here.
  ChosenServerCarriesPastKillSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chosenServerCarriesPastKillSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$chosenServerCarriesPastKillSwitchHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return chosenServerCarriesPastKillSwitch(ref);
  }
}

String _$chosenServerCarriesPastKillSwitchHash() =>
    r'1f4591fccfcf67e006190caa10a6314b354345ef';

/// Whether the kill switch holds and downloads go on all the same, through the
/// server chosen for them.

@ProviderFor(windowsChosenServerCarries)
final windowsChosenServerCarriesProvider =
    WindowsChosenServerCarriesProvider._();

/// Whether the kill switch holds and downloads go on all the same, through the
/// server chosen for them.

final class WindowsChosenServerCarriesProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the kill switch holds and downloads go on all the same, through the
  /// server chosen for them.
  WindowsChosenServerCarriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsChosenServerCarriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsChosenServerCarriesHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsChosenServerCarries(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsChosenServerCarriesHash() =>
    r'8ffa7ca6f574d097958505a08bf0b099b3c321e6';

/// Whether the app may download by itself.

@ProviderFor(windowsDownloadsAllowed)
final windowsDownloadsAllowedProvider = WindowsDownloadsAllowedProvider._();

/// Whether the app may download by itself.

final class WindowsDownloadsAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the app may download by itself.
  WindowsDownloadsAllowedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsDownloadsAllowedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsDownloadsAllowedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsDownloadsAllowed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsDownloadsAllowedHash() =>
    r'8dd882ddee15b9125559190bf5e360e0b43cd035';

/// Whether the kill switch refuses downloads: it holds, and the server chosen
/// for them does not carry them past it.

@ProviderFor(windowsDownloadsHeld)
final windowsDownloadsHeldProvider = WindowsDownloadsHeldProvider._();

/// Whether the kill switch refuses downloads: it holds, and the server chosen
/// for them does not carry them past it.

final class WindowsDownloadsHeldProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the kill switch refuses downloads: it holds, and the server chosen
  /// for them does not carry them past it.
  WindowsDownloadsHeldProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsDownloadsHeldProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsDownloadsHeldHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsDownloadsHeld(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsDownloadsHeldHash() =>
    r'401c2349b0efb5d7c7b7cc006f1da9d9c2225221';

@ProviderFor(WindowsKillSwitch)
final windowsKillSwitchProvider = WindowsKillSwitchProvider._();

final class WindowsKillSwitchProvider
    extends $NotifierProvider<WindowsKillSwitch, WindowsKillSwitchState> {
  WindowsKillSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsKillSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsKillSwitchHash();

  @$internal
  @override
  WindowsKillSwitch create() => WindowsKillSwitch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WindowsKillSwitchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WindowsKillSwitchState>(value),
    );
  }
}

String _$windowsKillSwitchHash() => r'ca1cda8e0a286dbcae11a959443850d850d080da';

abstract class _$WindowsKillSwitch extends $Notifier<WindowsKillSwitchState> {
  WindowsKillSwitchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<WindowsKillSwitchState, WindowsKillSwitchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WindowsKillSwitchState, WindowsKillSwitchState>,
              WindowsKillSwitchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
