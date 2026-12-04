// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_update.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(selfUpdateSupported)
final selfUpdateSupportedProvider = SelfUpdateSupportedProvider._();

final class SelfUpdateSupportedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  SelfUpdateSupportedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selfUpdateSupportedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selfUpdateSupportedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return selfUpdateSupported(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$selfUpdateSupportedHash() =>
    r'd22562c624b5829eef115992c19a24407ccee45e';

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

/// Where «Update» leads: Google Play's page for an install from Play, in-app
/// self-update for the GitHub Android flavour, and the release's page for
/// everything else.

@ProviderFor(appUpdateTarget)
final appUpdateTargetProvider = AppUpdateTargetProvider._();

/// Where «Update» leads: Google Play's page for an install from Play, in-app
/// self-update for the GitHub Android flavour, and the release's page for
/// everything else.

final class AppUpdateTargetProvider
    extends
        $FunctionalProvider<
          AsyncValue<AppUpdateTarget>,
          AppUpdateTarget,
          FutureOr<AppUpdateTarget>
        >
    with $FutureModifier<AppUpdateTarget>, $FutureProvider<AppUpdateTarget> {
  /// Where «Update» leads: Google Play's page for an install from Play, in-app
  /// self-update for the GitHub Android flavour, and the release's page for
  /// everything else.
  AppUpdateTargetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdateTargetProvider',
        isAutoDispose: false,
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

String _$appUpdateTargetHash() => r'544df1cb49b26910e2ff5ea396cf318efb9f5c04';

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

String _$appUpdateHash() => r'95022a01c06034caa237394f4d42ee3572c0ca4e';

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

/// The newer release the last check found, whether or not the centre still
/// lists its notice; null once the running version is that one or later.

@ProviderFor(waitingVersion)
final waitingVersionProvider = WaitingVersionProvider._();

/// The newer release the last check found, whether or not the centre still
/// lists its notice; null once the running version is that one or later.

final class WaitingVersionProvider
    extends
        $FunctionalProvider<WaitingVersion?, WaitingVersion?, WaitingVersion?>
    with $Provider<WaitingVersion?> {
  /// The newer release the last check found, whether or not the centre still
  /// lists its notice; null once the running version is that one or later.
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

String _$waitingVersionHash() => r'9dde3c6b0f2b803ee5f8767f9fe4506057e8698b';

@ProviderFor(newestVersionNotice)
final newestVersionNoticeProvider = NewestVersionNoticeProvider._();

final class NewestVersionNoticeProvider
    extends
        $FunctionalProvider<
          AsyncValue<NoticeItem?>,
          NoticeItem?,
          Stream<NoticeItem?>
        >
    with $FutureModifier<NoticeItem?>, $StreamProvider<NoticeItem?> {
  NewestVersionNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'newestVersionNoticeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$newestVersionNoticeHash();

  @$internal
  @override
  $StreamProviderElement<NoticeItem?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<NoticeItem?> create(Ref ref) {
    return newestVersionNotice(ref);
  }
}

String _$newestVersionNoticeHash() =>
    r'9dfcd2db9e1621b167946b3a2e44376229909da0';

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
