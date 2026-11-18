// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotspot_lifecycle.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Takes the window off the screen when a quit has to wait for the hotspot, so
/// the seconds the stop takes read as the app already gone. A seam for tests.

@ProviderFor(quitWindowHider)
final quitWindowHiderProvider = QuitWindowHiderProvider._();

/// Takes the window off the screen when a quit has to wait for the hotspot, so
/// the seconds the stop takes read as the app already gone. A seam for tests.

final class QuitWindowHiderProvider
    extends
        $FunctionalProvider<
          Future<void> Function(),
          Future<void> Function(),
          Future<void> Function()
        >
    with $Provider<Future<void> Function()> {
  /// Takes the window off the screen when a quit has to wait for the hotspot, so
  /// the seconds the stop takes read as the app already gone. A seam for tests.
  QuitWindowHiderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quitWindowHiderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quitWindowHiderHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function() create(Ref ref) {
    return quitWindowHider(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$quitWindowHiderHash() => r'dcaaf81cde928622bc254f864b0ec69149466762';

/// Brings the Windows hotspot back when the app starts with its switch on, and
/// stops it when the app quits, so a hotspot never outlives the app that owns
/// its block. Waits for the core to load first: starting asks it to repair
/// Windows' sharing.

@ProviderFor(hotspotLifecycle)
final hotspotLifecycleProvider = HotspotLifecycleProvider._();

/// Brings the Windows hotspot back when the app starts with its switch on, and
/// stops it when the app quits, so a hotspot never outlives the app that owns
/// its block. Waits for the core to load first: starting asks it to repair
/// Windows' sharing.

final class HotspotLifecycleProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Brings the Windows hotspot back when the app starts with its switch on, and
  /// stops it when the app quits, so a hotspot never outlives the app that owns
  /// its block. Waits for the core to load first: starting asks it to repair
  /// Windows' sharing.
  HotspotLifecycleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hotspotLifecycleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hotspotLifecycleHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return hotspotLifecycle(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$hotspotLifecycleHash() => r'52513de7f1258c8f65147e6e9227aabd8f399a4d';
