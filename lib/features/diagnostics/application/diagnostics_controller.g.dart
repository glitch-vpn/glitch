// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnostics_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The diagnostics wizard's state. A run checks through relays and leaves the
/// user's connection alone; this controller only starts it and stops it. A run
/// does not outlive the wizard: disposing the controller stops it.

@ProviderFor(DiagnosticsController)
final diagnosticsControllerProvider = DiagnosticsControllerProvider._();

/// The diagnostics wizard's state. A run checks through relays and leaves the
/// user's connection alone; this controller only starts it and stops it. A run
/// does not outlive the wizard: disposing the controller stops it.
final class DiagnosticsControllerProvider
    extends $NotifierProvider<DiagnosticsController, DiagnosticsState> {
  /// The diagnostics wizard's state. A run checks through relays and leaves the
  /// user's connection alone; this controller only starts it and stops it. A run
  /// does not outlive the wizard: disposing the controller stops it.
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
    r'b444dbe68e2984c28b98c735ebf261534dd18980';

/// The diagnostics wizard's state. A run checks through relays and leaves the
/// user's connection alone; this controller only starts it and stops it. A run
/// does not outlive the wizard: disposing the controller stops it.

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
