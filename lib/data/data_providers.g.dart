// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'9c75254f07518c006b9fe367357388bd886b483b';

@ProviderFor(vpnService)
final vpnServiceProvider = VpnServiceProvider._();

final class VpnServiceProvider
    extends $FunctionalProvider<VpnService, VpnService, VpnService>
    with $Provider<VpnService> {
  VpnServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vpnServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vpnServiceHash();

  @$internal
  @override
  $ProviderElement<VpnService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VpnService create(Ref ref) {
    return vpnService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VpnService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VpnService>(value),
    );
  }
}

String _$vpnServiceHash() => r'f2d4e96f08ee26db8cc0ec6f60cf2c8bf55483cb';

/// Windows' proxy setting; null on a system whose setting the app leaves alone.

@ProviderFor(systemProxy)
final systemProxyProvider = SystemProxyProvider._();

/// Windows' proxy setting; null on a system whose setting the app leaves alone.

final class SystemProxyProvider
    extends $FunctionalProvider<SystemProxy?, SystemProxy?, SystemProxy?>
    with $Provider<SystemProxy?> {
  /// Windows' proxy setting; null on a system whose setting the app leaves alone.
  SystemProxyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemProxyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemProxyHash();

  @$internal
  @override
  $ProviderElement<SystemProxy?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SystemProxy? create(Ref ref) {
    return systemProxy(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SystemProxy? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SystemProxy?>(value),
    );
  }
}

String _$systemProxyHash() => r'263cba06f2f92c15abcae7254a9900e6362398cd';

/// Tells [VpnService] every stored server, the proxy modes' login and
/// password, and the hosts its subscriptions are fetched from, so what a refusal
/// or a shared record hides does not depend on a connect having run in this
/// process. A provider of its own and not part of [vpnService]: the
/// repositories read the service, and the service cannot read them back.

@ProviderFor(vpnStoredRecords)
final vpnStoredRecordsProvider = VpnStoredRecordsProvider._();

/// Tells [VpnService] every stored server, the proxy modes' login and
/// password, and the hosts its subscriptions are fetched from, so what a refusal
/// or a shared record hides does not depend on a connect having run in this
/// process. A provider of its own and not part of [vpnService]: the
/// repositories read the service, and the service cannot read them back.

final class VpnStoredRecordsProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Tells [VpnService] every stored server, the proxy modes' login and
  /// password, and the hosts its subscriptions are fetched from, so what a refusal
  /// or a shared record hides does not depend on a connect having run in this
  /// process. A provider of its own and not part of [vpnService]: the
  /// repositories read the service, and the service cannot read them back.
  VpnStoredRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vpnStoredRecordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vpnStoredRecordsHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return vpnStoredRecords(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$vpnStoredRecordsHash() => r'9e8848f746b9890295e8bbfb4f31d2e6aac7dec1';

@ProviderFor(_subscriptionHosts)
final _subscriptionHostsProvider = _SubscriptionHostsProvider._();

final class _SubscriptionHostsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  _SubscriptionHostsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_subscriptionHostsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_subscriptionHostsHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return _subscriptionHosts(ref);
  }
}

String _$_subscriptionHostsHash() =>
    r'07c70b680a120bfb674e0ef0829164026f7f446e';

@ProviderFor(installedAppsSource)
final installedAppsSourceProvider = InstalledAppsSourceProvider._();

final class InstalledAppsSourceProvider
    extends
        $FunctionalProvider<
          InstalledAppsSource,
          InstalledAppsSource,
          InstalledAppsSource
        >
    with $Provider<InstalledAppsSource> {
  InstalledAppsSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'installedAppsSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$installedAppsSourceHash();

  @$internal
  @override
  $ProviderElement<InstalledAppsSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InstalledAppsSource create(Ref ref) {
    return installedAppsSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InstalledAppsSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InstalledAppsSource>(value),
    );
  }
}

String _$installedAppsSourceHash() =>
    r'2dc8be9f575c063d784358bfad88135ef25583d5';

@ProviderFor(runningProcessesSource)
final runningProcessesSourceProvider = RunningProcessesSourceProvider._();

final class RunningProcessesSourceProvider
    extends
        $FunctionalProvider<
          RunningProcessesSource,
          RunningProcessesSource,
          RunningProcessesSource
        >
    with $Provider<RunningProcessesSource> {
  RunningProcessesSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'runningProcessesSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$runningProcessesSourceHash();

  @$internal
  @override
  $ProviderElement<RunningProcessesSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RunningProcessesSource create(Ref ref) {
    return runningProcessesSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RunningProcessesSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RunningProcessesSource>(value),
    );
  }
}

String _$runningProcessesSourceHash() =>
    r'0a89d5094435f20ad41f0da146c88d31e6f50bfb';

/// Starts listening for server reports before the core can replay a session.
/// Callers watch the result so a native library that cannot load is reported
/// as a permanent failure.

@ProviderFor(vpnInitialization)
final vpnInitializationProvider = VpnInitializationProvider._();

/// Starts listening for server reports before the core can replay a session.
/// Callers watch the result so a native library that cannot load is reported
/// as a permanent failure.

final class VpnInitializationProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<void, ConnectFailure>>,
          Result<void, ConnectFailure>,
          FutureOr<Result<void, ConnectFailure>>
        >
    with
        $FutureModifier<Result<void, ConnectFailure>>,
        $FutureProvider<Result<void, ConnectFailure>> {
  /// Starts listening for server reports before the core can replay a session.
  /// Callers watch the result so a native library that cannot load is reported
  /// as a permanent failure.
  VpnInitializationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vpnInitializationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vpnInitializationHash();

  @$internal
  @override
  $FutureProviderElement<Result<void, ConnectFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<void, ConnectFailure>> create(Ref ref) {
    return vpnInitialization(ref);
  }
}

String _$vpnInitializationHash() => r'3fc0dc6162d1e8a0585fc1841dcd73ad631e07ca';

/// Every start the core refused after the connect returned Ok, and every
/// session it ended by an error of its own.

@ProviderFor(engineRefusals)
final engineRefusalsProvider = EngineRefusalsProvider._();

/// Every start the core refused after the connect returned Ok, and every
/// session it ended by an error of its own.

final class EngineRefusalsProvider
    extends
        $FunctionalProvider<
          AsyncValue<ReportedConnectFailure>,
          ReportedConnectFailure,
          Stream<ReportedConnectFailure>
        >
    with
        $FutureModifier<ReportedConnectFailure>,
        $StreamProvider<ReportedConnectFailure> {
  /// Every start the core refused after the connect returned Ok, and every
  /// session it ended by an error of its own.
  EngineRefusalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'engineRefusalsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$engineRefusalsHash();

  @$internal
  @override
  $StreamProviderElement<ReportedConnectFailure> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ReportedConnectFailure> create(Ref ref) {
    return engineRefusals(ref);
  }
}

String _$engineRefusalsHash() => r'4cc1aa174b3542707fcbfc04bfd0799f8144b358';

/// Read only once the library has loaded, and never an error: the service
/// answers no versions for a core that did not start, so the page draws dashes.

@ProviderFor(coreVersions)
final coreVersionsProvider = CoreVersionsProvider._();

/// Read only once the library has loaded, and never an error: the service
/// answers no versions for a core that did not start, so the page draws dashes.

final class CoreVersionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<CoreVersions>,
          CoreVersions,
          FutureOr<CoreVersions>
        >
    with $FutureModifier<CoreVersions>, $FutureProvider<CoreVersions> {
  /// Read only once the library has loaded, and never an error: the service
  /// answers no versions for a core that did not start, so the page draws dashes.
  CoreVersionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'coreVersionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$coreVersionsHash();

  @$internal
  @override
  $FutureProviderElement<CoreVersions> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CoreVersions> create(Ref ref) {
    return coreVersions(ref);
  }
}

String _$coreVersionsHash() => r'41a206257b2e4cbeb498bb73c9534c944dfa9f4f';

@ProviderFor(activeConnection)
final activeConnectionProvider = ActiveConnectionProvider._();

final class ActiveConnectionProvider
    extends
        $FunctionalProvider<
          ActiveConnection,
          ActiveConnection,
          ActiveConnection
        >
    with $Provider<ActiveConnection> {
  ActiveConnectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeConnectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeConnectionHash();

  @$internal
  @override
  $ProviderElement<ActiveConnection> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ActiveConnection create(Ref ref) {
    return activeConnection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ActiveConnection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ActiveConnection>(value),
    );
  }
}

String _$activeConnectionHash() => r'7a9d517f42b89a18a05496cdc7c70341ffa6ec6e';

/// What the repositories and a refresh ask about the running tunnel. The
/// background run replaces it with the stored record, so it never reaches the
/// core.

