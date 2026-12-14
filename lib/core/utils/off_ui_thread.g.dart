// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'off_ui_thread.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(offUiThread)
final offUiThreadProvider = OffUiThreadProvider._();

final class OffUiThreadProvider
    extends $FunctionalProvider<OffUiThread, OffUiThread, OffUiThread>
    with $Provider<OffUiThread> {
  OffUiThreadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'offUiThreadProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$offUiThreadHash();

  @$internal
  @override
  $ProviderElement<OffUiThread> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OffUiThread create(Ref ref) {
    return offUiThread(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OffUiThread value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OffUiThread>(value),
    );
  }
}

String _$offUiThreadHash() => r'55e2e424bda862ea7d01618c600afd62412a4dbc';
