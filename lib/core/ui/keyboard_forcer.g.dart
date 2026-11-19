// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'keyboard_forcer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(keyboardForcer)
final keyboardForcerProvider = KeyboardForcerProvider._();

final class KeyboardForcerProvider
    extends $FunctionalProvider<KeyboardForcer, KeyboardForcer, KeyboardForcer>
    with $Provider<KeyboardForcer> {
  KeyboardForcerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyboardForcerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyboardForcerHash();

  @$internal
  @override
  $ProviderElement<KeyboardForcer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  KeyboardForcer create(Ref ref) {
    return keyboardForcer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KeyboardForcer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KeyboardForcer>(value),
    );
  }
}

String _$keyboardForcerHash() => r'176079ac56816d737fc3708ddf2c1cc52b30b39d';
