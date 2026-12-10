// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'windows_service_presence.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(windowsServicePresence)
final windowsServicePresenceProvider = WindowsServicePresenceProvider._();

final class WindowsServicePresenceProvider
    extends
        $FunctionalProvider<
          WindowsServicePresenceSource,
          WindowsServicePresenceSource,
          WindowsServicePresenceSource
        >
    with $Provider<WindowsServicePresenceSource> {
  WindowsServicePresenceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsServicePresenceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsServicePresenceHash();

  @$internal
  @override
  $ProviderElement<WindowsServicePresenceSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WindowsServicePresenceSource create(Ref ref) {
    return windowsServicePresence(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WindowsServicePresenceSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WindowsServicePresenceSource>(value),
    );
  }
}

String _$windowsServicePresenceHash() =>
    r'ca5a149c8d308a0cb18162cb28f69f5dd10302b7';
