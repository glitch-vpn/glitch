// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'autostart_row_found.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AutostartRowFound)
final autostartRowFoundProvider = AutostartRowFoundProvider._();

final class AutostartRowFoundProvider
    extends $NotifierProvider<AutostartRowFound, AutostartRowHighlight> {
  AutostartRowFoundProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autostartRowFoundProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autostartRowFoundHash();

  @$internal
  @override
  AutostartRowFound create() => AutostartRowFound();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AutostartRowHighlight value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AutostartRowHighlight>(value),
    );
  }
}

String _$autostartRowFoundHash() => r'bfb2c7cdabc9f481470f8a903e5f9199ca38996e';

abstract class _$AutostartRowFound extends $Notifier<AutostartRowHighlight> {
  AutostartRowHighlight build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AutostartRowHighlight, AutostartRowHighlight>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AutostartRowHighlight, AutostartRowHighlight>,
              AutostartRowHighlight,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Opens Android's request to leave battery use unrestricted.

@ProviderFor(requestBatteryUnrestricted)
final requestBatteryUnrestrictedProvider =
    RequestBatteryUnrestrictedProvider._();

/// Opens Android's request to leave battery use unrestricted.

final class RequestBatteryUnrestrictedProvider
    extends
        $FunctionalProvider<
          Future<bool> Function(),
          Future<bool> Function(),
          Future<bool> Function()
        >
    with $Provider<Future<bool> Function()> {
  /// Opens Android's request to leave battery use unrestricted.
  RequestBatteryUnrestrictedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'requestBatteryUnrestrictedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$requestBatteryUnrestrictedHash();

  @$internal
  @override
  $ProviderElement<Future<bool> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<bool> Function() create(Ref ref) {
    return requestBatteryUnrestricted(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<bool> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<bool> Function()>(value),
    );
  }
}

String _$requestBatteryUnrestrictedHash() =>
    r'cbe54f22bfa2ea5496bfdc7f8db555ac001c12dc';
