// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnostics_provider_choice.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The provider picked in the diagnostics wizard's first step, by id. Nothing
/// is picked until the user picks: a run starts only from a deliberate choice.

@ProviderFor(DiagnosticsProviderChoice)
final diagnosticsProviderChoiceProvider = DiagnosticsProviderChoiceProvider._();

/// The provider picked in the diagnostics wizard's first step, by id. Nothing
/// is picked until the user picks: a run starts only from a deliberate choice.
final class DiagnosticsProviderChoiceProvider
    extends $NotifierProvider<DiagnosticsProviderChoice, int?> {
  /// The provider picked in the diagnostics wizard's first step, by id. Nothing
  /// is picked until the user picks: a run starts only from a deliberate choice.
  DiagnosticsProviderChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diagnosticsProviderChoiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diagnosticsProviderChoiceHash();

  @$internal
  @override
  DiagnosticsProviderChoice create() => DiagnosticsProviderChoice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$diagnosticsProviderChoiceHash() =>
    r'94be5b9092db628270405d9bcb37a526fc564317';

/// The provider picked in the diagnostics wizard's first step, by id. Nothing
/// is picked until the user picks: a run starts only from a deliberate choice.

abstract class _$DiagnosticsProviderChoice extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
