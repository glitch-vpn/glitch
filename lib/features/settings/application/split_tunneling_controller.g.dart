// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'split_tunneling_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(splitTunnelingController)
final splitTunnelingControllerProvider = SplitTunnelingControllerProvider._();

final class SplitTunnelingControllerProvider
    extends
        $FunctionalProvider<
          SplitTunnelingController,
          SplitTunnelingController,
          SplitTunnelingController
        >
    with $Provider<SplitTunnelingController> {
  SplitTunnelingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splitTunnelingControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splitTunnelingControllerHash();

  @$internal
  @override
  $ProviderElement<SplitTunnelingController> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SplitTunnelingController create(Ref ref) {
    return splitTunnelingController(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SplitTunnelingController value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SplitTunnelingController>(value),
    );
  }
}

String _$splitTunnelingControllerHash() =>
    r'579ff8b36a07f8d557c9abdb804d18313932aa35';
