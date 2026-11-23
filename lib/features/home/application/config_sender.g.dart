// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'config_sender.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(configSenderOpener)
final configSenderOpenerProvider = ConfigSenderOpenerProvider._();

final class ConfigSenderOpenerProvider
    extends
        $FunctionalProvider<
          ConfigSenderOpener,
          ConfigSenderOpener,
          ConfigSenderOpener
        >
    with $Provider<ConfigSenderOpener> {
  ConfigSenderOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'configSenderOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$configSenderOpenerHash();

  @$internal
  @override
  $ProviderElement<ConfigSenderOpener> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConfigSenderOpener create(Ref ref) {
    return configSenderOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConfigSenderOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConfigSenderOpener>(value),
    );
  }
}

String _$configSenderOpenerHash() =>
    r'9b2596c5bda22b7c48645e282a1a23afe3260ffc';
