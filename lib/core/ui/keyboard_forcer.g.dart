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

@ProviderFor(keyboardWatcher)
final keyboardWatcherProvider = KeyboardWatcherProvider._();

final class KeyboardWatcherProvider
    extends
        $FunctionalProvider<KeyboardWatcher, KeyboardWatcher, KeyboardWatcher>
    with $Provider<KeyboardWatcher> {
  KeyboardWatcherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyboardWatcherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyboardWatcherHash();

  @$internal
  @override
  $ProviderElement<KeyboardWatcher> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  KeyboardWatcher create(Ref ref) {
    return keyboardWatcher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KeyboardWatcher value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KeyboardWatcher>(value),
    );
  }
}

String _$keyboardWatcherHash() => r'5bc6122a898d5e51194848960b43c76fd994ae8f';