@ProviderFor(carriedServers)
final carriedServersProvider = CarriedServersProvider._();

/// What the repositories and a refresh ask about the running tunnel. The
/// background run replaces it with the stored record, so it never reaches the
/// core.

final class CarriedServersProvider
    extends $FunctionalProvider<CarriedServers, CarriedServers, CarriedServers>
    with $Provider<CarriedServers> {
  /// What the repositories and a refresh ask about the running tunnel. The
  /// background run replaces it with the stored record, so it never reaches the
  /// core.
  CarriedServersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'carriedServersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$carriedServersHash();

  @$internal
  @override
  $ProviderElement<CarriedServers> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CarriedServers create(Ref ref) {
    return carriedServers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CarriedServers value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CarriedServers>(value),
    );
  }
}

String _$carriedServersHash() => r'1c16b461f9f0578ccbeee7eb71e31aef036a40e2';

@ProviderFor(configRepository)
final configRepositoryProvider = ConfigRepositoryProvider._();

final class ConfigRepositoryProvider
    extends
        $FunctionalProvider<
          ConfigRepository,
          ConfigRepository,
          ConfigRepository
        >
    with $Provider<ConfigRepository> {
  ConfigRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'configRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$configRepositoryHash();

  @$internal
  @override
  $ProviderElement<ConfigRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConfigRepository create(Ref ref) {
    return configRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConfigRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConfigRepository>(value),
    );
  }
}

String _$configRepositoryHash() => r'86d565e26369798b469a46f5f01cf9173ebb2503';

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          SettingsRepository,
          SettingsRepository,
          SettingsRepository
        >
    with $Provider<SettingsRepository> {
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SettingsRepository create(Ref ref) {
    return settingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsRepository>(value),
    );
  }
}

String _$settingsRepositoryHash() =>
    r'2de17899c89cd144d3e134172002d79d8b2f2dfd';

@ProviderFor(automaticStartRepository)
final automaticStartRepositoryProvider = AutomaticStartRepositoryProvider._();

final class AutomaticStartRepositoryProvider
    extends
        $FunctionalProvider<
          AutomaticStartRepository,
          AutomaticStartRepository,
          AutomaticStartRepository
        >
    with $Provider<AutomaticStartRepository> {
  AutomaticStartRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'automaticStartRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$automaticStartRepositoryHash();

  @$internal
  @override
  $ProviderElement<AutomaticStartRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AutomaticStartRepository create(Ref ref) {
    return automaticStartRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AutomaticStartRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AutomaticStartRepository>(value),
    );
  }
}

String _$automaticStartRepositoryHash() =>
    r'd34d99149ecfdda772bab9b56bffdb6d9be13aa0';

@ProviderFor(subscriptionRepository)
final subscriptionRepositoryProvider = SubscriptionRepositoryProvider._();

final class SubscriptionRepositoryProvider
    extends
        $FunctionalProvider<
          SubscriptionRepository,
          SubscriptionRepository,
          SubscriptionRepository
        >
    with $Provider<SubscriptionRepository> {
  SubscriptionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionRepositoryHash();

  @$internal
  @override
  $ProviderElement<SubscriptionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionRepository create(Ref ref) {
    return subscriptionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionRepository>(value),
    );
  }
}

String _$subscriptionRepositoryHash() =>
    r'79bdc0d421679115dfc54f9f196ca281c81f56ff';

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryHash() => r'41f4d6c70899827372884792a3b1f6d3891a7dba';

/// The words of a push. Overridden at the composition root, where the
/// translations are read.

@ProviderFor(noticePushTexts)
final noticePushTextsProvider = NoticePushTextsProvider._();

/// The words of a push. Overridden at the composition root, where the
/// translations are read.

final class NoticePushTextsProvider
    extends
        $FunctionalProvider<NoticePushTexts, NoticePushTexts, NoticePushTexts>
    with $Provider<NoticePushTexts> {
  /// The words of a push. Overridden at the composition root, where the
  /// translations are read.
  NoticePushTextsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticePushTextsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticePushTextsHash();

  @$internal
  @override
  $ProviderElement<NoticePushTexts> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticePushTexts create(Ref ref) {
    return noticePushTexts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticePushTexts value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticePushTexts>(value),
    );
  }
}

String _$noticePushTextsHash() => r'fb675102fd54ba5f5e855d207fe12e0501630b50';

/// Whether the interface is showing, which is while its lifecycle says
/// resumed: a notice is then shown by the interface itself, not posted. The
/// background run has no interface.

@ProviderFor(appOnScreen)
final appOnScreenProvider = AppOnScreenProvider._();

/// Whether the interface is showing, which is while its lifecycle says
/// resumed: a notice is then shown by the interface itself, not posted. The
/// background run has no interface.

final class AppOnScreenProvider
    extends
        $FunctionalProvider<bool Function(), bool Function(), bool Function()>
    with $Provider<bool Function()> {
  /// Whether the interface is showing, which is while its lifecycle says
  /// resumed: a notice is then shown by the interface itself, not posted. The
  /// background run has no interface.
  AppOnScreenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appOnScreenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appOnScreenHash();

  @$internal
  @override
  $ProviderElement<bool Function()> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool Function() create(Ref ref) {
    return appOnScreen(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool Function()>(value),
    );
  }
}

String _$appOnScreenHash() => r'12f76a11c52fc4d6bd9b42e0b6abc80947ea7188';

/// The notices a sweep recorded as pushed without a post because the app is on
/// screen, which the interface raises its own toast for.

@ProviderFor(noticeArrivals)
final noticeArrivalsProvider = NoticeArrivalsProvider._();

/// The notices a sweep recorded as pushed without a post because the app is on
/// screen, which the interface raises its own toast for.

final class NoticeArrivalsProvider
    extends
        $FunctionalProvider<
          StreamController<List<NoticeItem>>,
          StreamController<List<NoticeItem>>,
          StreamController<List<NoticeItem>>
        >
    with $Provider<StreamController<List<NoticeItem>>> {
  /// The notices a sweep recorded as pushed without a post because the app is on
  /// screen, which the interface raises its own toast for.
  NoticeArrivalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeArrivalsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeArrivalsHash();

  @$internal
  @override
  $ProviderElement<StreamController<List<NoticeItem>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StreamController<List<NoticeItem>> create(Ref ref) {
    return noticeArrivals(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StreamController<List<NoticeItem>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StreamController<List<NoticeItem>>>(
        value,
      ),
    );
  }
}

String _$noticeArrivalsHash() => r'3852561f70234ab865de75dad5d9c2e5ba275986';

@ProviderFor(noticeHolds)
final noticeHoldsProvider = NoticeHoldsProvider._();

final class NoticeHoldsProvider
    extends $FunctionalProvider<NoticeHolds, NoticeHolds, NoticeHolds>
    with $Provider<NoticeHolds> {
  NoticeHoldsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeHoldsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeHoldsHash();

  @$internal
  @override
  $ProviderElement<NoticeHolds> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeHolds create(Ref ref) {
    return noticeHolds(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeHolds value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeHolds>(value),
    );
  }
}

String _$noticeHoldsHash() => r'31af61a1584a8c566a1e0d8fc8528e38410ce152';

/// Whether the platform has a system shade to post notices to, which is
/// Android's. Elsewhere the pusher only hands the interface what arrives.

@ProviderFor(postsNoticesToSystem)
final postsNoticesToSystemProvider = PostsNoticesToSystemProvider._();

/// Whether the platform has a system shade to post notices to, which is
/// Android's. Elsewhere the pusher only hands the interface what arrives.

final class PostsNoticesToSystemProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the platform has a system shade to post notices to, which is
  /// Android's. Elsewhere the pusher only hands the interface what arrives.
  PostsNoticesToSystemProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'postsNoticesToSystemProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$postsNoticesToSystemHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return postsNoticesToSystem(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$postsNoticesToSystemHash() =>
    r'60ff124a7043588dea5b9c15ceaf56f5f44a4089';

/// Pushes what the sweeps record: to the system's shade where there is one,
/// and to the interface's toast while the app is on screen.

@ProviderFor(noticePusher)
final noticePusherProvider = NoticePusherProvider._();

/// Pushes what the sweeps record: to the system's shade where there is one,
/// and to the interface's toast while the app is on screen.

final class NoticePusherProvider
    extends $FunctionalProvider<NoticePusher, NoticePusher, NoticePusher>
    with $Provider<NoticePusher> {
  /// Pushes what the sweeps record: to the system's shade where there is one,
  /// and to the interface's toast while the app is on screen.
  NoticePusherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticePusherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticePusherHash();

  @$internal
  @override
  $ProviderElement<NoticePusher> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticePusher create(Ref ref) {
    return noticePusher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticePusher value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticePusher>(value),
    );
  }
}

