// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'first_run_import_launch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether a provider's import link started this run (OM5): the add step is
/// then left out of the first run, since the import is already under way.

@ProviderFor(FirstRunImportLaunch)
final firstRunImportLaunchProvider = FirstRunImportLaunchProvider._();

/// Whether a provider's import link started this run (OM5): the add step is
/// then left out of the first run, since the import is already under way.
final class FirstRunImportLaunchProvider
    extends $NotifierProvider<FirstRunImportLaunch, bool> {
  /// Whether a provider's import link started this run (OM5): the add step is
  /// then left out of the first run, since the import is already under way.
  FirstRunImportLaunchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firstRunImportLaunchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firstRunImportLaunchHash();

  @$internal
  @override
  FirstRunImportLaunch create() => FirstRunImportLaunch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$firstRunImportLaunchHash() =>
    r'afca4c755a95198c2acaa0a95005ddae58c0b6a5';

/// Whether a provider's import link started this run (OM5): the add step is
/// then left out of the first run, since the import is already under way.

abstract class _$FirstRunImportLaunch extends $Notifier<bool> {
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
