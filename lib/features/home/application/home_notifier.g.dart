// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Last used first and never used last; a tie keeps the store's own order.
///
/// Not `whenData`: a stream that fails before its first value is loading with
/// the error attached, and `whenData` hands that on as plain loading.

@ProviderFor(providersByLastUse)
final providersByLastUseProvider = ProvidersByLastUseProvider._();

/// Last used first and never used last; a tie keeps the store's own order.
///
/// Not `whenData`: a stream that fails before its first value is loading with
/// the error attached, and `whenData` hands that on as plain loading.

final class ProvidersByLastUseProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProviderWithServers>>,
          AsyncValue<List<ProviderWithServers>>,
          AsyncValue<List<ProviderWithServers>>
        >
    with $Provider<AsyncValue<List<ProviderWithServers>>> {
  /// Last used first and never used last; a tie keeps the store's own order.
  ///
  /// Not `whenData`: a stream that fails before its first value is loading with
  /// the error attached, and `whenData` hands that on as plain loading.
  ProvidersByLastUseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'providersByLastUseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$providersByLastUseHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ProviderWithServers>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ProviderWithServers>> create(Ref ref) {
    return providersByLastUse(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ProviderWithServers>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<ProviderWithServers>>>(value),
    );
  }
}

String _$providersByLastUseHash() =>
    r'a2bda9e1239e1a9bae099ef719b163e8d3914cc3';

/// True from launch until the core has said what it is doing: `initialize()`
/// replays a live session's status once it has registered the status port, and
/// says nothing when there is no tunnel, so the end of that call is the signal,
/// not the first event. Until then [connectionPhase] answers `disconnected`
/// only because nothing has answered yet.

@ProviderFor(coreCollecting)
final coreCollectingProvider = CoreCollectingProvider._();

/// True from launch until the core has said what it is doing: `initialize()`
/// replays a live session's status once it has registered the status port, and
/// says nothing when there is no tunnel, so the end of that call is the signal,
/// not the first event. Until then [connectionPhase] answers `disconnected`
/// only because nothing has answered yet.

final class CoreCollectingProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// True from launch until the core has said what it is doing: `initialize()`
  /// replays a live session's status once it has registered the status port, and
  /// says nothing when there is no tunnel, so the end of that call is the signal,
  /// not the first event. Until then [connectionPhase] answers `disconnected`
  /// only because nothing has answered yet.
  CoreCollectingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'coreCollectingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$coreCollectingHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return coreCollecting(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$coreCollectingHash() => r'e8ed24cc31e6aa7ffd0790e3c6051366ed8b34ca';

/// A geo-preparation failure rides its own signal, not the connect result: the
/// connect reporter speaks on failure alone, and a session without its geo files
/// still connects. The warning reads the same whatever the cause, so the shell
/// toasts on each increment and the count carries no more than the fact.

@ProviderFor(GeoPrepWarning)
final geoPrepWarningProvider = GeoPrepWarningProvider._();

/// A geo-preparation failure rides its own signal, not the connect result: the
/// connect reporter speaks on failure alone, and a session without its geo files
/// still connects. The warning reads the same whatever the cause, so the shell
/// toasts on each increment and the count carries no more than the fact.
final class GeoPrepWarningProvider
    extends $NotifierProvider<GeoPrepWarning, int> {
  /// A geo-preparation failure rides its own signal, not the connect result: the
  /// connect reporter speaks on failure alone, and a session without its geo files
  /// still connects. The warning reads the same whatever the cause, so the shell
  /// toasts on each increment and the count carries no more than the fact.
  GeoPrepWarningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoPrepWarningProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoPrepWarningHash();

  @$internal
  @override
  GeoPrepWarning create() => GeoPrepWarning();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$geoPrepWarningHash() => r'ba60801940805049ed4ddc66da79ad614a1cefd5';

/// A geo-preparation failure rides its own signal, not the connect result: the
/// connect reporter speaks on failure alone, and a session without its geo files
/// still connects. The warning reads the same whatever the cause, so the shell
/// toasts on each increment and the count carries no more than the fact.

abstract class _$GeoPrepWarning extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// How the add stepper waits between a transient first fetch and its retry.
/// A provider of its own so a test need not sit out the seconds.

@ProviderFor(firstFetchWait)
final firstFetchWaitProvider = FirstFetchWaitProvider._();

/// How the add stepper waits between a transient first fetch and its retry.
/// A provider of its own so a test need not sit out the seconds.

final class FirstFetchWaitProvider
    extends
        $FunctionalProvider<
          Future<void> Function(Duration),
          Future<void> Function(Duration),
          Future<void> Function(Duration)
        >
    with $Provider<Future<void> Function(Duration)> {
  /// How the add stepper waits between a transient first fetch and its retry.
  /// A provider of its own so a test need not sit out the seconds.
  FirstFetchWaitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firstFetchWaitProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firstFetchWaitHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function(Duration)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function(Duration) create(Ref ref) {
    return firstFetchWait(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function(Duration) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function(Duration)>(
        value,
      ),
    );
  }
}

String _$firstFetchWaitHash() => r'2c17c161e3fbe10597be4ea9ab06fb879c1fd813';

/// The connect button lives in the shell, so every destination acts through
/// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
/// through a connect.

@ProviderFor(HomeController)
final homeControllerProvider = HomeControllerProvider._();

/// The connect button lives in the shell, so every destination acts through
/// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
/// through a connect.
final class HomeControllerProvider
    extends $NotifierProvider<HomeController, HomeState> {
  /// The connect button lives in the shell, so every destination acts through
  /// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
  /// through a connect.
  HomeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeControllerHash();

  @$internal
  @override
  HomeController create() => HomeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeState>(value),
    );
  }
}

String _$homeControllerHash() => r'452016e1be37e3f331131f04706245c82062beb2';

/// The connect button lives in the shell, so every destination acts through
/// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
/// through a connect.

abstract class _$HomeController extends $Notifier<HomeState> {
  HomeState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HomeState, HomeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HomeState, HomeState>,
              HomeState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