String _$noticePusherHash() => r'c56bdb85cc4606520d4731e1428b06956e07630d';

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

final class AppVersionProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  AppVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return appVersion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$appVersionHash() => r'1fbc56f1f74d7ec882548ca7cf54f69351c0d276';

/// Delivers the moves of the stored «Through a server» choice, and settles at
/// launch one an earlier run left naming a server that is gone.

@ProviderFor(updateRouteResetter)
final updateRouteResetterProvider = UpdateRouteResetterProvider._();

/// Delivers the moves of the stored «Through a server» choice, and settles at
/// launch one an earlier run left naming a server that is gone.

final class UpdateRouteResetterProvider
    extends
        $FunctionalProvider<
          UpdateRouteResetter,
          UpdateRouteResetter,
          UpdateRouteResetter
        >
    with $Provider<UpdateRouteResetter> {
  /// Delivers the moves of the stored «Through a server» choice, and settles at
  /// launch one an earlier run left naming a server that is gone.
  UpdateRouteResetterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateRouteResetterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateRouteResetterHash();

  @$internal
  @override
  $ProviderElement<UpdateRouteResetter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UpdateRouteResetter create(Ref ref) {
    return updateRouteResetter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateRouteResetter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateRouteResetter>(value),
    );
  }
}

String _$updateRouteResetterHash() =>
    r'a1e81882617513275b7dcd981db3a80bf8fd6fb4';

/// One event for each time «Through a server» went back to another choice
/// because its server is gone. Listen from the root, so the first one arrives
/// whichever screen is open.

@ProviderFor(updateRouteResets)
final updateRouteResetsProvider = UpdateRouteResetsProvider._();

/// One event for each time «Through a server» went back to another choice
/// because its server is gone. Listen from the root, so the first one arrives
/// whichever screen is open.

final class UpdateRouteResetsProvider
    extends
        $FunctionalProvider<
          AsyncValue<UpdateRouteReset>,
          UpdateRouteReset,
          Stream<UpdateRouteReset>
        >
    with $FutureModifier<UpdateRouteReset>, $StreamProvider<UpdateRouteReset> {
  /// One event for each time «Through a server» went back to another choice
  /// because its server is gone. Listen from the root, so the first one arrives
  /// whichever screen is open.
  UpdateRouteResetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateRouteResetsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateRouteResetsHash();

  @$internal
  @override
  $StreamProviderElement<UpdateRouteReset> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<UpdateRouteReset> create(Ref ref) {
    return updateRouteResets(ref);
  }
}

String _$updateRouteResetsHash() => r'b0c54d30be33380674348b1d60f28841313fcafd';

@ProviderFor(serverRelayRoutes)
final serverRelayRoutesProvider = ServerRelayRoutesProvider._();

final class ServerRelayRoutesProvider
    extends
        $FunctionalProvider<
          ServerRelayRoutes,
          ServerRelayRoutes,
          ServerRelayRoutes
        >
    with $Provider<ServerRelayRoutes> {
  ServerRelayRoutesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverRelayRoutesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverRelayRoutesHash();

  @$internal
  @override
  $ProviderElement<ServerRelayRoutes> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ServerRelayRoutes create(Ref ref) {
    return serverRelayRoutes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ServerRelayRoutes value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ServerRelayRoutes>(value),
    );
  }
}

String _$serverRelayRoutesHash() => r'a4c527e557eb1139a14ac330cb30146c19dafc43';

/// The routes a download tries, read at each download so a change in the
/// settings reaches the next one.

@ProviderFor(updateRoutes)
final updateRoutesProvider = UpdateRoutesProvider._();

/// The routes a download tries, read at each download so a change in the
/// settings reaches the next one.

final class UpdateRoutesProvider
    extends $FunctionalProvider<UpdateRoutes, UpdateRoutes, UpdateRoutes>
    with $Provider<UpdateRoutes> {
  /// The routes a download tries, read at each download so a change in the
  /// settings reaches the next one.
  UpdateRoutesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateRoutesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateRoutesHash();

  @$internal
  @override
  $ProviderElement<UpdateRoutes> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UpdateRoutes create(Ref ref) {
    return updateRoutes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateRoutes value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateRoutes>(value),
    );
  }
}

String _$updateRoutesHash() => r'ac4eef2d43dc4cd527492375de5c576dde01c59c';

@ProviderFor(networkMeter)
final networkMeterProvider = NetworkMeterProvider._();

final class NetworkMeterProvider
    extends $FunctionalProvider<NetworkMeter, NetworkMeter, NetworkMeter>
    with $Provider<NetworkMeter> {
  NetworkMeterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'networkMeterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$networkMeterHash();

  @$internal
  @override
  $ProviderElement<NetworkMeter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NetworkMeter create(Ref ref) {
    return networkMeter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NetworkMeter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NetworkMeter>(value),
    );
  }
}

String _$networkMeterHash() => r'2bcd70e0162d112d2eb4b2536da34d56d401b7ce';

@ProviderFor(deviceNetwork)
final deviceNetworkProvider = DeviceNetworkProvider._();

final class DeviceNetworkProvider
    extends $FunctionalProvider<DeviceNetwork, DeviceNetwork, DeviceNetwork>
    with $Provider<DeviceNetwork> {
  DeviceNetworkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceNetworkProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceNetworkHash();

  @$internal
  @override
  $ProviderElement<DeviceNetwork> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceNetwork create(Ref ref) {
    return deviceNetwork(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceNetwork value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceNetwork>(value),
    );
  }
}

String _$deviceNetworkHash() => r'232e38a699a8135dbb6aba04acd22cc6440cdc22';

@ProviderFor(systemConsents)
final systemConsentsProvider = SystemConsentsProvider._();

final class SystemConsentsProvider
    extends $FunctionalProvider<SystemConsents, SystemConsents, SystemConsents>
    with $Provider<SystemConsents> {
  SystemConsentsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemConsentsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemConsentsHash();

  @$internal
  @override
  $ProviderElement<SystemConsents> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SystemConsents create(Ref ref) {
    return systemConsents(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SystemConsents value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SystemConsents>(value),
    );
  }
}

String _$systemConsentsHash() => r'ed469f5476b0a086aaa031e7228f287e71e8c150';

@ProviderFor(systemKillSwitch)
final systemKillSwitchProvider = SystemKillSwitchProvider._();

final class SystemKillSwitchProvider
    extends
        $FunctionalProvider<
          SystemKillSwitch,
          SystemKillSwitch,
          SystemKillSwitch
        >
    with $Provider<SystemKillSwitch> {
  SystemKillSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemKillSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemKillSwitchHash();

  @$internal
  @override
  $ProviderElement<SystemKillSwitch> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SystemKillSwitch create(Ref ref) {
    return systemKillSwitch(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SystemKillSwitch value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SystemKillSwitch>(value),
    );
  }
}

String _$systemKillSwitchHash() => r'562e2352c327ffdac5bf9ff9b186df56e726a798';

@ProviderFor(backgroundGate)
final backgroundGateProvider = BackgroundGateProvider._();

final class BackgroundGateProvider
    extends
        $FunctionalProvider<
          BackgroundDownloadGate,
          BackgroundDownloadGate,
          BackgroundDownloadGate
        >
    with $Provider<BackgroundDownloadGate> {
  BackgroundGateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backgroundGateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backgroundGateHash();

  @$internal
  @override
  $ProviderElement<BackgroundDownloadGate> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BackgroundDownloadGate create(Ref ref) {
    return backgroundGate(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackgroundDownloadGate value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackgroundDownloadGate>(value),
    );
  }
}

String _$backgroundGateHash() => r'e164c7a9d748f68f58b738f066966b931edef759';

@ProviderFor(subscriptionTransport)
final subscriptionTransportProvider = SubscriptionTransportProvider._();

final class SubscriptionTransportProvider
    extends
        $FunctionalProvider<
          SubscriptionTransport,
          SubscriptionTransport,
          SubscriptionTransport
        >
    with $Provider<SubscriptionTransport> {
  SubscriptionTransportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionTransportProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionTransportHash();

  @$internal
  @override
  $ProviderElement<SubscriptionTransport> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionTransport create(Ref ref) {
    return subscriptionTransport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionTransport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionTransport>(value),
    );
  }
}

String _$subscriptionTransportHash() =>
    r'352574887b61b6cd892d921a806830d234459f05';

/// The moves providers have asked for and the user has not answered.

@ProviderFor(moveOffers)
final moveOffersProvider = MoveOffersProvider._();

