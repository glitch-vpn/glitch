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
/// so the ring is cut after it by identity.

@ProviderFor(LogsClearedMark)
final logsClearedMarkProvider = LogsClearedMarkProvider._();

/// The newest line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity.
final class LogsClearedMarkProvider
    extends $NotifierProvider<LogsClearedMark, VpnLog?> {
  /// The newest line Clear emptied the list of, held for the session so that
  /// leaving Logs and opening it again does not seed the lines back from the
  /// plugin's ring. A line is the same instance in the ring and on the stream,
  /// so the ring is cut after it by identity.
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

String _$logsClearedMarkHash() => r'1cc87d13c692982cad3fc979975a01f76bcb57bc';

/// The newest line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity.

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

String _$logsControllerHash() => r'89bcac936bbea9bb4110f71a095a66048a20fe53';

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
