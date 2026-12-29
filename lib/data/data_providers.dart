// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io' show Platform;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show kDebugMode, visibleForTesting;
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect, ProviderSubscription;
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/result.dart';
import '../core/theme/theme_variant.dart';
import '../core/time/clock.dart';
import 'app_folders.dart';
import 'db/app_database.dart';
import 'geo/built_in_geo_renewal.dart';
import 'geo/geo_blob_store.dart';
import 'geo/geo_fetcher.dart';
import 'geo/geo_file_owner.dart';
import 'geo/geo_file_waits.dart';
import 'geo/geo_group_fetcher.dart';
import 'geo/geo_pipeline.dart';
import 'geo/geo_transport.dart';
import 'live_session.dart';
import 'net/background_download_gate.dart';
import 'net/device_network.dart';
import 'net/download_routes.dart';
import 'net/refresh_scheduler.dart';
import 'net/retry_holds.dart';
import 'net/server_relay_routes.dart';
import 'net/subscription_client.dart';
import 'net/subscription_refresher.dart';
import 'net/update_routes.dart';
import 'notices/notice_push_texts.dart';
import 'notices/platform_notice_pusher.dart';
import 'repositories/automatic_start_repository.dart';
import 'repositories/active_connection.dart';
import 'repositories/carried_servers.dart';
import 'repositories/config_repository.dart';
import 'repositories/server_group.dart';
import 'repositories/server_selection.dart';
import 'repositories/geo_repository.dart';
import 'repositories/rule_repository.dart';
import 'repositories/hotspot_repository.dart';
import 'repositories/notice_pusher.dart';
import 'repositories/notice_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/stored_configs.dart';
import 'repositories/table_column_widths.dart';
import 'repositories/subscription_repository.dart';
import 'repositories/update_route_resetter.dart';
import 'vpn/engine_support.dart';
import 'vpn/hotspot_service.dart';
import 'vpn/installed_apps_source.dart';
import 'vpn/link_verdicts.dart';
import 'vpn/routing_plan.dart';
import 'vpn/running_processes.dart';
import 'vpn/system_consents.dart';
import 'vpn/system_kill_switch.dart';
import 'vpn/system_proxy.dart';
import 'vpn/vpn_service.dart';
import 'vpn/windows_kill_switch.dart';
import 'vpn/windows_service_presence.dart';

part 'data_providers.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase(
    openEncryptedDatabase(folders: ref.watch(appFoldersProvider)),
  );
  // Closing a database whose open failed replays the open error, and a retry
  // disposes exactly that database.
  ref.onDispose(() => database.close().catchError((_) {}));
  return database;
}

@Riverpod(keepAlive: true)
VpnService vpnService(Ref ref) {
  final service = VpnService(
    installedAppsSource: ref.watch(installedAppsSourceProvider),
    useWindowsService: ref.watch(portableDataDirectoryProvider) == null,
    installedServicePresence:
        _coreRunsInInstalledService(ref)
            ? ref.watch(windowsServicePresenceProvider)
            : null,
    systemProxy: ref.watch(systemProxyProvider),
  );
  ref.onDispose(service.dispose);
  return service;
}

/// Windows' proxy setting; null on a system whose setting the app leaves alone.
@Riverpod(keepAlive: true)
SystemProxy? systemProxy(Ref ref) =>
    Platform.isWindows ? PlatformSystemProxy() : null;

/// A debug build runs the core in its own process, and a portable copy has no
/// service of its own, so only an installed release copy on Windows does.
bool _coreRunsInInstalledService(Ref ref) =>
    Platform.isWindows &&
    !kDebugMode &&
    ref.watch(portableDataDirectoryProvider) == null;

/// Tells [VpnService] every stored server, the proxy modes' login and
/// password, and the hosts its subscriptions are fetched from, so what a refusal
/// or a shared record hides does not depend on a connect having run in this
/// process. A provider of its own and not part of [vpnService]: the
/// repositories read the service, and the service cannot read them back.
@Riverpod(keepAlive: true)
void vpnStoredRecords(Ref ref) {
  final service = ref.watch(vpnServiceProvider);
  final sources = ref.watch(
    configGroupsProvider.select(
      (groups) => groups.value == null ? null : _StoredNames(groups.value!),
    ),
  );
  final hosts = ref.watch(
    _subscriptionHostsProvider.select(
      (hosts) => hosts.value ?? (hosts.hasError ? const <String>{} : null),
    ),
  );
  final proxy = ref.watch(
    preferencesProvider.select(
      (preferences) => (
        known: preferences.hasValue || preferences.hasError,
        credentials: preferences.value?.proxy.credentials,
      ),
    ),
  );
  if (sources == null || hosts == null || !proxy.known) {
    service.waitForStoredRecords();
    return;
  }
  service.rememberProxyCredentials(proxy.credentials);
  service.rememberStored(providers: sources.groups, subscriptionHosts: hosts);
}