/// The moves providers have asked for and the user has not answered.

final class MoveOffersProvider
    extends $FunctionalProvider<MoveOffers, MoveOffers, MoveOffers>
    with $Provider<MoveOffers> {
  /// The moves providers have asked for and the user has not answered.
  MoveOffersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'moveOffersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$moveOffersHash();

  @$internal
  @override
  $ProviderElement<MoveOffers> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MoveOffers create(Ref ref) {
    return moveOffers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MoveOffers value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MoveOffers>(value),
    );
  }
}

String _$moveOffersHash() => r'938e928ce7ae90fa3e7d64c2ad5639a029c91afb';

/// The move to put to the user next, or null; follows every change.

@ProviderFor(moveOffer)
final moveOfferProvider = MoveOfferProvider._();

/// The move to put to the user next, or null; follows every change.

final class MoveOfferProvider
    extends
        $FunctionalProvider<
          AsyncValue<MoveOffer?>,
          MoveOffer?,
          Stream<MoveOffer?>
        >
    with $FutureModifier<MoveOffer?>, $StreamProvider<MoveOffer?> {
  /// The move to put to the user next, or null; follows every change.
  MoveOfferProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'moveOfferProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$moveOfferHash();

  @$internal
  @override
  $StreamProviderElement<MoveOffer?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<MoveOffer?> create(Ref ref) {
    return moveOffer(ref);
  }
}

String _$moveOfferHash() => r'a0cdf69ace1c5fca0eeac4079cfc60ab0759e20b';

@ProviderFor(subscriptionRefresher)
final subscriptionRefresherProvider = SubscriptionRefresherProvider._();

final class SubscriptionRefresherProvider
    extends
        $FunctionalProvider<
          SubscriptionRefresher,
          SubscriptionRefresher,
          SubscriptionRefresher
        >
    with $Provider<SubscriptionRefresher> {
  SubscriptionRefresherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionRefresherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionRefresherHash();

  @$internal
  @override
  $ProviderElement<SubscriptionRefresher> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionRefresher create(Ref ref) {
    return subscriptionRefresher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionRefresher value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionRefresher>(value),
    );
  }
}

String _$subscriptionRefresherHash() =>
    r'55cb5376be581450f27d3780f0ae3d73e7f82009';

/// What each provider's `Retry-After` still holds back, across restarts.

@ProviderFor(retryHolds)
final retryHoldsProvider = RetryHoldsProvider._();

/// What each provider's `Retry-After` still holds back, across restarts.

final class RetryHoldsProvider
    extends $FunctionalProvider<RetryHolds, RetryHolds, RetryHolds>
    with $Provider<RetryHolds> {
  /// What each provider's `Retry-After` still holds back, across restarts.
  RetryHoldsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'retryHoldsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$retryHoldsHash();

  @$internal
  @override
  $ProviderElement<RetryHolds> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RetryHolds create(Ref ref) {
    return retryHolds(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RetryHolds value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RetryHolds>(value),
    );
  }
}

String _$retryHoldsHash() => r'35621ddd7bfed300b46bc966d7812f638630ddcf';

/// Provided but not started here: `refreshLifecycle` drives
/// [RefreshScheduler.start] and [RefreshScheduler.stop] off the foreground
/// lifecycle.

@ProviderFor(refreshScheduler)
final refreshSchedulerProvider = RefreshSchedulerProvider._();

/// Provided but not started here: `refreshLifecycle` drives
/// [RefreshScheduler.start] and [RefreshScheduler.stop] off the foreground
/// lifecycle.

final class RefreshSchedulerProvider
    extends
        $FunctionalProvider<
          RefreshScheduler,
          RefreshScheduler,
          RefreshScheduler
        >
    with $Provider<RefreshScheduler> {
  /// Provided but not started here: `refreshLifecycle` drives
  /// [RefreshScheduler.start] and [RefreshScheduler.stop] off the foreground
  /// lifecycle.
  RefreshSchedulerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'refreshSchedulerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$refreshSchedulerHash();

  @$internal
  @override
  $ProviderElement<RefreshScheduler> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RefreshScheduler create(Ref ref) {
    return refreshScheduler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RefreshScheduler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RefreshScheduler>(value),
    );
  }
}

String _$refreshSchedulerHash() => r'6c54bb3a212242e0099b67e1896406b6a88c8240';

/// The subscriptions being fetched now, whoever asked: the person, the
/// schedule, the network that came back. The app's own try of a subscription
/// with no servers looks the same as a press on Update.

@ProviderFor(FetchingSubscriptions)
final fetchingSubscriptionsProvider = FetchingSubscriptionsProvider._();

/// The subscriptions being fetched now, whoever asked: the person, the
/// schedule, the network that came back. The app's own try of a subscription
/// with no servers looks the same as a press on Update.
final class FetchingSubscriptionsProvider
    extends $NotifierProvider<FetchingSubscriptions, Set<int>> {
  /// The subscriptions being fetched now, whoever asked: the person, the
  /// schedule, the network that came back. The app's own try of a subscription
  /// with no servers looks the same as a press on Update.
  FetchingSubscriptionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fetchingSubscriptionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fetchingSubscriptionsHash();

  @$internal
  @override
  FetchingSubscriptions create() => FetchingSubscriptions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<int>>(value),
    );
  }
}

String _$fetchingSubscriptionsHash() =>
    r'8f52a81b400c0af91482da58fdd8c05d8b2df3fc';

/// The subscriptions being fetched now, whoever asked: the person, the
/// schedule, the network that came back. The app's own try of a subscription
/// with no servers looks the same as a press on Update.

abstract class _$FetchingSubscriptions extends $Notifier<Set<int>> {
  Set<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<int>, Set<int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<int>, Set<int>>,
              Set<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ruleRepository)
final ruleRepositoryProvider = RuleRepositoryProvider._();

final class RuleRepositoryProvider
    extends $FunctionalProvider<RuleRepository, RuleRepository, RuleRepository>
    with $Provider<RuleRepository> {
  RuleRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ruleRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ruleRepositoryHash();

  @$internal
  @override
  $ProviderElement<RuleRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RuleRepository create(Ref ref) {
    return ruleRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RuleRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RuleRepository>(value),
    );
  }
}

String _$ruleRepositoryHash() => r'e3365601694ff1a726b727a8cfd38eb39cdf8b44';

@ProviderFor(geoRepository)
final geoRepositoryProvider = GeoRepositoryProvider._();

final class GeoRepositoryProvider
    extends $FunctionalProvider<GeoRepository, GeoRepository, GeoRepository>
    with $Provider<GeoRepository> {
  GeoRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoRepositoryHash();

  @$internal
  @override
  $ProviderElement<GeoRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeoRepository create(Ref ref) {
    return geoRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoRepository>(value),
    );
  }
}

String _$geoRepositoryHash() => r'b3e3218d89869926c60f0dba806af2005d00acdc';

/// Which engine of the app this container belongs to.

@ProviderFor(geoFileOwner)
final geoFileOwnerProvider = GeoFileOwnerProvider._();

/// Which engine of the app this container belongs to.

final class GeoFileOwnerProvider
    extends $FunctionalProvider<GeoFileOwner, GeoFileOwner, GeoFileOwner>
    with $Provider<GeoFileOwner> {
  /// Which engine of the app this container belongs to.
  GeoFileOwnerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoFileOwnerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoFileOwnerHash();

  @$internal
  @override
  $ProviderElement<GeoFileOwner> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeoFileOwner create(Ref ref) {
    return geoFileOwner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoFileOwner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoFileOwner>(value),
    );
  }
}

String _$geoFileOwnerHash() => r'c0e1b32e3e4db04cf935bd9ce631f91af5d2e667';

@ProviderFor(geoBlobStore)
final geoBlobStoreProvider = GeoBlobStoreProvider._();

final class GeoBlobStoreProvider
    extends $FunctionalProvider<GeoBlobStore, GeoBlobStore, GeoBlobStore>
    with $Provider<GeoBlobStore> {
  GeoBlobStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoBlobStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoBlobStoreHash();

  @$internal
  @override
  $ProviderElement<GeoBlobStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeoBlobStore create(Ref ref) {
    return geoBlobStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoBlobStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoBlobStore>(value),
    );
  }
}

String _$geoBlobStoreHash() => r'a8371a0a2f40f6417adbb768e0e4ff1cbc121be9';

@ProviderFor(geoTransport)
final geoTransportProvider = GeoTransportProvider._();

final class GeoTransportProvider
    extends $FunctionalProvider<GeoTransport, GeoTransport, GeoTransport>
    with $Provider<GeoTransport> {
  GeoTransportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoTransportProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoTransportHash();

  @$internal
  @override
  $ProviderElement<GeoTransport> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeoTransport create(Ref ref) {
    return geoTransport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoTransport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoTransport>(value),
    );
  }
}

