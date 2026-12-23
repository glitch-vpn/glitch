// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'first_run_servers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the first run is open with no server in yet, so that the adding
/// screens' way back leads to it and not to Home (K44).

@ProviderFor(firstRunAwaitsServer)
final firstRunAwaitsServerProvider = FirstRunAwaitsServerProvider._();

/// Whether the first run is open with no server in yet, so that the adding
/// screens' way back leads to it and not to Home (K44).

final class FirstRunAwaitsServerProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the first run is open with no server in yet, so that the adding
  /// screens' way back leads to it and not to Home (K44).
  FirstRunAwaitsServerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firstRunAwaitsServerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firstRunAwaitsServerHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return firstRunAwaitsServer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$firstRunAwaitsServerHash() =>
    r'3bf2e80895f04bd0edf197e284c2d18fbb724ba8';

/// Set as the television's first run ends on its first server, until Home has
/// opened that server's group (TV177).

@ProviderFor(FirstServerArrival)
final firstServerArrivalProvider = FirstServerArrivalProvider._();

/// Set as the television's first run ends on its first server, until Home has
/// opened that server's group (TV177).
final class FirstServerArrivalProvider
    extends $NotifierProvider<FirstServerArrival, bool> {
  /// Set as the television's first run ends on its first server, until Home has
  /// opened that server's group (TV177).
  FirstServerArrivalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firstServerArrivalProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firstServerArrivalHash();

  @$internal
  @override
  FirstServerArrival create() => FirstServerArrival();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$firstServerArrivalHash() =>
    r'a62ac1b9c8da6d1e7eb58327e0af00b1ee79cb2a';

/// Set as the television's first run ends on its first server, until Home has
/// opened that server's group (TV177).

abstract class _$FirstServerArrival extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
