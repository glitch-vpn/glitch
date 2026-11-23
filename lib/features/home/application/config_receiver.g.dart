// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'config_receiver.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(configReceiverOpener)
final configReceiverOpenerProvider = ConfigReceiverOpenerProvider._();

final class ConfigReceiverOpenerProvider
    extends
        $FunctionalProvider<
          ConfigReceiverOpener,
          ConfigReceiverOpener,
          ConfigReceiverOpener
        >
    with $Provider<ConfigReceiverOpener> {
  ConfigReceiverOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'configReceiverOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$configReceiverOpenerHash();

  @$internal
  @override
  $ProviderElement<ConfigReceiverOpener> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConfigReceiverOpener create(Ref ref) {
    return configReceiverOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConfigReceiverOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConfigReceiverOpener>(value),
    );
  }
}

String _$configReceiverOpenerHash() =>
    r'414c4cf9ae01eab04c9fa90e488e8d796b616003';
