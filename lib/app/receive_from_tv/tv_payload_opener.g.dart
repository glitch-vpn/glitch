// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_payload_opener.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tvPayloadOpener)
final tvPayloadOpenerProvider = TvPayloadOpenerProvider._();

final class TvPayloadOpenerProvider
    extends
        $FunctionalProvider<TvPayloadOpener, TvPayloadOpener, TvPayloadOpener>
    with $Provider<TvPayloadOpener> {
  TvPayloadOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tvPayloadOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tvPayloadOpenerHash();

  @$internal
  @override
  $ProviderElement<TvPayloadOpener> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TvPayloadOpener create(Ref ref) {
    return tvPayloadOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TvPayloadOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TvPayloadOpener>(value),
    );
  }
}

String _$tvPayloadOpenerHash() => r'daf53a6c97daac5d9ffd93ee19d9ae4e30ed95b6';
