// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connect_look_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What Connect on Home wears: the Orbit under Reduce motion, otherwise the
/// mascot. A new look is chosen here and nowhere else, and Reduce motion is
/// checked before it.

@ProviderFor(connectLook)
final connectLookProvider = ConnectLookProvider._();

/// What Connect on Home wears: the Orbit under Reduce motion, otherwise the
/// mascot. A new look is chosen here and nowhere else, and Reduce motion is
/// checked before it.

final class ConnectLookProvider
    extends $FunctionalProvider<ConnectLook, ConnectLook, ConnectLook>
    with $Provider<ConnectLook> {
  /// What Connect on Home wears: the Orbit under Reduce motion, otherwise the
  /// mascot. A new look is chosen here and nowhere else, and Reduce motion is
  /// checked before it.
  ConnectLookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectLookProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectLookHash();

  @$internal
  @override
  $ProviderElement<ConnectLook> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectLook create(Ref ref) {
    return connectLook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectLook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectLook>(value),
    );
  }
}

String _$connectLookHash() => r'80a8a063fbfa5a3532a964a7f14c9f7faf5806e7';
