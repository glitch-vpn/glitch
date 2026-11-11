// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logs_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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

String _$logsControllerHash() => r'2fdbd8c8a7736fa4364740c9d860e40e52b5e068';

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
