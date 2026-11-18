// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'config_file_picker.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(configFilePicker)
final configFilePickerProvider = ConfigFilePickerProvider._();

final class ConfigFilePickerProvider
    extends
        $FunctionalProvider<
          ConfigFilePicker,
          ConfigFilePicker,
          ConfigFilePicker
        >
    with $Provider<ConfigFilePicker> {
  ConfigFilePickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'configFilePickerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$configFilePickerHash();

  @$internal
  @override
  $ProviderElement<ConfigFilePicker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConfigFilePicker create(Ref ref) {
    return configFilePicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConfigFilePicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConfigFilePicker>(value),
    );
  }
}

String _$configFilePickerHash() => r'8c1f7947beaa552b89f07041466fd6fe20a4a726';
