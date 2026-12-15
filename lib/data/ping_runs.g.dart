// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ping_runs.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PingRuns)
final pingRunsProvider = PingRunsProvider._();

final class PingRunsProvider extends $NotifierProvider<PingRuns, PingRunsView> {
  PingRunsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pingRunsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pingRunsHash();

  @$internal
  @override
  PingRuns create() => PingRuns();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PingRunsView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PingRunsView>(value),
    );
  }
}

String _$pingRunsHash() => r'f9fae005e348edcde125271d5dbfb7d507ea49b8';

abstract class _$PingRuns extends $Notifier<PingRunsView> {
  PingRunsView build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PingRunsView, PingRunsView>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PingRunsView, PingRunsView>,
              PingRunsView,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