String _$geoTransportHash() => r'99af109e50bd16e4aba9ebadbf5ea4f93ab2f8a0';

@ProviderFor(geoFetcher)
final geoFetcherProvider = GeoFetcherProvider._();

final class GeoFetcherProvider
    extends $FunctionalProvider<GeoFetcher, GeoFetcher, GeoFetcher>
    with $Provider<GeoFetcher> {
  GeoFetcherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoFetcherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoFetcherHash();

  @$internal
  @override
  $ProviderElement<GeoFetcher> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeoFetcher create(Ref ref) {
    return geoFetcher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoFetcher value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoFetcher>(value),
    );
  }
}

String _$geoFetcherHash() => r'f5807f812478b7a7da40cf4c2f44c353c28e0801';

@ProviderFor(geoPipeline)
final geoPipelineProvider = GeoPipelineProvider._();

final class GeoPipelineProvider
    extends $FunctionalProvider<GeoPipeline, GeoPipeline, GeoPipeline>
    with $Provider<GeoPipeline> {
  GeoPipelineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoPipelineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoPipelineHash();

  @$internal
  @override
  $ProviderElement<GeoPipeline> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeoPipeline create(Ref ref) {
    return geoPipeline(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoPipeline value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoPipeline>(value),
    );
  }
}

String _$geoPipelineHash() => r'311d38e7baef3a78efe0251f908e61c4d409c0bb';

@ProviderFor(builtInGeoRenewal)
final builtInGeoRenewalProvider = BuiltInGeoRenewalProvider._();

final class BuiltInGeoRenewalProvider
    extends
        $FunctionalProvider<
          BuiltInGeoRenewal,
          BuiltInGeoRenewal,
          BuiltInGeoRenewal
        >
    with $Provider<BuiltInGeoRenewal> {
  BuiltInGeoRenewalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtInGeoRenewalProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtInGeoRenewalHash();

  @$internal
  @override
  $ProviderElement<BuiltInGeoRenewal> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BuiltInGeoRenewal create(Ref ref) {
    return builtInGeoRenewal(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BuiltInGeoRenewal value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BuiltInGeoRenewal>(value),
    );
  }
}

String _$builtInGeoRenewalHash() => r'aa366360d13faa1253b5980c279920f4a7fbbbc9';

@ProviderFor(geoGroupFetcher)
final geoGroupFetcherProvider = GeoGroupFetcherProvider._();

final class GeoGroupFetcherProvider
    extends
        $FunctionalProvider<GeoGroupFetcher, GeoGroupFetcher, GeoGroupFetcher>
    with $Provider<GeoGroupFetcher> {
  GeoGroupFetcherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoGroupFetcherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoGroupFetcherHash();

  @$internal
  @override
  $ProviderElement<GeoGroupFetcher> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeoGroupFetcher create(Ref ref) {
    return geoGroupFetcher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoGroupFetcher value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoGroupFetcher>(value),
    );
  }
}

String _$geoGroupFetcherHash() => r'0822ad03d6322bb44e86684eceb4ee351f4a0991';

/// The rules that wait for a geo file and where each file stands, for every
/// screen that says so.

@ProviderFor(geoFileWaits)
final geoFileWaitsProvider = GeoFileWaitsProvider._();

/// The rules that wait for a geo file and where each file stands, for every
/// screen that says so.

final class GeoFileWaitsProvider
    extends
        $FunctionalProvider<
          AsyncValue<GeoFileWaits>,
          GeoFileWaits,
          Stream<GeoFileWaits>
        >
    with $FutureModifier<GeoFileWaits>, $StreamProvider<GeoFileWaits> {
  /// The rules that wait for a geo file and where each file stands, for every
  /// screen that says so.
  GeoFileWaitsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoFileWaitsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoFileWaitsHash();

  @$internal
  @override
  $StreamProviderElement<GeoFileWaits> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<GeoFileWaits> create(Ref ref) {
    return geoFileWaits(ref);
  }
}

String _$geoFileWaitsHash() => r'f8fdc28e4e1dbdaa4046e541ed1ed977b23b8279';

@ProviderFor(configGroups)
final configGroupsProvider = ConfigGroupsProvider._();

final class ConfigGroupsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProviderWithServers>>,
          List<ProviderWithServers>,
          Stream<List<ProviderWithServers>>
        >
    with
        $FutureModifier<List<ProviderWithServers>>,
        $StreamProvider<List<ProviderWithServers>> {
  ConfigGroupsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'configGroupsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$configGroupsHash();

  @$internal
  @override
  $StreamProviderElement<List<ProviderWithServers>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ProviderWithServers>> create(Ref ref) {
    return configGroups(ref);
  }
}

String _$configGroupsHash() => r'd13a58d53db798be501bb3985e0b365348cbcb95';

@ProviderFor(storedLinks)
final storedLinksProvider = StoredLinksProvider._();

final class StoredLinksProvider
    extends $FunctionalProvider<StoredLinks?, StoredLinks?, StoredLinks?>
    with $Provider<StoredLinks?> {
  StoredLinksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storedLinksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storedLinksHash();

  @$internal
  @override
  $ProviderElement<StoredLinks?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StoredLinks? create(Ref ref) {
    return storedLinks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StoredLinks? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StoredLinks?>(value),
    );
  }
}

String _$storedLinksHash() => r'2c7b0ec098e170233ca956c52d6c1d4a188d97e6';

@ProviderFor(storedLinkCache)
final storedLinkCacheProvider = StoredLinkCacheProvider._();

final class StoredLinkCacheProvider
    extends
        $FunctionalProvider<StoredLinkCache, StoredLinkCache, StoredLinkCache>
    with $Provider<StoredLinkCache> {
  StoredLinkCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storedLinkCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storedLinkCacheHash();

  @$internal
  @override
  $ProviderElement<StoredLinkCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StoredLinkCache create(Ref ref) {
    return storedLinkCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StoredLinkCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StoredLinkCache>(value),
    );
  }
}

String _$storedLinkCacheHash() => r'd26787f45cbdfdc89cb767f3284b5f46d8c78edb';

@ProviderFor(storedPoolSources)
final storedPoolSourcesProvider = StoredPoolSourcesFamily._();

