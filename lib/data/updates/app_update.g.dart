// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_update.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(installedFromPlay)
final installedFromPlayProvider = InstalledFromPlayProvider._();

final class InstalledFromPlayProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  InstalledFromPlayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'installedFromPlayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$installedFromPlayHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return installedFromPlay(ref);
  }
}

String _$installedFromPlayHash() => r'c638a3493ea7b999db78e653cd9fd60c47e18319';

@ProviderFor(appUpdateChecker)
final appUpdateCheckerProvider = AppUpdateCheckerProvider._();

final class AppUpdateCheckerProvider
    extends
        $FunctionalProvider<
          AppUpdateChecker,
          AppUpdateChecker,
          AppUpdateChecker
        >
    with $Provider<AppUpdateChecker> {
  AppUpdateCheckerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdateCheckerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appUpdateCheckerHash();

  @$internal
  @override
  $ProviderElement<AppUpdateChecker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppUpdateChecker create(Ref ref) {
    return appUpdateChecker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUpdateChecker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppUpdateChecker>(value),
    );
  }
}

String _$appUpdateCheckerHash() => r'cb95f36ea1e142ed1b41ed7786e38fecf6dd8513';

/// Where «Update» leads: Google Play's page for an install from Play, the
/// release's page for everything else.

@ProviderFor(appUpdateTarget)
final appUpdateTargetProvider = AppUpdateTargetProvider._();

/// Where «Update» leads: Google Play's page for an install from Play, the
/// release's page for everything else.

final class AppUpdateTargetProvider
    extends
        $FunctionalProvider<
          AsyncValue<AppUpdateTarget>,
          AppUpdateTarget,
          FutureOr<AppUpdateTarget>
        >
    with $FutureModifier<AppUpdateTarget>, $FutureProvider<AppUpdateTarget> {
  /// Where «Update» leads: Google Play's page for an install from Play, the
  /// release's page for everything else.
  AppUpdateTargetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdateTargetProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appUpdateTargetHash();

  @$internal
  @override
  $FutureProviderElement<AppUpdateTarget> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AppUpdateTarget> create(Ref ref) {
    return appUpdateTarget(ref);
  }
}

String _$appUpdateTargetHash() => r'799798dde420873e51ab1352dccd76dc203515e6';

@ProviderFor(AppUpdate)
final appUpdateProvider = AppUpdateProvider._();

final class AppUpdateProvider
    extends $NotifierProvider<AppUpdate, AppUpdateState> {
  AppUpdateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appUpdateHash();

  @$internal
  @override
  AppUpdate create() => AppUpdate();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUpdateState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppUpdateState>(value),
    );
  }
}

String _$appUpdateHash() => r'3d010d13e15125235de8280949562a6822d6b902';

abstract class _$AppUpdate extends $Notifier<AppUpdateState> {
  AppUpdateState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppUpdateState, AppUpdateState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppUpdateState, AppUpdateState>,
              AppUpdateState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The release notice standing now, whichever check recorded it.

@ProviderFor(waitingVersion)
final waitingVersionProvider = WaitingVersionProvider._();

/// The release notice standing now, whichever check recorded it.

final class WaitingVersionProvider
    extends
        $FunctionalProvider<WaitingVersion?, WaitingVersion?, WaitingVersion?>
    with $Provider<WaitingVersion?> {
  /// The release notice standing now, whichever check recorded it.
  WaitingVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'waitingVersionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$waitingVersionHash();

  @$internal
  @override
  $ProviderElement<WaitingVersion?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WaitingVersion? create(Ref ref) {
    return waitingVersion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WaitingVersion? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WaitingVersion?>(value),
    );
  }
}

String _$waitingVersionHash() => r'13736212f54a9a853b1f9484a9f83e4672a4ad87';

/// Every notice the repository lists, for what is watched by kind here.

@ProviderFor(noticeItemsStream)
final noticeItemsStreamProvider = NoticeItemsStreamProvider._();

/// Every notice the repository lists, for what is watched by kind here.

final class NoticeItemsStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NoticeItem>>,
          List<NoticeItem>,
          Stream<List<NoticeItem>>
        >
    with $FutureModifier<List<NoticeItem>>, $StreamProvider<List<NoticeItem>> {
  /// Every notice the repository lists, for what is watched by kind here.
  NoticeItemsStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeItemsStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeItemsStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<NoticeItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<NoticeItem>> create(Ref ref) {
    return noticeItemsStream(ref);
  }
}

String _$noticeItemsStreamHash() => r'96c8369cdf9446fd325ee4bde4b93056c2558a16';

@ProviderFor(appUpdateView)
final appUpdateViewProvider = AppUpdateViewProvider._();

final class AppUpdateViewProvider
    extends $FunctionalProvider<AppUpdateView, AppUpdateView, AppUpdateView>
    with $Provider<AppUpdateView> {
  AppUpdateViewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdateViewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appUpdateViewHash();

  @$internal
  @override
  $ProviderElement<AppUpdateView> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppUpdateView create(Ref ref) {
    return appUpdateView(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUpdateView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppUpdateView>(value),
    );
  }
}

String _$appUpdateViewHash() => r'c234641df1fedd364dd5e8458d96e38a13e0d50b';
