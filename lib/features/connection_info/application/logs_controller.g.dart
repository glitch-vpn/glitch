// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logs_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The last line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity. An automatic start is not in the
/// ring. [newestClearedAt] hides one at or before the newest time Clear
/// removed: the core's lines stay in arrival order, so the last line is not
/// that time.

@ProviderFor(LogsClearedMark)
final logsClearedMarkProvider = LogsClearedMarkProvider._();

/// The last line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity. An automatic start is not in the
/// ring. [newestClearedAt] hides one at or before the newest time Clear
/// removed: the core's lines stay in arrival order, so the last line is not
/// that time.
final class LogsClearedMarkProvider
    extends $NotifierProvider<LogsClearedMark, VpnLog?> {
  /// The last line Clear emptied the list of, held for the session so that
  /// leaving Logs and opening it again does not seed the lines back from the
  /// plugin's ring. A line is the same instance in the ring and on the stream,
  /// so the ring is cut after it by identity. An automatic start is not in the
  /// ring. [newestClearedAt] hides one at or before the newest time Clear
  /// removed: the core's lines stay in arrival order, so the last line is not
  /// that time.
  LogsClearedMarkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logsClearedMarkProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logsClearedMarkHash();

  @$internal
  @override
  LogsClearedMark create() => LogsClearedMark();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VpnLog? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VpnLog?>(value),
    );
  }
}

String _$logsClearedMarkHash() => r'6450b72fad82e472df8835137d68d17a07f223b7';

/// The last line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity. An automatic start is not in the
/// ring. [newestClearedAt] hides one at or before the newest time Clear
/// removed: the core's lines stay in arrival order, so the last line is not
/// that time.

abstract class _$LogsClearedMark extends $Notifier<VpnLog?> {
  VpnLog? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VpnLog?, VpnLog?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VpnLog?, VpnLog?>,
              VpnLog?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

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

String _$logsControllerHash() => r'e2b68eb06ff8de8eddc902c075fa7a71bf6512b7';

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
