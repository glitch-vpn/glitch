// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnostics_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The diagnostics wizard's state. Starting a run takes the user's connection
/// down and the run itself puts it back (`startDiagnostics`); this controller
/// only starts the run and stops it, so it never reconnects by itself. A run
/// does not outlive the wizard: disposing the controller or hiding the app
/// stops it.

@ProviderFor(DiagnosticsController)
final diagnosticsControllerProvider = DiagnosticsControllerProvider._();

/// The diagnostics wizard's state. Starting a run takes the user's connection
/// down and the run itself puts it back (`startDiagnostics`); this controller
/// only starts the run and stops it, so it never reconnects by itself. A run
/// does not outlive the wizard: disposing the controller or hiding the app
/// stops it.
final class DiagnosticsControllerProvider
    extends $NotifierProvider<DiagnosticsController, DiagnosticsState> {
  /// The diagnostics wizard's state. Starting a run takes the user's connection
  /// down and the run itself puts it back (`startDiagnostics`); this controller
  /// only starts the run and stops it, so it never reconnects by itself. A run
  /// does not outlive the wizard: disposing the controller or hiding the app
  /// stops it.
  DiagnosticsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diagnosticsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diagnosticsControllerHash();

  @$internal
  @override
  DiagnosticsController create() => DiagnosticsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiagnosticsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiagnosticsState>(value),
    );
  }
}

String _$diagnosticsControllerHash() =>
    r'04e0f7b3ceb8b6bf75c58bdc80fbed064efb53a6';

/// The diagnostics wizard's state. Starting a run takes the user's connection
/// down and the run itself puts it back (`startDiagnostics`); this controller
/// only starts the run and stops it, so it never reconnects by itself. A run
/// does not outlive the wizard: disposing the controller or hiding the app
/// stops it.

abstract class _$DiagnosticsController extends $Notifier<DiagnosticsState> {
  DiagnosticsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DiagnosticsState, DiagnosticsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DiagnosticsState, DiagnosticsState>,
              DiagnosticsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