@riverpod
Stream<Set<String>> _subscriptionHosts(Ref ref) =>
    ref.watch(subscriptionRepositoryProvider).watchHosts();

typedef _StoredName = ({String host, String name, String rawLink});

final class _StoredNames {
  _StoredNames(this.groups)
    : names = [
        for (final group in groups)
          for (final server in group.servers)
            (host: server.host, name: server.name, rawLink: server.rawLink),
      ];

  final List<ProviderWithServers> groups;
  final List<_StoredName> names;

  @override
  bool operator ==(Object other) =>
      other is _StoredNames &&
      const ListEquality<_StoredName>().equals(names, other.names);

  @override
  int get hashCode => names.length;
}

@Riverpod(keepAlive: true)
InstalledAppsSource installedAppsSource(Ref ref) => InstalledAppsSource();

@Riverpod(keepAlive: true)
RunningProcessesSource runningProcessesSource(Ref ref) =>
    defaultRunningProcesses();

/// Starts listening for server reports before the core can replay a session.
/// Callers watch the result so a native library that cannot load is reported
/// as a permanent failure.
@Riverpod(keepAlive: true)
Future<Result<void, ConnectFailure>> vpnInitialization(Ref ref) {
  ref.read(reportedSelectionControllerProvider);
  return ref.watch(vpnServiceProvider).initialize();
}

/// Every start the core refused after the connect returned Ok, and every
/// session it ended by an error of its own.
@Riverpod(keepAlive: true)
Stream<ReportedConnectFailure> engineRefusals(Ref ref) =>
    ref.watch(vpnServiceProvider).onEngineRefused;

/// Read only once the library has loaded, and never an error: the service
/// answers no versions for a core that did not start, so the page draws dashes.
@Riverpod(keepAlive: true)
Future<CoreVersions> coreVersions(Ref ref) async {
  await ref.watch(vpnInitializationProvider.future);
  return ref.watch(vpnServiceProvider).coreVersions();
}

@Riverpod(keepAlive: true)
ActiveConnection activeConnection(Ref ref) => ActiveConnection(
  ref.watch(vpnServiceProvider),
  ref.watch(settingsRepositoryProvider),
  replayed: ref
      .watch(vpnInitializationProvider.future)
      .then((_) {}, onError: (Object _) {}),
);

/// What the repositories and a refresh ask about the running tunnel. The
/// background run replaces it with the stored record, so it never reaches the
/// core.
@Riverpod(keepAlive: true)
CarriedServers carriedServers(Ref ref) => ref.watch(activeConnectionProvider);

@Riverpod(keepAlive: true)
ConfigRepository configRepository(Ref ref) => ConfigRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(carriedServersProvider),
  clock: ref.watch(clockProvider),
);

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SettingsRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
AutomaticStartRepository automaticStartRepository(Ref ref) =>
    AutomaticStartRepository(
      ref.watch(appDatabaseProvider),
      clock: ref.watch(clockProvider),
    );

@Riverpod(keepAlive: true)
SubscriptionRepository subscriptionRepository(Ref ref) =>
    SubscriptionRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) => NoticeRepository(
  ref.watch(appDatabaseProvider),
  clock: ref.watch(clockProvider),
);

/// The words of a push. Overridden at the composition root, where the
/// translations are read.
@Riverpod(keepAlive: true)
NoticePushTexts noticePushTexts(Ref ref) =>
    throw UnimplementedError(
      'noticePushTexts is overridden at the composition root',
    );

/// Whether the interface is showing, which is while its lifecycle says
/// resumed: a notice is then shown by the interface itself, not posted. The
/// background run has no interface.
@Riverpod(keepAlive: true)
bool Function() appOnScreen(Ref ref) =>
    () => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

/// The notices a sweep recorded as pushed without a post because the app is on
/// screen, which the interface raises its own toast for.
@Riverpod(keepAlive: true)
StreamController<List<NoticeItem>> noticeArrivals(Ref ref) {
  final controller = StreamController<List<NoticeItem>>.broadcast();
  ref.onDispose(controller.close);
  return controller;
}

/// Whether the platform has a system shade to post notices to, which is
/// Android's. Elsewhere the pusher only hands the interface what arrives.
@Riverpod(keepAlive: true)
bool postsNoticesToSystem(Ref ref) => Platform.isAndroid;

