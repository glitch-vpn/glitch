// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logs_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(logsSharer)
final logsSharerProvider = LogsSharerProvider._();

final class LogsSharerProvider
    extends $FunctionalProvider<LogsSharer, LogsSharer, LogsSharer>
    with $Provider<LogsSharer> {
  LogsSharerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logsSharerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logsSharerHash();

  @$internal
  @override
  $ProviderElement<LogsSharer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LogsSharer create(Ref ref) {
    return logsSharer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LogsSharer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LogsSharer>(value),
    );
  }
}

String _$logsSharerHash() => r'b16aa7bedeaf279bf6c411a754a241ab775f4145';

@ProviderFor(LogsController)
final logsControllerProvider = LogsControllerProvider._();

final class LogsControllerProvider
    extends $NotifierProvider<LogsController, LogsState> {
  LogsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logsControllerHash();

  @$internal
  @override
  LogsController create() => LogsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LogsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LogsState>(value),
    );
  }
}

String _$logsControllerHash() => r'7d6eda7eff345ed4a546750f73d1a63d849ddd56';

abstract class _$LogsController extends $Notifier<LogsState> {
  LogsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LogsState, LogsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LogsState, LogsState>,
              LogsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
