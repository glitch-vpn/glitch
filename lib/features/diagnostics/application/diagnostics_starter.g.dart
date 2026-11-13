// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnostics_starter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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