/// Pushes what the sweeps record: to the system's shade where there is one,
/// and to the interface's toast while the app is on screen.
@Riverpod(keepAlive: true)
NoticePusher noticePusher(Ref ref) {
  final arrivals = ref.watch(noticeArrivalsProvider);
  return PlatformNoticePusher(
    notices: ref.watch(noticeRepositoryProvider),
    texts: ref.watch(noticePushTextsProvider),
    appOnScreen: ref.watch(appOnScreenProvider),
    postsToSystem: ref.watch(postsNoticesToSystemProvider),
    onArrivedOnScreen: (arrived) {
      if (!arrivals.isClosed) arrivals.add(arrived);
    },
  );
}

@Riverpod(keepAlive: true)
String appVersion(Ref ref) =>
    throw UnimplementedError(
      'appVersion is overridden at the composition root',
    );

/// Delivers the moves of the stored «Through a server» choice, and settles at
/// launch one an earlier run left naming a server that is gone.
@Riverpod(keepAlive: true)
UpdateRouteResetter updateRouteResetter(Ref ref) {
  final resetter = UpdateRouteResetter(
    ref.watch(appDatabaseProvider),
    announced: ref.watch(configRepositoryProvider).updateRouteResets,
  )..start();
  ref.onDispose(resetter.close);
  return resetter;
}

/// One event for each time «Through a server» went back to another choice
/// because its server is gone. Listen from the root, so the first one arrives
/// whichever screen is open.
@Riverpod(keepAlive: true)
Stream<UpdateRouteReset> updateRouteResets(Ref ref) =>
    ref.watch(updateRouteResetterProvider).events;

@Riverpod(keepAlive: true)
ServerRelayRoutes serverRelayRoutes(Ref ref) {
  final vpn = ref.watch(vpnServiceProvider);
  final relays = ServerRelayRoutes(vpn: vpn);
  // The service ends its relays with every change of the kill switch and at a
  // start, and one the app opened stops working as the switch goes on. Over a
  // tunnel the app's own carry on.
  final reports = vpn.onTrafficBlockChanged.listen(
    (_) => relays.dropAll(
      butInUse: ref.read(windowsDownloadsOutProvider) == DownloadsOut.freely,
    ),
  );
  ref.onDispose(reports.cancel);
  whenDownloadsChangeWay(ref, relays.dropAll);
  ref.onDispose(relays.close);
  return relays;
}

/// The routes a download tries, read at each download so a change in the
/// settings reaches the next one.
@Riverpod(keepAlive: true)
UpdateRoutes updateRoutes(Ref ref) {
  final routes = DownloadRoutes(
    settings: ref.watch(settingsRepositoryProvider),
    configs: ref.watch(configRepositoryProvider),
    resetter: ref.watch(updateRouteResetterProvider),
    relays: ref.watch(serverRelayRoutesProvider),
    vpn: ref.watch(vpnServiceProvider),
    downloadsOut:
        () =>
            ref.mounted
                ? ref.read(windowsDownloadsOutProvider)
                : DownloadsOut.none,
    newStopwatch: ref.watch(newStopwatchProvider),
  );
  whenDownloadsChangeWay(ref, routes.stopPinging);
  return routes;
}

@Riverpod(keepAlive: true)
NetworkMeter networkMeter(Ref ref) => PlatformNetworkMeter();

@Riverpod(keepAlive: true)
DeviceNetwork deviceNetwork(Ref ref) => platformDeviceNetwork();

@Riverpod(keepAlive: true)
SystemConsents systemConsents(Ref ref) => PlatformSystemConsents();

@Riverpod(keepAlive: true)
SystemKillSwitch systemKillSwitch(Ref ref) => PlatformSystemKillSwitch(
  onTunnelChanged: ref.watch(vpnServiceProvider).onStatusChanged,
);

@Riverpod(keepAlive: true)
BackgroundDownloadGate backgroundGate(Ref ref) {
  final settings = ref.watch(settingsRepositoryProvider);
  return backgroundDownloadGate(
    wifiOnly: () async => (await settings.read()).backgroundWifiOnly,
    meter: ref.watch(networkMeterProvider),
  );
}

@Riverpod(keepAlive: true)
SubscriptionTransport subscriptionTransport(Ref ref) {
  final transport = HttpSubscriptionTransport(
    version: ref.watch(appVersionProvider),
    routes: ref.watch(updateRoutesProvider),
    openFetchPass: (address, owner) async {
      final preferences = await ref.read(settingsRepositoryProvider).read();
      // What a session on the owner's servers would take, in whatever form: the
      // core asks nobody in place of a chosen server it cannot ask.
      final dns = planDns(
        groups: await ref.read(ruleRepositoryProvider).loadGroups(),
        scope: switch (owner) {
          ProviderOwner(:final providerId) => ProviderServers(providerId),
          UserOwner() => const UnknownServers(),
        },
        depth: routingDepthOf(preferences),
        preferences: preferences,
        engine: null,
      );
      return ref
          .read(vpnServiceProvider)
          .openFetchPass(
            address.host,
            address.port,
            servers: dns.servers.isEmpty ? dns.directServers : dns.servers,
          );
    },
  );
  ref.onDispose(transport.close);
  return transport;
}

