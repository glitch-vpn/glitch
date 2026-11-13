// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnostics_provider_choice.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The provider the user picked in the diagnostics wizard's first step, by id;
/// null until they pick.

@ProviderFor(DiagnosticsProviderChoice)
final diagnosticsProviderChoiceProvider = DiagnosticsProviderChoiceProvider._();

/// The provider the user picked in the diagnostics wizard's first step, by id;
/// null until they pick.
final class DiagnosticsProviderChoiceProvider
    extends $NotifierProvider<DiagnosticsProviderChoice, int?> {
  /// The provider the user picked in the diagnostics wizard's first step, by id;
  /// null until they pick.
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

/// The provider the user picked in the diagnostics wizard's first step, by id;
/// null until they pick.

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

/// The provider the step has picked: the user's pick, else the provider of the
/// stored selection, else the first with servers. Null when none has servers.

@ProviderFor(pickedDiagnosticsProvider)
final pickedDiagnosticsProviderProvider = PickedDiagnosticsProviderProvider._();

/// The provider the step has picked: the user's pick, else the provider of the
/// stored selection, else the first with servers. Null when none has servers.

final class PickedDiagnosticsProviderProvider
    extends $FunctionalProvider<int?, int?, int?>
    with $Provider<int?> {
  /// The provider the step has picked: the user's pick, else the provider of the
  /// stored selection, else the first with servers. Null when none has servers.
  PickedDiagnosticsProviderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pickedDiagnosticsProviderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pickedDiagnosticsProviderHash();

  @$internal
  @override
  $ProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int? create(Ref ref) {
    return pickedDiagnosticsProvider(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$pickedDiagnosticsProviderHash() =>
    r'06c9a41524a2d67d2d7a6c9c9b02c07486e86d07';
