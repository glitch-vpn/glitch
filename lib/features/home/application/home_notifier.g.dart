// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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

String _$coreCollectingHash() => r'a0d1704728173b0b2ffa78667603730f90c4d1f7';

/// The core has not spoken, or the saved servers are not read yet.

@ProviderFor(homeCollecting)
final homeCollectingProvider = HomeCollectingProvider._();

/// The core has not spoken, or the saved servers are not read yet.

final class HomeCollectingProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// The core has not spoken, or the saved servers are not read yet.
  HomeCollectingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeCollectingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeCollectingHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return homeCollecting(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$homeCollectingHash() => r'676673a7d001e7e8ccdfffc64e7660d585cdef4c';

/// A warning about a session's geo rules rides its own signal, not the connect
/// result: the connect reporter speaks on failure alone, and a session without
/// its geo files still connects. The count tells one raise from the next with
/// the same words.

@ProviderFor(SessionGeoWarning)
final sessionGeoWarningProvider = SessionGeoWarningProvider._();

/// A warning about a session's geo rules rides its own signal, not the connect
/// result: the connect reporter speaks on failure alone, and a session without
/// its geo files still connects. The count tells one raise from the next with
/// the same words.
final class SessionGeoWarningProvider
    extends
        $NotifierProvider<
          SessionGeoWarning,
          ({int count, GeoWarning warning})?
        > {
  /// A warning about a session's geo rules rides its own signal, not the connect
  /// result: the connect reporter speaks on failure alone, and a session without
  /// its geo files still connects. The count tells one raise from the next with
  /// the same words.
  SessionGeoWarningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionGeoWarningProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionGeoWarningHash();

  @$internal
  @override
  SessionGeoWarning create() => SessionGeoWarning();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({int count, GeoWarning warning})? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({int count, GeoWarning warning})?>(
        value,
      ),
    );
  }
}

String _$sessionGeoWarningHash() => r'3626a5d7ad95d90d09363fb44511449093ceb6f4';

/// A warning about a session's geo rules rides its own signal, not the connect
/// result: the connect reporter speaks on failure alone, and a session without
/// its geo files still connects. The count tells one raise from the next with
/// the same words.

abstract class _$SessionGeoWarning
    extends $Notifier<({int count, GeoWarning warning})?> {
  ({int count, GeoWarning warning})? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ({int count, GeoWarning warning})?,
              ({int count, GeoWarning warning})?
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ({int count, GeoWarning warning})?,
                ({int count, GeoWarning warning})?
              >,
              ({int count, GeoWarning warning})?,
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

String _$homeControllerHash() => r'd2eb91aacfbc17f22b78afc24f9aa874b94d432d';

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

@ProviderFor(SilentPool)
final silentPoolProvider = SilentPoolProvider._();

final class SilentPoolProvider extends $NotifierProvider<SilentPool, void> {
  SilentPoolProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'silentPoolProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$silentPoolHash();

  @$internal
  @override
  SilentPool create() => SilentPool();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$silentPoolHash() => r'8441011c15b7394ba44c306d6338e64671c8abd2';

abstract class _$SilentPool extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