final class StoredPoolSourcesProvider
    extends
        $FunctionalProvider<
          StoredPoolSources?,
          StoredPoolSources?,
          StoredPoolSources?
        >
    with $Provider<StoredPoolSources?> {
  StoredPoolSourcesProvider._({
    required StoredPoolSourcesFamily super.from,
    required ({bool favourites, bool routeNames}) super.argument,
  }) : super(
         retry: null,
         name: r'storedPoolSourcesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$storedPoolSourcesHash();

  @override
  String toString() {
    return r'storedPoolSourcesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<StoredPoolSources?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StoredPoolSources? create(Ref ref) {
    final argument = this.argument as ({bool favourites, bool routeNames});
    return storedPoolSources(
      ref,
      favourites: argument.favourites,
      routeNames: argument.routeNames,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StoredPoolSources? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StoredPoolSources?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is StoredPoolSourcesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$storedPoolSourcesHash() => r'e1694a12798ec12ab2d0703f167d2254a5ae8fec';

final class StoredPoolSourcesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          StoredPoolSources?,
          ({bool favourites, bool routeNames})
        > {
  StoredPoolSourcesFamily._()
    : super(
        retry: null,
        name: r'storedPoolSourcesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  StoredPoolSourcesProvider call({
    required bool favourites,
    bool routeNames = false,
  }) => StoredPoolSourcesProvider._(
    argument: (favourites: favourites, routeNames: routeNames),
    from: this,
  );

  @override
  String toString() => r'storedPoolSourcesProvider';
}

/// The servers a connect on [selection] would hand over. Null with nothing
/// chosen, and for a pool that is not known yet or that no engine carries.

@ProviderFor(choicePool)
final choicePoolProvider = ChoicePoolFamily._();

/// The servers a connect on [selection] would hand over. Null with nothing
/// chosen, and for a pool that is not known yet or that no engine carries.

final class ChoicePoolProvider
    extends $FunctionalProvider<ConnectPool?, ConnectPool?, ConnectPool?>
    with $Provider<ConnectPool?> {
  /// The servers a connect on [selection] would hand over. Null with nothing
  /// chosen, and for a pool that is not known yet or that no engine carries.
  ChoicePoolProvider._({
    required ChoicePoolFamily super.from,
    required ServerSelection? super.argument,
  }) : super(
         retry: null,
         name: r'choicePoolProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$choicePoolHash();

  @override
  String toString() {
    return r'choicePoolProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ConnectPool?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectPool? create(Ref ref) {
    final argument = this.argument as ServerSelection?;
    return choicePool(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectPool? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectPool?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChoicePoolProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$choicePoolHash() => r'5ec2e942483086c8d410abba7acac862a9f06af0';

/// The servers a connect on [selection] would hand over. Null with nothing
/// chosen, and for a pool that is not known yet or that no engine carries.

final class ChoicePoolFamily extends $Family
    with $FunctionalFamilyOverride<ConnectPool?, ServerSelection?> {
  ChoicePoolFamily._()
    : super(
        retry: null,
        name: r'choicePoolProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The servers a connect on [selection] would hand over. Null with nothing
  /// chosen, and for a pool that is not known yet or that no engine carries.

  ChoicePoolProvider call(ServerSelection? selection) =>
      ChoicePoolProvider._(argument: selection, from: this);

  @override
  String toString() => r'choicePoolProvider';
}

/// The servers of [choicePool] as the rule groups are read against them.

@ProviderFor(choiceScope)
final choiceScopeProvider = ChoiceScopeFamily._();

/// The servers of [choicePool] as the rule groups are read against them.

final class ChoiceScopeProvider
    extends $FunctionalProvider<ServerScope?, ServerScope?, ServerScope?>
    with $Provider<ServerScope?> {
  /// The servers of [choicePool] as the rule groups are read against them.
  ChoiceScopeProvider._({
    required ChoiceScopeFamily super.from,
    required ServerSelection? super.argument,
  }) : super(
         retry: null,
         name: r'choiceScopeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$choiceScopeHash();

  @override
  String toString() {
    return r'choiceScopeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ServerScope?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ServerScope? create(Ref ref) {
    final argument = this.argument as ServerSelection?;
    return choiceScope(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ServerScope? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ServerScope?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChoiceScopeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$choiceScopeHash() => r'249b35d925619a737d988f192f65b63b24ee17ac';

/// The servers of [choicePool] as the rule groups are read against them.

final class ChoiceScopeFamily extends $Family
    with $FunctionalFamilyOverride<ServerScope?, ServerSelection?> {
  ChoiceScopeFamily._()
    : super(
        retry: null,
        name: r'choiceScopeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The servers of [choicePool] as the rule groups are read against them.

  ChoiceScopeProvider call(ServerSelection? selection) =>
      ChoiceScopeProvider._(argument: selection, from: this);

  @override
  String toString() => r'choiceScopeProvider';
}

@ProviderFor(autoChoicePool)
final autoChoicePoolProvider = AutoChoicePoolFamily._();

final class AutoChoicePoolProvider
    extends
        $FunctionalProvider<
          AsyncValue<ConnectPool?>,
          ConnectPool?,
          FutureOr<ConnectPool?>
        >
    with $FutureModifier<ConnectPool?>, $FutureProvider<ConnectPool?> {
  AutoChoicePoolProvider._({
    required AutoChoicePoolFamily super.from,
    required GroupKey? super.argument,
  }) : super(
         retry: null,
         name: r'autoChoicePoolProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$autoChoicePoolHash();

  @override
  String toString() {
    return r'autoChoicePoolProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ConnectPool?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ConnectPool?> create(Ref ref) {
    final argument = this.argument as GroupKey?;
    return autoChoicePool(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AutoChoicePoolProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$autoChoicePoolHash() => r'046323f5628b2da1b5a10c4e342742752bfc6dd1';

final class AutoChoicePoolFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ConnectPool?>, GroupKey?> {
  AutoChoicePoolFamily._()
    : super(
        retry: null,
        name: r'autoChoicePoolProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AutoChoicePoolProvider call(GroupKey? group) =>
      AutoChoicePoolProvider._(argument: group, from: this);

  @override
  String toString() => r'autoChoicePoolProvider';
}

/// Provider rows offered outside Home, where there is no open list or Undo.

@ProviderFor(listedProviders)
final listedProvidersProvider = ListedProvidersProvider._();

/// Provider rows offered outside Home, where there is no open list or Undo.

final class ListedProvidersProvider
    extends
        $FunctionalProvider<
          List<ProviderWithServers>?,
          List<ProviderWithServers>?,
          List<ProviderWithServers>?
        >
    with $Provider<List<ProviderWithServers>?> {
  /// Provider rows offered outside Home, where there is no open list or Undo.
  ListedProvidersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'listedProvidersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$listedProvidersHash();

  @$internal
  @override
  $ProviderElement<List<ProviderWithServers>?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ProviderWithServers>? create(Ref ref) {
    return listedProviders(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ProviderWithServers>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ProviderWithServers>?>(value),
    );
  }
}

String _$listedProvidersHash() => r'0299f96b744da55b8178ea05edaa904563eae4cf';

/// A toast can outlive the row that asked for it. Several deletions can each
/// have a live Undo action.

@ProviderFor(ServerUndo)
final serverUndoProvider = ServerUndoProvider._();

/// A toast can outlive the row that asked for it. Several deletions can each
/// have a live Undo action.
final class ServerUndoProvider extends $NotifierProvider<ServerUndo, int> {
  /// A toast can outlive the row that asked for it. Several deletions can each
  /// have a live Undo action.
  ServerUndoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverUndoProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverUndoHash();

  @$internal
  @override
  ServerUndo create() => ServerUndo();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$serverUndoHash() => r'cd0b0de93a9cabd0840a2305068ca2869f412a1c';

/// A toast can outlive the row that asked for it. Several deletions can each
/// have a live Undo action.

abstract class _$ServerUndo extends $Notifier<int> {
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

@ProviderFor(favouritesInUse)
final favouritesInUseProvider = FavouritesInUseProvider._();

final class FavouritesInUseProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  FavouritesInUseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favouritesInUseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favouritesInUseHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return favouritesInUse(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$favouritesInUseHash() => r'3eac02b81c86c9456697cabb66804a46262f042b';

/// The groups in order, Favourites first: what the interface reads for every
/// group of servers. The providers' groups keep the store's order, or with
/// [byLastUse] the order the pickers show, last used first and never used last
/// with a tie keeping the store's. Loading while the stored groups load, and an
/// error when they failed to read.
///
/// A ping run's results stay out of these groups. Applying one would copy
/// every server, and a large run delivers a result a few times a second. The
/// badge of one server reads [UnstoredPingsView.of] for that server.
///
/// Not `whenData`: a stream that fails before its first value is loading with
/// the error attached, and `whenData` hands that on as plain loading.

@ProviderFor(serverGroups)
final serverGroupsProvider = ServerGroupsFamily._();

/// The groups in order, Favourites first: what the interface reads for every
/// group of servers. The providers' groups keep the store's order, or with
/// [byLastUse] the order the pickers show, last used first and never used last
/// with a tie keeping the store's. Loading while the stored groups load, and an
/// error when they failed to read.
///
/// A ping run's results stay out of these groups. Applying one would copy
/// every server, and a large run delivers a result a few times a second. The
/// badge of one server reads [UnstoredPingsView.of] for that server.
///
/// Not `whenData`: a stream that fails before its first value is loading with
/// the error attached, and `whenData` hands that on as plain loading.

final class ServerGroupsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ServerGroup>>,
          AsyncValue<List<ServerGroup>>,
          AsyncValue<List<ServerGroup>>
        >
    with $Provider<AsyncValue<List<ServerGroup>>> {
  /// The groups in order, Favourites first: what the interface reads for every
  /// group of servers. The providers' groups keep the store's order, or with
  /// [byLastUse] the order the pickers show, last used first and never used last
  /// with a tie keeping the store's. Loading while the stored groups load, and an
  /// error when they failed to read.
  ///
  /// A ping run's results stay out of these groups. Applying one would copy
  /// every server, and a large run delivers a result a few times a second. The
  /// badge of one server reads [UnstoredPingsView.of] for that server.
  ///
  /// Not `whenData`: a stream that fails before its first value is loading with
  /// the error attached, and `whenData` hands that on as plain loading.
  ServerGroupsProvider._({
    required ServerGroupsFamily super.from,
    required ({bool byLastUse, GroupKey? open}) super.argument,
  }) : super(
         retry: null,
         name: r'serverGroupsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$serverGroupsHash();

  @override
  String toString() {
    return r'serverGroupsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ServerGroup>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ServerGroup>> create(Ref ref) {
    final argument = this.argument as ({bool byLastUse, GroupKey? open});
    return serverGroups(
      ref,
      byLastUse: argument.byLastUse,
      open: argument.open,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ServerGroup>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<ServerGroup>>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ServerGroupsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$serverGroupsHash() => r'97add6d9d5aeade3814603633b6f2ef2df97f816';

/// The groups in order, Favourites first: what the interface reads for every
/// group of servers. The providers' groups keep the store's order, or with
/// [byLastUse] the order the pickers show, last used first and never used last
/// with a tie keeping the store's. Loading while the stored groups load, and an
/// error when they failed to read.
///
/// A ping run's results stay out of these groups. Applying one would copy
/// every server, and a large run delivers a result a few times a second. The
/// badge of one server reads [UnstoredPingsView.of] for that server.
///
/// Not `whenData`: a stream that fails before its first value is loading with
/// the error attached, and `whenData` hands that on as plain loading.

final class ServerGroupsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<List<ServerGroup>>,
          ({bool byLastUse, GroupKey? open})
        > {
  ServerGroupsFamily._()
    : super(
        retry: null,
        name: r'serverGroupsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The groups in order, Favourites first: what the interface reads for every
  /// group of servers. The providers' groups keep the store's order, or with
  /// [byLastUse] the order the pickers show, last used first and never used last
  /// with a tie keeping the store's. Loading while the stored groups load, and an
  /// error when they failed to read.
  ///
  /// A ping run's results stay out of these groups. Applying one would copy
  /// every server, and a large run delivers a result a few times a second. The
  /// badge of one server reads [UnstoredPingsView.of] for that server.
  ///
  /// Not `whenData`: a stream that fails before its first value is loading with
  /// the error attached, and `whenData` hands that on as plain loading.

  ServerGroupsProvider call({bool byLastUse = false, GroupKey? open}) =>
      ServerGroupsProvider._(
        argument: (byLastUse: byLastUse, open: open),
        from: this,
      );

  @override
  String toString() => r'serverGroupsProvider';
}

/// The results of the ping run in progress, then of the write that ends it
/// until the store has shown them. Every change is one new view, which the
/// run makes a few times a second at most, never once per result.

@ProviderFor(UnstoredPings)
final unstoredPingsProvider = UnstoredPingsProvider._();

/// The results of the ping run in progress, then of the write that ends it
/// until the store has shown them. Every change is one new view, which the
/// run makes a few times a second at most, never once per result.
final class UnstoredPingsProvider
    extends $NotifierProvider<UnstoredPings, UnstoredPingsView> {
  /// The results of the ping run in progress, then of the write that ends it
  /// until the store has shown them. Every change is one new view, which the
  /// run makes a few times a second at most, never once per result.
  UnstoredPingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unstoredPingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unstoredPingsHash();

  @$internal
  @override
  UnstoredPings create() => UnstoredPings();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UnstoredPingsView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UnstoredPingsView>(value),
    );
  }
}

String _$unstoredPingsHash() => r'dba7f2f5a5819ad8898c679de728ca98edce2483';

/// The results of the ping run in progress, then of the write that ends it
/// until the store has shown them. Every change is one new view, which the
/// run makes a few times a second at most, never once per result.

abstract class _$UnstoredPings extends $Notifier<UnstoredPingsView> {
  UnstoredPingsView build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<UnstoredPingsView, UnstoredPingsView>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<UnstoredPingsView, UnstoredPingsView>,
              UnstoredPingsView,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The providers that have a server, which is what a diagnostics run can be
/// pointed at. Null while the stored groups load or when they failed to read.

@ProviderFor(providersWithServers)
final providersWithServersProvider = ProvidersWithServersProvider._();

/// The providers that have a server, which is what a diagnostics run can be
/// pointed at. Null while the stored groups load or when they failed to read.

final class ProvidersWithServersProvider
    extends
        $FunctionalProvider<
          List<ProviderWithServers>?,
          List<ProviderWithServers>?,
          List<ProviderWithServers>?
        >
    with $Provider<List<ProviderWithServers>?> {
  /// The providers that have a server, which is what a diagnostics run can be
  /// pointed at. Null while the stored groups load or when they failed to read.
  ProvidersWithServersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'providersWithServersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$providersWithServersHash();

  @$internal
  @override
  $ProviderElement<List<ProviderWithServers>?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ProviderWithServers>? create(Ref ref) {
    return providersWithServers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ProviderWithServers>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ProviderWithServers>?>(value),
    );
  }
}

String _$providersWithServersHash() =>
    r'5297c7cf0244edf6fb3b636865ab3b1126078333';

/// The subscription state keyed by provider, so a card can look up its own
/// without the address that authorises the fetch: the projection carries none.

@ProviderFor(subscriptions)
final subscriptionsProvider = SubscriptionsProvider._();

/// The subscription state keyed by provider, so a card can look up its own
/// without the address that authorises the fetch: the projection carries none.

final class SubscriptionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<int, SubscriptionWithProvider>>,
          Map<int, SubscriptionWithProvider>,
          Stream<Map<int, SubscriptionWithProvider>>
        >
    with
        $FutureModifier<Map<int, SubscriptionWithProvider>>,
        $StreamProvider<Map<int, SubscriptionWithProvider>> {
  /// The subscription state keyed by provider, so a card can look up its own
  /// without the address that authorises the fetch: the projection carries none.
  SubscriptionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionsHash();

  @$internal
  @override
  $StreamProviderElement<Map<int, SubscriptionWithProvider>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<int, SubscriptionWithProvider>> create(Ref ref) {
    return subscriptions(ref);
  }
}

String _$subscriptionsHash() => r'150656e80718f06766fa150af0ddef0a988c97e2';

@ProviderFor(preferences)
final preferencesProvider = PreferencesProvider._();

final class PreferencesProvider
    extends
        $FunctionalProvider<
          AsyncValue<AppPreferences>,
          AppPreferences,
          Stream<AppPreferences>
        >
    with $FutureModifier<AppPreferences>, $StreamProvider<AppPreferences> {
  PreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preferencesHash();

  @$internal
  @override
  $StreamProviderElement<AppPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<AppPreferences> create(Ref ref) {
    return preferences(ref);
  }
}

String _$preferencesHash() => r'd0daf510fdd441378f88b3cc208d97b6bd47936c';

/// The HWID for a screen that shows it before anything has been fetched: it
/// makes the number when [AppPreferences.hwid] is still null, and
/// [preferencesProvider] tells it from then on.

@ProviderFor(firstHwid)
final firstHwidProvider = FirstHwidProvider._();

/// The HWID for a screen that shows it before anything has been fetched: it
/// makes the number when [AppPreferences.hwid] is still null, and
/// [preferencesProvider] tells it from then on.

final class FirstHwidProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// The HWID for a screen that shows it before anything has been fetched: it
  /// makes the number when [AppPreferences.hwid] is still null, and
  /// [preferencesProvider] tells it from then on.
  FirstHwidProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firstHwidProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firstHwidHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return firstHwid(ref);
  }
}

String _$firstHwidHash() => r'fe66936950fdb5fd7a33bd69d9c437f0f039b82c';

/// Null while the preferences load, so a gate waits for the answer rather than
/// reading it as a first run.

@ProviderFor(firstRunDone)
final firstRunDoneProvider = FirstRunDoneProvider._();

/// Null while the preferences load, so a gate waits for the answer rather than
/// reading it as a first run.

final class FirstRunDoneProvider
    extends $FunctionalProvider<bool?, bool?, bool?>
    with $Provider<bool?> {
  /// Null while the preferences load, so a gate waits for the answer rather than
  /// reading it as a first run.
  FirstRunDoneProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firstRunDoneProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firstRunDoneHash();

  @$internal
  @override
  $ProviderElement<bool?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool? create(Ref ref) {
    return firstRunDone(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool?>(value),
    );
  }
}

String _$firstRunDoneHash() => r'ba8d86a62a47f713a35a1e599db23a03a724dd70';

@ProviderFor(favouritesFolded)
final favouritesFoldedProvider = FavouritesFoldedProvider._();

final class FavouritesFoldedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  FavouritesFoldedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favouritesFoldedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favouritesFoldedHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return favouritesFolded(ref);
  }
}

String _$favouritesFoldedHash() => r'9b21f8cee306848a089a6d08e57efaf3e34f3783';

@ProviderFor(tableColumnWidths)
final tableColumnWidthsProvider = TableColumnWidthsFamily._();

final class TableColumnWidthsProvider
    extends
        $FunctionalProvider<
          AsyncValue<TableColumnWidths>,
          TableColumnWidths,
          Stream<TableColumnWidths>
        >
    with
        $FutureModifier<TableColumnWidths>,
        $StreamProvider<TableColumnWidths> {
  TableColumnWidthsProvider._({
    required TableColumnWidthsFamily super.from,
    required StoredTable super.argument,
  }) : super(
         retry: null,
         name: r'tableColumnWidthsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tableColumnWidthsHash();

  @override
  String toString() {
    return r'tableColumnWidthsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<TableColumnWidths> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<TableColumnWidths> create(Ref ref) {
    final argument = this.argument as StoredTable;
    return tableColumnWidths(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TableColumnWidthsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tableColumnWidthsHash() => r'a5dff55d0d168367766b275f7a572538530c7242';

final class TableColumnWidthsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<TableColumnWidths>, StoredTable> {
  TableColumnWidthsFamily._()
    : super(
        retry: null,
        name: r'tableColumnWidthsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  TableColumnWidthsProvider call(StoredTable table) =>
      TableColumnWidthsProvider._(argument: table, from: this);

  @override
  String toString() => r'tableColumnWidthsProvider';
}

@ProviderFor(availableEngines)
final availableEnginesProvider = AvailableEnginesProvider._();

final class AvailableEnginesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<VpnEngine>>,
          Set<VpnEngine>,
          FutureOr<Set<VpnEngine>>
        >
    with $FutureModifier<Set<VpnEngine>>, $FutureProvider<Set<VpnEngine>> {
  AvailableEnginesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'availableEnginesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$availableEnginesHash();

  @$internal
  @override
  $FutureProviderElement<Set<VpnEngine>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<VpnEngine>> create(Ref ref) {
    return availableEngines(ref);
  }
}

String _$availableEnginesHash() => r'ff3c7f6eb5f4ffa5c2909525b0e08be5809d2e2f';

@ProviderFor(_globalTlsFingerprint)
final _globalTlsFingerprintProvider = _GlobalTlsFingerprintProvider._();

final class _GlobalTlsFingerprintProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  _GlobalTlsFingerprintProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_globalTlsFingerprintProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_globalTlsFingerprintHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return _globalTlsFingerprint(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$_globalTlsFingerprintHash() =>
    r'4c7c5a57251b110d7cc6f514a9938e6728a4208e';

/// The links and fingerprints [linkVerdicts] asks the core about.

@ProviderFor(storedLinkChecks)
final storedLinkChecksProvider = StoredLinkChecksProvider._();

/// The links and fingerprints [linkVerdicts] asks the core about.

final class StoredLinkChecksProvider
    extends
        $FunctionalProvider<
          AsyncValue<LinkCheckBatches?>,
          LinkCheckBatches?,
          FutureOr<LinkCheckBatches?>
        >
    with
        $FutureModifier<LinkCheckBatches?>,
        $FutureProvider<LinkCheckBatches?> {
  /// The links and fingerprints [linkVerdicts] asks the core about.
  StoredLinkChecksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storedLinkChecksProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storedLinkChecksHash();

  @$internal
  @override
  $FutureProviderElement<LinkCheckBatches?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LinkCheckBatches?> create(Ref ref) {
    return storedLinkChecks(ref);
  }
}

String _$storedLinkChecksHash() => r'4972beb02708b8fa0f1b8332d5fc40099d3ea516';

/// The core's per-engine verdicts for every stored server under the
/// fingerprints in use, cached in memory by `(link, fingerprint)`.

@ProviderFor(linkVerdicts)
final linkVerdictsProvider = LinkVerdictsProvider._();

/// The core's per-engine verdicts for every stored server under the
/// fingerprints in use, cached in memory by `(link, fingerprint)`.

final class LinkVerdictsProvider
    extends
        $FunctionalProvider<
          AsyncValue<LinkVerdicts>,
          LinkVerdicts,
          FutureOr<LinkVerdicts>
        >
    with $FutureModifier<LinkVerdicts>, $FutureProvider<LinkVerdicts> {
  /// The core's per-engine verdicts for every stored server under the
  /// fingerprints in use, cached in memory by `(link, fingerprint)`.
  LinkVerdictsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'linkVerdictsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$linkVerdictsHash();

  @$internal
  @override
  $FutureProviderElement<LinkVerdicts> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LinkVerdicts> create(Ref ref) {
    return linkVerdicts(ref);
  }
}

String _$linkVerdictsHash() => r'7c30f42b79b6d462a44de2992f4ba41096d0c26c';

@ProviderFor(themeVariant)
final themeVariantProvider = ThemeVariantProvider._();

final class ThemeVariantProvider
    extends $FunctionalProvider<ThemeVariant, ThemeVariant, ThemeVariant>
    with $Provider<ThemeVariant> {
  ThemeVariantProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeVariantProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeVariantHash();

  @$internal
  @override
  $ProviderElement<ThemeVariant> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeVariant create(Ref ref) {
    return themeVariant(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeVariant value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeVariant>(value),
    );
  }
}

String _$themeVariantHash() => r'4de8ebc03165761303c8965a478d444b25389b0c';

@ProviderFor(interfaceScale)
final interfaceScaleProvider = InterfaceScaleProvider._();

final class InterfaceScaleProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  InterfaceScaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'interfaceScaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$interfaceScaleHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return interfaceScale(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$interfaceScaleHash() => r'7f7254deef1b52f5822ee0f214d4f4edb259aa22';

@ProviderFor(hotspotRepository)
final hotspotRepositoryProvider = HotspotRepositoryProvider._();

final class HotspotRepositoryProvider
    extends
        $FunctionalProvider<
          HotspotRepository,
          HotspotRepository,
          HotspotRepository
        >
    with $Provider<HotspotRepository> {
  HotspotRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hotspotRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hotspotRepositoryHash();

  @$internal
  @override
  $ProviderElement<HotspotRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HotspotRepository create(Ref ref) {
    return hotspotRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HotspotRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HotspotRepository>(value),
    );
  }
}

String _$hotspotRepositoryHash() => r'643953231d703e55cbc53f160f09a7e562034605';

@ProviderFor(hotspotSettings)
final hotspotSettingsProvider = HotspotSettingsProvider._();

final class HotspotSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<HotspotSettings>,
          HotspotSettings,
          Stream<HotspotSettings>
        >
    with $FutureModifier<HotspotSettings>, $StreamProvider<HotspotSettings> {
  HotspotSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hotspotSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hotspotSettingsHash();

  @$internal
  @override
  $StreamProviderElement<HotspotSettings> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<HotspotSettings> create(Ref ref) {
    return hotspotSettings(ref);
  }
}

String _$hotspotSettingsHash() => r'6d85db0973a7484154f8d5315f5267e6a17971e2';

/// Windows only: elsewhere the service answers nothing and `reportedHotspotProvider`
/// stays idle, and the screens draw no hotspot.

@ProviderFor(hotspotService)
final hotspotServiceProvider = HotspotServiceProvider._();

/// Windows only: elsewhere the service answers nothing and `reportedHotspotProvider`
/// stays idle, and the screens draw no hotspot.

final class HotspotServiceProvider
    extends $FunctionalProvider<HotspotService, HotspotService, HotspotService>
    with $Provider<HotspotService> {
  /// Windows only: elsewhere the service answers nothing and `reportedHotspotProvider`
  /// stays idle, and the screens draw no hotspot.
  HotspotServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hotspotServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hotspotServiceHash();

  @$internal
  @override
  $ProviderElement<HotspotService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HotspotService create(Ref ref) {
    return hotspotService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HotspotService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HotspotService>(value),
    );
  }
}

String _$hotspotServiceHash() => r'841fd51082d06a5b0eb88104aa813d2464d6269a';

/// The hotspot's state, devices and capability as one value, held as state
/// rather than relayed (see `docs/map/data.md`, *A live stream is held as
/// state*).

@ProviderFor(ReportedHotspot)
final reportedHotspotProvider = ReportedHotspotProvider._();

/// The hotspot's state, devices and capability as one value, held as state
/// rather than relayed (see `docs/map/data.md`, *A live stream is held as
/// state*).
final class ReportedHotspotProvider
    extends $NotifierProvider<ReportedHotspot, HotspotSnapshot> {
  /// The hotspot's state, devices and capability as one value, held as state
  /// rather than relayed (see `docs/map/data.md`, *A live stream is held as
  /// state*).
  ReportedHotspotProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportedHotspotProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportedHotspotHash();

  @$internal
  @override
  ReportedHotspot create() => ReportedHotspot();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HotspotSnapshot value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HotspotSnapshot>(value),
    );
  }
}

String _$reportedHotspotHash() => r'e2596c8c9e099af059a0ee1ad4a619decea784d8';

/// The hotspot's state, devices and capability as one value, held as state
/// rather than relayed (see `docs/map/data.md`, *A live stream is held as
/// state*).

abstract class _$ReportedHotspot extends $Notifier<HotspotSnapshot> {
  HotspotSnapshot build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HotspotSnapshot, HotspotSnapshot>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HotspotSnapshot, HotspotSnapshot>,
              HotspotSnapshot,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
