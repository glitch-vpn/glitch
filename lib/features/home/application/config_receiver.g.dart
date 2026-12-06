// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'config_receiver.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(receivedConfigReader)
final receivedConfigReaderProvider = ReceivedConfigReaderProvider._();

final class ReceivedConfigReaderProvider
    extends
        $FunctionalProvider<
          ReceivedConfigReader,
          ReceivedConfigReader,
          ReceivedConfigReader
        >
    with $Provider<ReceivedConfigReader> {
  ReceivedConfigReaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receivedConfigReaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receivedConfigReaderHash();

  @$internal
  @override
  $ProviderElement<ReceivedConfigReader> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReceivedConfigReader create(Ref ref) {
    return receivedConfigReader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceivedConfigReader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceivedConfigReader>(value),
    );
  }
}

String _$receivedConfigReaderHash() =>
    r'8dce4d070f09740c37d165fe70e533c213920e7c';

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
