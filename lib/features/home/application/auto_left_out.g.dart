// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_left_out.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [serversLeftOutOfAuto] over the stored servers and the current engine mode.

@ProviderFor(autoLeftOut)
final autoLeftOutProvider = AutoLeftOutProvider._();

/// [serversLeftOutOfAuto] over the stored servers and the current engine mode.

final class AutoLeftOutProvider
    extends $FunctionalProvider<LeftOutServers, LeftOutServers, LeftOutServers>
    with $Provider<LeftOutServers> {
  /// [serversLeftOutOfAuto] over the stored servers and the current engine mode.
  AutoLeftOutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoLeftOutProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoLeftOutHash();

  @$internal
  @override
  $ProviderElement<LeftOutServers> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LeftOutServers create(Ref ref) {
    return autoLeftOut(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LeftOutServers value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LeftOutServers>(value),
    );
  }
}

String _$autoLeftOutHash() => r'f1de7bb9017cc95647af72aeb484e0076d74fa69';
