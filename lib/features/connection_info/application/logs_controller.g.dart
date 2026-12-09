// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logs_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The newest line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity. An automatic start is not in the
/// ring: when Clear's newest line is one, lines from that moment and earlier
/// stay hidden by time.

@ProviderFor(LogsClearedMark)
final logsClearedMarkProvider = LogsClearedMarkProvider._();

/// The newest line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity. An automatic start is not in the
/// ring: when Clear's newest line is one, lines from that moment and earlier
/// stay hidden by time.
final class LogsClearedMarkProvider
    extends $NotifierProvider<LogsClearedMark, VpnLog?> {
  /// The newest line Clear emptied the list of, held for the session so that
  /// leaving Logs and opening it again does not seed the lines back from the
  /// plugin's ring. A line is the same instance in the ring and on the stream,
  /// so the ring is cut after it by identity. An automatic start is not in the
  /// ring: when Clear's newest line is one, lines from that moment and earlier
  /// stay hidden by time.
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

String _$logsClearedMarkHash() => r'7dc074ccb228f49f5c5d1bb3cfe8dca3ec67404c';

/// The newest line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity. An automatic start is not in the
/// ring: when Clear's newest line is one, lines from that moment and earlier
/// stay hidden by time.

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

String _$logsControllerHash() => r'ae810e922f7f54866b39112f4187cdc8ac3046af';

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
