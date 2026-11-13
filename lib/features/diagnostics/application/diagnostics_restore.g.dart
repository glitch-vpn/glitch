// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnostics_restore.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Puts the user's connection back after a run took it down. Diagnostics never
/// imports the home feature: the shell wires this to the home's own reconnect
/// (`lib/app/app_container.dart`), and where nothing is wired it does nothing.

@ProviderFor(diagnosticsRestore)
final diagnosticsRestoreProvider = DiagnosticsRestoreProvider._();

/// Puts the user's connection back after a run took it down. Diagnostics never
/// imports the home feature: the shell wires this to the home's own reconnect
/// (`lib/app/app_container.dart`), and where nothing is wired it does nothing.

final class DiagnosticsRestoreProvider
    extends
        $FunctionalProvider<
          Future<void> Function(),
          Future<void> Function(),
          Future<void> Function()
        >
    with $Provider<Future<void> Function()> {
  /// Puts the user's connection back after a run took it down. Diagnostics never
  /// imports the home feature: the shell wires this to the home's own reconnect
  /// (`lib/app/app_container.dart`), and where nothing is wired it does nothing.
  DiagnosticsRestoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diagnosticsRestoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diagnosticsRestoreHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function() create(Ref ref) {
    return diagnosticsRestore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$diagnosticsRestoreHash() =>
    r'9dda1159a00549b3274bdf298b1c3e7ede8b16b8';

/// Starts a run. The default is the real one; it is the seam a test replaces.

@ProviderFor(diagnosticsStarter)
final diagnosticsStarterProvider = DiagnosticsStarterProvider._();

/// Starts a run. The default is the real one; it is the seam a test replaces.

final class DiagnosticsStarterProvider
    extends
        $FunctionalProvider<
          DiagnosticsStarter,
          DiagnosticsStarter,
          DiagnosticsStarter
        >
    with $Provider<DiagnosticsStarter> {
  /// Starts a run. The default is the real one; it is the seam a test replaces.
  DiagnosticsStarterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diagnosticsStarterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diagnosticsStarterHash();

  @$internal
  @override
  $ProviderElement<DiagnosticsStarter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DiagnosticsStarter create(Ref ref) {
    return diagnosticsStarter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiagnosticsStarter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiagnosticsStarter>(value),
    );
  }
}

String _$diagnosticsStarterHash() =>
    r'47e01a5ba26cbd1bfd4a3418f05438189d69779f';