@Riverpod(keepAlive: true)
SubscriptionRefresher subscriptionRefresher(Ref ref) {
  final clock = ref.watch(clockProvider);
  var spell = 0;
  whenDownloadsChangeWay(ref, () => spell++);
  return SubscriptionRefresher(
    transport: ref.watch(subscriptionTransportProvider),
    subscriptions: ref.watch(subscriptionRepositoryProvider),
    configs: ref.watch(configRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    active: ref.watch(carriedServersProvider),
    rules: ref.watch(ruleRepositoryProvider),
    nowUtc: () => clock().toUtc(),
    geoFetcher: ref.watch(geoGroupFetcherProvider),
    isOffline: ref.watch(deviceNetworkProvider).isOffline,
    trafficSpell:
        () =>
            ref.mounted &&
                    (ref.read(windowsTrafficPastTunnelAllowedProvider) ||
                        ref.read(windowsChosenServerCarriesProvider))
                ? spell
                : null,
    isKnownToPass:
        () =>
            ref.mounted &&
            (ref.read(windowsDownloadsKnownToPassProvider) ||
                ref.read(windowsChosenServerCarriesProvider)),
  );
}

/// What each provider's `Retry-After` still holds back, across restarts.
@Riverpod(keepAlive: true)
RetryHolds retryHolds(Ref ref) =>
    RetryHolds(directory: ref.watch(appFoldersProvider).supportDirectory);

/// Provided but not started here: `refreshLifecycle` drives
/// [RefreshScheduler.start] and [RefreshScheduler.stop] off the foreground
/// lifecycle.
@Riverpod(keepAlive: true)
RefreshScheduler refreshScheduler(Ref ref) {
  final clock = ref.watch(clockProvider);
  final scheduler = RefreshScheduler(
    subscriptions: ref.watch(subscriptionRepositoryProvider),
    refresher: ref.watch(subscriptionRefresherProvider),
    nowUtc: () => clock().toUtc(),
    geoFetcher: ref.watch(geoGroupFetcherProvider),
    network: ref.watch(deviceNetworkProvider),
    holds: ref.watch(retryHoldsProvider),
    windowsAutomaticTrafficAllowed:
        () => ref.mounted && ref.read(windowsDownloadsAllowedProvider),
  );
  ref.onDispose(scheduler.stop);
  return scheduler;
}

/// The subscriptions being fetched now, whoever asked: the person, the
/// schedule, the network that came back. The app's own try of a subscription
/// with no servers looks the same as a press on Update.
@Riverpod(keepAlive: true)
class FetchingSubscriptions extends _$FetchingSubscriptions {
  @override
  Set<int> build() {
    final trying = ref.watch(refreshSchedulerProvider).trying;
    void adopt() => state = trying.value;
    trying.addListener(adopt);
    ref.onDispose(() => trying.removeListener(adopt));
    return trying.value;
  }
}

@Riverpod(keepAlive: true)
RuleRepository ruleRepository(Ref ref) =>
    RuleRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
GeoRepository geoRepository(Ref ref) =>
    GeoRepository(ref.watch(appDatabaseProvider));

/// Which engine of the app this container belongs to.
@Riverpod(keepAlive: true)
GeoFileOwner geoFileOwner(Ref ref) => GeoFileOwner.interface;

@Riverpod(keepAlive: true)
GeoBlobStore geoBlobStore(Ref ref) =>
    GeoBlobStore(ref.watch(appFoldersProvider).cacheDirectory);

@Riverpod(keepAlive: true)
GeoTransport geoTransport(Ref ref) {
  final transport = GeoTransport(
    version: ref.watch(appVersionProvider),
    routes: ref.watch(updateRoutesProvider),
  );
  ref.onDispose(transport.close);
  return transport;
}

@Riverpod(keepAlive: true)
GeoFetcher geoFetcher(Ref ref) => GeoFetcher(
  transport: ref.watch(geoTransportProvider),
  blobStore: ref.watch(geoBlobStoreProvider),
  repository: ref.watch(geoRepositoryProvider),
  now: () => DateTime.now().toUtc(),
);

@Riverpod(keepAlive: true)
GeoPipeline geoPipeline(Ref ref) => GeoPipeline(
  fetcher: ref.watch(geoFetcherProvider),
  blobStore: ref.watch(geoBlobStoreProvider),
  repository: ref.watch(geoRepositoryProvider),
  rules: ref.watch(ruleRepositoryProvider),
  cacheDirectory: ref.watch(appFoldersProvider).cacheDirectory,
  supportDirectory: ref.watch(appFoldersProvider).supportDirectory,
  owner: ref.watch(geoFileOwnerProvider),
);

@Riverpod(keepAlive: true)
BuiltInGeoRenewal builtInGeoRenewal(Ref ref) => BuiltInGeoRenewal(
  transport: ref.watch(geoTransportProvider),
  repository: ref.watch(geoRepositoryProvider),
  rules: ref.watch(ruleRepositoryProvider),
  downloads: ref.watch(geoPipelineProvider).downloads,
  supportDirectory: ref.watch(appFoldersProvider).supportDirectory,
  nowUtc: () => DateTime.now().toUtc(),
  backgroundAllowed: ref.watch(backgroundGateProvider),
  windowsAutomaticTrafficAllowed:
      () => ref.mounted && ref.read(windowsDownloadsAllowedProvider),
);

@Riverpod(keepAlive: true)
GeoGroupFetcher geoGroupFetcher(Ref ref) => GeoGroupFetcher(
  pipeline: ref.watch(geoPipelineProvider),
  rules: ref.watch(ruleRepositoryProvider),
  geo: ref.watch(geoRepositoryProvider),
  renewal: ref.watch(builtInGeoRenewalProvider),
  nowUtc: () => DateTime.now().toUtc(),
  backgroundAllowed: ref.watch(backgroundGateProvider),
  windowsAutomaticTrafficAllowed:
      () => ref.mounted && ref.read(windowsDownloadsAllowedProvider),
);

/// The rules that wait for a geo file and where each file stands, for every
/// screen that says so.
@Riverpod(keepAlive: true)
Stream<GeoFileWaits> geoFileWaits(Ref ref) => watchGeoFileWaits(
  ref.watch(ruleRepositoryProvider),
  ref.watch(geoPipelineProvider).downloads,
);

@riverpod
Stream<List<ProviderWithServers>> configGroups(Ref ref) =>
    ref.watch(configRepositoryProvider).watchProviders();

@riverpod
StoredLinks? storedLinks(Ref ref) => ref.watch(
  configGroupsProvider.select(
    (groups) => groups.value == null ? null : StoredLinks(groups.value!),
  ),
);

@Riverpod(keepAlive: true)
StoredLinkCache storedLinkCache(Ref ref) {
  final cache = StoredLinkCache();
  ref.listen(
    storedLinksProvider,
    (_, links) => cache.retain(links),
    fireImmediately: true,
  );
  return cache;
}

@riverpod
StoredPoolSources? storedPoolSources(
  Ref ref, {
  required bool favourites,
  bool routeNames = false,
}) => ref.watch(
  configGroupsProvider.select(
    (groups) =>
        groups.value == null
            ? null
            : StoredPoolSources(
              groups.value!,
              favourites: favourites,
              routeNames: routeNames,
              poolCap: autoPoolSize,
            ),
  ),
);

/// The servers a connect on [selection] would hand over. Null with nothing
/// chosen, and for a pool that is not known yet or that no engine carries.
@riverpod
ConnectPool? choicePool(Ref ref, ServerSelection? selection) {
  if (selection == null) return null;
  final providers =
      ref
          .watch(
            storedPoolSourcesProvider(
              favourites:
                  selection == const SelectedBalancer(GroupKey.favourites),
            ),
          )
          ?.groups;
  final preferences = ref.watch(preferencesProvider).value;
  if (providers == null || preferences == null) return null;
  return sessionPoolFor(
    selection,
    providers,
    available: ref.watch(availableEnginesProvider).value ?? const {},
    mode: preferences.engineMode,
    verdicts: ref.watch(linkVerdictsProvider).value ?? LinkVerdicts.empty,
    globalFingerprint: preferences.tlsFingerprint,
    parse: ref.watch(storedLinkCacheProvider).parse,
  );
}

/// The servers of [choicePool] as the rule groups are read against them.
@riverpod
ServerScope? choiceScope(Ref ref, ServerSelection? selection) {
  final pool = ref.watch(choicePoolProvider(selection));
  return pool == null ? null : serverScopeOf(selection!, pool);
}

@riverpod
FutureOr<ConnectPool?> autoChoicePool(Ref ref, GroupKey? group) {
  final sources = ref.watch(
    configGroupsProvider.select((snapshot) {
      final groups = snapshot.value;
      if (groups == null) return null;
      return StoredPoolSources(
        switch (group) {
          ProviderGroupKey(:final providerId) => [
            for (final source in groups)
              if (source.provider.id == providerId) source,
          ],
          _ => groups,
        },
        favourites: group == GroupKey.favourites,
        routeNames: false,
        // The Auto rows show these pings, so every one of them counts.
        poolCap: 0,
      );
    }),
  );
  if (sources == null) return null;
  final selection =
      group == null ? const SelectedAllProviders() : SelectedBalancer(group);
  final preferences = ref.watch(preferencesProvider).value;
  final available = ref.watch(availableEnginesProvider).value ?? const {};
  final verdicts = ref.watch(linkVerdictsProvider).value ?? LinkVerdicts.empty;
  final cache = ref.watch(storedLinkCacheProvider);

  ConnectPool? pool() => sessionPoolFor(
    selection,
    sources.groups,
    available: available,
    mode: preferences?.engineMode ?? EngineMode.auto,
    verdicts: verdicts,
    globalFingerprint: preferences?.tlsFingerprint,
    parse: cache.parse,
  );

  final count = sources.groups.fold<int>(
    0,
    (count, source) => count + source.servers.length,
  );
  return count > storedConfigPortion ? cache.ready.then((_) => pool()) : pool();
}

/// Provider rows offered outside Home, where there is no open list or Undo.
@riverpod
List<ProviderWithServers>? listedProviders(Ref ref) =>
    ref.watch(configGroupsProvider).value?.where(hasProviderGroup).toList();

/// A toast can outlive the row that asked for it. Several deletions can each
/// have a live Undo action.
@Riverpod(keepAlive: true)
class ServerUndo extends _$ServerUndo {
  @override
  int build() => 0;

  void Function() hold() {
    state++;
    return () {
      if (ref.mounted) state--;
    };
  }

  /// The groups hear of a restored row a moment after its write has ended.
  Future<void> untilListed(SavedServer server) {
    final listed = Completer<void>();
    final subscription = ref.listen(configGroupsProvider, (_, groups) {
      final servers = groups.value?.expand((group) => group.servers) ?? [];
      if (!listed.isCompleted && servers.any((row) => row.id == server.id)) {
        listed.complete();
      }
    }, fireImmediately: true);
    return listed.future.whenComplete(subscription.close);
  }
}

bool _fromFavourites(ServerSelection? selection) => switch (selection) {
  SelectedBalancer(group: FavouritesGroupKey()) ||
  SelectedServer(pickedFrom: FavouritesGroupKey()) => true,
  _ => false,
};

@riverpod
bool favouritesInUse(Ref ref) {
  final chosen = ref.watch(
    preferencesProvider.select(
      (value) => _fromFavourites(value.value?.selection),
    ),
  );
  ref.watch(handedOverServersProvider);
  return chosen ||
      _fromFavourites(ref.watch(activeConnectionProvider).selection);
}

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
@riverpod
AsyncValue<List<ServerGroup>> serverGroups(
  Ref ref, {
  bool byLastUse = false,
  GroupKey? open,
}) {
  return switch (ref.watch(configGroupsProvider)) {
    AsyncValue(:final error?, :final stackTrace) => AsyncError(
      error,
      stackTrace ?? StackTrace.current,
    ),
    AsyncValue(:final value?) => AsyncData(
      listedServerGroups(
        byLastUse ? _byLastUse(value) : value,
        open: open,
        favouritesInUse: ref.watch(favouritesInUseProvider),
        undoOffered: ref.watch(serverUndoProvider.select((count) => count > 0)),
      ),
    ),
    _ => const AsyncLoading(),
  };
}

/// What a ping run has measured that the store has not shown yet, held until
/// it does. A server's ping reads [of] and draws it over the stored number.
final class UnstoredPingsView {
  const UnstoredPingsView._(this._byServer);

  final Map<int, ServerPing> _byServer;

  bool get isEmpty => _byServer.isEmpty;

  /// The delay the run holds for [serverId], or null when it holds none.
  /// [milliseconds] is null when the server did not answer: that is a result,
  /// and the row draws it instead of the stored ping.
  ({int? milliseconds})? of(int serverId) {
    final ping = _byServer[serverId];
    if (ping == null) return null;
    return (milliseconds: ping.alive ? ping.delayMs : null);
  }
}

/// The results of the ping run in progress, then of the write that ends it
/// until the store has shown them. Every change is one new view, which the
/// run makes a few times a second at most, never once per result.
@Riverpod(keepAlive: true)
class UnstoredPings extends _$UnstoredPings {
  final _byServer = <int, ServerPing>{};

  /// The ping write each shown result is waiting on. An entry leaves when the
  /// store has emitted after that write, whatever the row holds then: a later
  /// write may have cleared the ping, and the store's value is the one to draw.
  final _pending = <int, int>{};
  ProviderSubscription<AsyncValue<List<ProviderWithServers>>>? _watching;

  @override
  UnstoredPingsView build() => UnstoredPingsView._(_byServer);

  /// Whether the store is still being watched for a write that has not shown.
  @visibleForTesting
  bool get isWatching => _watching != null;

  void add(Iterable<ServerPing> pings) {
    for (final ping in pings) {
      _byServer[ping.serverId] = ping;
      // A result shown again is not the write already pending for that server.
      _pending.remove(ping.serverId);
    }
    state = UnstoredPingsView._(_byServer);
  }

  /// The store took these results. They stay on show until a stored-server
  /// emission follows the write, including one that already happened.
  void markStored(Iterable<int> serverIds) {
    if (!ref.mounted) return;
    final write = ref.read(configRepositoryProvider).pingWrites;
    for (final id in serverIds) {
      if (_byServer.containsKey(id)) _pending[id] = write;
    }
    if (_pending.isEmpty) {
      _closeWatch();
      return;
    }
    _watching ??= ref.listen(
      configGroupsProvider,
      (_, _) => _dropLanded(),
      fireImmediately: true,
    );
    _dropLanded();
    if (_pending.isEmpty) _closeWatch();
  }

  /// The store refused these results, so nothing is left to show for them.
  void discard(Iterable<int> serverIds) {
    if (!ref.mounted) return;
    final drop = serverIds.toSet();
    _byServer.removeWhere((id, _) => drop.contains(id));
    _pending.removeWhere((id, _) => drop.contains(id));
    if (_pending.isEmpty) _closeWatch();
    state = UnstoredPingsView._(_byServer);
  }

  void _dropLanded() {
    if (!ref.mounted || _pending.isEmpty) return;
    final shown = ref.read(configRepositoryProvider).shownPingWrite;
    final landed = [
      for (final entry in _pending.entries)
        if (shown >= entry.value && entry.value > 0) entry.key,
    ];
    if (landed.isEmpty) return;
    for (final id in landed) {
      _byServer.remove(id);
      _pending.remove(id);
    }
    if (_pending.isEmpty) _closeWatch();
    state = UnstoredPingsView._(_byServer);
  }

  void _closeWatch() {
    _watching?.close();
    _watching = null;
  }
}

List<ProviderWithServers> _byLastUse(List<ProviderWithServers> groups) {
  final ranked =
      groups.indexed.toList()..sort((a, b) {
        final (indexA, groupA) = a;
        final (indexB, groupB) = b;
        final byUse = _lastUsedFirst(
          groupA.provider.lastUsedAt,
          groupB.provider.lastUsedAt,
        );
        return byUse != 0 ? byUse : indexA.compareTo(indexB);
      });
  return [for (final (_, group) in ranked) group];
}

int _lastUsedFirst(DateTime? usedA, DateTime? usedB) => switch ((
  usedA,
  usedB,
)) {
  (null, null) => 0,
  (null, _) => 1,
  (_, null) => -1,
  (final DateTime a?, final DateTime b?) => b.compareTo(a),
};

/// The providers that have a server, which is what a diagnostics run can be
/// pointed at. Null while the stored groups load or when they failed to read.
@riverpod
List<ProviderWithServers>? providersWithServers(Ref ref) =>
    ref
        .watch(configGroupsProvider)
        .value
        ?.where((group) => group.servers.isNotEmpty)
        .toList();

/// The subscription state keyed by provider, so a card can look up its own
/// without the address that authorises the fetch: the projection carries none.
@riverpod
Stream<Map<int, SubscriptionWithProvider>> subscriptions(Ref ref) => ref
    .watch(subscriptionRepositoryProvider)
    .watchAll()
    .map((rows) => {for (final row in rows) row.providerId: row});

@Riverpod(keepAlive: true)
Stream<AppPreferences> preferences(Ref ref) =>
    ref.watch(settingsRepositoryProvider).watch();

/// The HWID for a screen that shows it before anything has been fetched: it
/// makes the number when [AppPreferences.hwid] is still null, and
/// [preferencesProvider] tells it from then on.
@riverpod
Future<String> firstHwid(Ref ref) =>
    ref.watch(settingsRepositoryProvider).hwid();

/// Null while the preferences load, so a gate waits for the answer rather than
/// reading it as a first run.
@Riverpod(keepAlive: true)
bool? firstRunDone(Ref ref) =>
    ref.watch(preferencesProvider).value?.firstRunDone;

@Riverpod(keepAlive: true)
Stream<bool> favouritesFolded(Ref ref) =>
    ref.watch(settingsRepositoryProvider).watchFavouritesFolded();

@Riverpod(keepAlive: true)
Stream<TableColumnWidths> tableColumnWidths(Ref ref, StoredTable table) =>
    ref.watch(settingsRepositoryProvider).watchTableColumnWidths(table);

@Riverpod(keepAlive: true)
Future<Set<VpnEngine>> availableEngines(Ref ref) =>
    ref.watch(vpnServiceProvider).availableEngines();

@Riverpod(keepAlive: true)
String? _globalTlsFingerprint(Ref ref) =>
    ref.watch(preferencesProvider).value?.tlsFingerprint;

/// The links and fingerprints [linkVerdicts] asks the core about.
@Riverpod(keepAlive: true)
Future<LinkCheckBatches?> storedLinkChecks(Ref ref) async {
  final links = ref.watch(storedLinksProvider);
  final globalFingerprint = ref.watch(_globalTlsFingerprintProvider);
  if (links == null) return null;
  final cache = ref.watch(storedLinkCacheProvider)..retain(links);
  await cache.ready;
  if (!ref.mounted) return null;
  return LinkCheckBatches(
    await linkCheckBatchesFor(
      links,
      globalFingerprint: globalFingerprint,
      parse: cache.parse,
    ),
  );
}

/// The core's per-engine verdicts for every stored server under the
/// fingerprints in use, cached in memory by `(link, fingerprint)`.
@Riverpod(keepAlive: true)
Future<LinkVerdicts> linkVerdicts(Ref ref) async {
  final vpn = ref.watch(vpnServiceProvider);
  final checks =
      ref.listen(storedLinkChecksProvider.future, (_, _) {
        // Opening a screen can rebuild the batches during the widget's build.
        scheduleMicrotask(() {
          if (ref.mounted) ref.invalidateSelf(asReload: true);
        });
      }).read();
  // A connect that stores verdicts after this read failed replaces the error.
  var failed = false;
  final laterCheck = vpn.onLinkVerdicts.listen((_) {
    if (failed) ref.invalidateSelf();
  });
  ref.onDispose(laterCheck.cancel);
  var batches = await checks;
  if (!ref.mounted) return vpn.linkVerdicts;
  if (batches == null) {
    final stored = ref.watch(configGroupsProvider);
    // The first batch can finish before the store answers. Wait for the
    // store and its batches so callers keep waiting for those verdicts.
    if (!stored.hasValue && !stored.hasError) {
      await ref.read(configGroupsProvider.future);
      if (!ref.mounted) return vpn.linkVerdicts;
    }
    batches = await ref.read(storedLinkChecksProvider.future);
    if (!ref.mounted) return vpn.linkVerdicts;
  }
  if (batches == null || batches.isEmpty) return vpn.linkVerdicts;

  switch (await vpn.ensureLinkVerdictBatches(batches.byFingerprint)) {
    case Ok(:final value):
      return value;
    case Err(:final failure):
      failed = true;
      throw failure;
  }
}

@Riverpod(keepAlive: true)
ThemeVariant themeVariant(Ref ref) =>
    ref.watch(preferencesProvider).value?.themeVariant ?? ThemeVariant.dark;

@Riverpod(keepAlive: true)
double interfaceScale(Ref ref) =>
    ref.watch(preferencesProvider).value?.interfaceScale ?? 1;

@Riverpod(keepAlive: true)
HotspotRepository hotspotRepository(Ref ref) =>
    HotspotRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
Stream<HotspotSettings> hotspotSettings(Ref ref) =>
    ref.watch(hotspotRepositoryProvider).watch();

/// Windows only: elsewhere the service answers nothing and `reportedHotspotProvider`
/// stays idle, and the screens draw no hotspot.
@Riverpod(keepAlive: true)
HotspotService hotspotService(Ref ref) {
  final service = HotspotService(
    repository: ref.watch(hotspotRepositoryProvider),
    isSupportedPlatform: Platform.isWindows,
  );
  ref.onDispose(service.dispose);
  return service;
}

/// The hotspot's state, devices and capability as one value, held as state
/// rather than relayed (see `docs/map/data.md`, *A live stream is held as
/// state*).
@Riverpod(keepAlive: true)
class ReportedHotspot extends _$ReportedHotspot {
  @override
  HotspotSnapshot build() {
    final listenable = ref.watch(hotspotServiceProvider).snapshot;
    void adopt() => state = listenable.value;
    listenable.addListener(adopt);
    ref.onDispose(() => listenable.removeListener(adopt));
    return listenable.value;
  }
}
