// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/failure_text.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/geo/geo_file_waits.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/dns_editor_text.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/session_geo_lists.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/features/connection_info/application/inspector_recording.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/link_lost.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/glitch_vpn_core_ffi.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import 'awg_forms.dart';
import 'geo_dat_fixtures.dart' show truncatedGeoFile;
import 'home_harness.dart' show inMemoryStore;
import 'no_internet.dart';
import 'provider_container.dart';
import 'results.dart';
import 'scripted_server.dart';
import 'settle_recorded_frame.dart';
import 'until.dart';
import 'xray_server.dart';

void onEachEngine(
  String name,
  Future<void> Function(Glitch glitch) body, {
  List<VpnEngine> engines = VpnEngine.values,
  String server = 'XRAY',
  List<Override> overrides = const [],
  Duration timeout = const Duration(seconds: 30),
}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final engine in engines) {
    test(
      '$name, on ${engine.name}',
      () async => body(await Glitch.start(engine, overrides)),
      timeout: Timeout(timeout),
      skip:
          Platform.environment[server] == null
              ? '$server names no server program'
              : null,
    );
  }
}

/// A WireGuard server answers whoever greeted it last with a pair of keys, so
/// another that greets the server in use takes its answers away for some 15
/// seconds.
void onEachWireGuard(
  String name,
  Future<void> Function(Glitch glitch, String version, String Function(String))
  body, {
  List<Override> overrides = const [],
}) {
  for (final (version, engine, written) in [
    ('3.1', VpnEngine.mihomo, (String conf) => conf),
    ('WireGuard', VpnEngine.mihomo, awgForms['an awg:// link']!),
    ('WireGuard', VpnEngine.xray, xrayWireGuard),
  ]) {
    onEachEngine(
      '$name, through $version',
      (glitch) => body(glitch, version, written),
      engines: [engine],
      server: 'AWG_SERVER',
      overrides: overrides,
    );
  }
}

/// The files of this run. The core keeps the folder it was given first, so the
/// tests of a process share it.
final _files = Directory('build/engines_$pid').absolute;

/// Its own for each process, and below the ports a system hands out by itself.
final _proxyPort = 20000 + pid % 10000;
final _anotherPort = 10000 + pid % 10000;

/// The app without its interface, in proxy mode, with nothing but this machine
/// behind its servers.
class Glitch {
  Glitch._(this._engine, this._container, this._internet);

  static Future<Glitch> start(
    VpnEngine engine,
    List<Override> overrides,
  ) async {
    HttpOverrides.global = NoInternet();
    addTearDown(() => HttpOverrides.global = null);
    await _files.create(recursive: true);
    // Linux has no folder for mihomo's cache in a session with no geo files.
    GlitchVpnCoreFfi.setEnvVar('xray.location.asset', _files.path);
    final folders = AppFolders(
      portableDataDirectory: await _files.createTemp(),
    );
    final container = makeContainer(
      inMemoryStore(),
      overrides: [
        ...overrides,
        appFoldersProvider.overrideWithValue(folders),
        systemProxyProvider.overrideWithValue(null),
      ],
    );
    container.listen(standardRoutingProvider, (_, _) {});
    final glitch = Glitch._(engine, container, await startExit(directPage));
    final Glitch(_rules: rules, _settings: settings, _vpn: vpn) = glitch;
    final group = await rules.defaultGroupId();
    final resolver = encodeDnsResolvers(await startResolver());
    final mode = EngineMode.values.byName(engine.name);
    <Result<void, Object>>[
      await rules.setGroupDnsDirectServers(group, resolver),
      await settings.setConnectionMode(ConnectionMode.proxy),
      await settings.setProxyPort(_proxyPort),
      await settings.setProxyAuth(false),
      await settings.setEngineMode(mode),
      await settings.setProbeAddress('http://ping.glitch.test'),
    ].forEach(valueOf);
    await vpn.setLogLevel(LogLevelChoice.debug);
    final log = vpn.onLog.listen(
      (line) => printOnFailure('${line.component}: ${line.message}'),
    );
    addTearDown(log.cancel);
    addTearDown(glitch._home.disconnect);
    // The shell has it follow the session.
    container.read(sessionGeoListsProvider);
    return glitch;
  }

  /// What every site opened past the VPN answers.
  static const directPage = 'from the open internet';

  final VpnEngine _engine;
  final ProviderContainer _container;
  final ScriptedServer _internet;
  late final _vpn = _container.read(vpnServiceProvider);
  late final _db = _container.read(appDatabaseProvider);
  late final _rules = _container.read(ruleRepositoryProvider);
  late final _settings = _container.read(settingsRepositoryProvider);
  late final _routing = _container.read(standardRoutingEditorProvider);
  late final _home = _container.read(homeControllerProvider.notifier);
  late final int _provider;
  late final ScriptedServer _lists;
  var _came = 0;

  /// The port of the app's proxy.
  int port = _proxyPort;

  /// The servers the engine was handed, in their order.
  late List<String> pool;

  List<String> get askedDirectly => sitesAsked(_internet);

  /// Adds a provider that names [links], and answers how many servers came.
  Future<int> addSubscription(List<String> links) async {
    final provider = await startExit(links.join('\n'));
    return addSubscriptionAt('${provider.url()}');
  }

  /// Adds the provider at [url], and answers how many servers came.
  Future<int> addSubscriptionAt(String url) async {
    final fetched = valueOf(await _home.addSubscription(url));
    final added = (fetched as FirstFetchLanded).added;
    _provider = added.providerId;
    return added.serverCount;
  }

  /// Saves [links] as servers the provider named, none of them pinged yet.
  Future<void> fillSubscription(List<String> links) => _db.batch(
    (batch) => batch.insertAll(_db.servers, [
      for (final (place, link) in links.indexed)
        ServersCompanion.insert(
          providerId: _provider,
          rawLink: link,
          protocol: ServerProtocol.vless,
          name: 'Made up $place',
          host: Uri.parse(link).host,
          port: Uri.parse(link).port,
          addedAt: DateTime.now(),
        ),
    ]),
  );

  /// Presses Update on the provider, and answers whether its list came.
  Future<bool> update() async {
    final pressed = valueOf(await _home.refreshSubscription(_provider));
    expect(pressed.skipped, isFalse);
    return !pressed.fetchFailed;
  }

  /// Chooses «Through a server», the one added at [place], for downloads.
  Future<void> downloadThroughAdded(int place) async {
    final added = await _db.select(_db.servers).get();
    final chosen = SelectedServer(added[place].id);
    valueOf(await _settings.setUpdateServer(chosen));
  }

  /// Chooses «Through a server», the Auto of the provider, for downloads.
  Future<void> downloadThroughAuto() async => valueOf(
    await _settings.setUpdateServer(SelectedBalancer.ofProvider(_provider)),
  );

  /// Pastes [config] into Add configuration, with every ping sent to [ping].
  Future<AddConfigOutcome> paste(String config, {required String ping}) async {
    await pingAt(ping);
    return _home.addConfigs(config);
  }

  Future<void> pingAt(String host) async =>
      valueOf(await _settings.setProbeAddress('http://$host'));

  /// The ping each server shows, null where it did not answer.
  Future<List<int?>> pings() async {
    await pingsCome();
    final saved = await _db.select(_db.servers).get();
    return [for (final row in saved) row.lastPingMs];
  }

  /// Presses Ping on the servers at [places], in the order they were added, or
  /// on all of them. Ends with the run, and answers the ping it gave each, null
  /// where it gave none.
  Future<List<int?>> ping([List<int>? places]) async {
    const unmeasured = ServersCompanion(
      lastPingMs: Value(null),
      lastPingAt: Value(null),
    );
    await _db.update(_db.servers).write(unmeasured);
    final added = await _db.select(_db.servers).get();
    final pressed = [
      for (final place in places ?? added.indexed.map((server) => server.$1))
        added[place],
    ];
    valueOf(await _home.measureServersPings(pressed));
    final shown = {
      for (final row in await _db.select(_db.servers).get())
        row.id: row.lastPingMs,
    };
    return [for (final server in pressed) shown[server.id]];
  }

  /// What Home says of a press on Connect that starts nothing.
  Future<String> refusal() async =>
      failureOf(await _home.connect()).localized(AppLocale.en.buildSync());

  Future<void> choose(XrayServer server) async =>
      valueOf(await _home.selectServer(await _idOf(server)));

  /// Chooses the server added at [place].
  Future<void> chooseAdded(int place) async {
    final added = await _db.select(_db.servers).get();
    valueOf(await _home.selectServer(added[place].id));
  }

  Future<int> _idOf(XrayServer server) async {
    final saved = await _db.select(_db.servers).get();
    return saved.singleWhere((row) => row.name == server.name).id;
  }

  Future<void> chooseAuto() async =>
      valueOf(await _home.selectGroupAuto(ProviderGroupKey(_provider)));

  /// Ends once the ping of every server, which adding them starts, is stored.
  Future<void> pingsCome() async {
    var unmeasured = true;
    while (unmeasured) {
      await pumpEventQueue();
      final saved = await _db.select(_db.servers).get();
      unmeasured = saved.any((row) => row.lastPingAt == null);
    }
  }

  Future<void> sendOnlyListedThroughVpn() async =>
      valueOf(await _settings.setCatchAll(CatchAll.directAll));

  /// Puts a site, or a country by its two letters, on the list of [outcome].
  Future<void> list(String value, RuleOutcome outcome) async {
    final kind =
        value.contains('.')
            ? StandardEntryKind.site
            : StandardEntryKind.country;
    valueOf(await _routing.add(kind: kind, value: value, outcome: outcome));
  }

  /// Adds the rule of Advanced that sends [site] through [server].
  Future<void> sendThrough(XrayServer server, String site) async {
    valueOf(await _settings.setDesktopAdvanced(true));
    final id = await _idOf(server);
    valueOf(
      await _rules.addRule(
        groupId: await _rules.defaultGroupId(),
        kind: RuleKind.domain,
        value: site,
        outcome: RuleOutcome.route,
        target: RouteTarget.server(serverId: id, name: server.name),
      ),
    );
  }

  Future<void> askForLogin(String login, String password) async {
    valueOf(await _settings.setProxyAuth(true));
    valueOf(
      await _settings.setProxyCredentials(login: login, password: password),
    );
  }

  Future<void> blockAds() async {
    final standard = await _container.read(standardRoutingProvider.future);
    valueOf(await _routing.setAdsBlocked(standard, blocked: true));
  }

  /// Has the ads come from an address of the user's own that serves [file].
  Future<void> readAdsFrom(Uint8List file) async {
    _lists = await startExit('');
    _lists.whenExhausted = ScriptedResponse(body: file);
    final url = '${_lists.url()}';
    valueOf(await _rules.setUserGeoUrls(geoipUrl: null, geositeUrl: url));
  }

  /// Has the ads come from [url], and downloads its file. Ends with the
  /// download, and answers the digest of what came, null where it did not.
  Future<String?> downloadAdsFrom(String url) async {
    valueOf(await _rules.setUserGeoUrls(geoipUrl: null, geositeUrl: url));
    await blockAds();
    await _container.read(geoGroupFetcherProvider).refreshAwaited({url});
    final source =
        await (_db.select(_db.geoSources)
          ..where((row) => row.url.equals(url))).getSingleOrNull();
    return downloadOf(url).failure == null ? source?.upstreamSha256 : null;
  }

  GeoDownloadState downloadOf(String url) =>
      _container.read(geoPipelineProvider).downloads.of(url);

  /// Has the address of the ads serve [file] from now on, and the app fetch it.
  Future<void> adsChangeTo(Uint8List file) async {
    _lists.whenExhausted = ScriptedResponse(body: file);
    final fetcher = _container.read(geoGroupFetcherProvider);
    await fetcher.refreshAwaited({'${_lists.url()}'});
    await adsCome();
  }

  /// What the rule of the ads says of its file; null where it says nothing.
  Future<GeoFileWait?> adsWait() async {
    final waits = GeoFileWaits.read(
      await _rules.loadGroups(),
      _container.read(geoPipelineProvider).downloads,
    );
    return waits.ofRules({
      for (final waiting in waits.rules)
        if (waiting.rule.outcome == RuleOutcome.reject) waiting.rule.id,
    });
  }

  bool get filesChangedSince =>
      _container.read(sessionGeoListsProvider) != null;

  /// Ends once the app has downloaded the file of the ads once more.
  Future<void> adsCome() async {
    final downloads = _container.read(geoPipelineProvider).downloads;
    final url = '${_lists.url()}';
    await until(
      () => _lists.requests.length > _came && !downloads.of(url).coming,
    );
    _came = _lists.requests.length;
  }

  /// Leaves the first bytes of every list the app has on the disk.
  Future<void> cutFilesShort() async {
    final cache = await _container.read(appFoldersProvider).cacheDirectory();
    await for (final file in cache.list(recursive: true)) {
      if (file is File) await file.writeAsBytes(truncatedGeoFile);
    }
  }

  /// How many times an engine was started for the last [connect].
  int starts = 0;

  /// Presses Connect, or Reconnect over a session. Ends once one is up, and on
  /// the engine the test is about.
  Future<void> connect() async {
    starts = 0;
    final starting = _vpn.onStatusChanged
        .where((update) => update.status == VpnStatus.connecting)
        .listen((_) => starts++);
    addTearDown(starting.cancel);
    final up = _vpn.onStatusChanged.firstWhere(
      (update) => update.status == VpnStatus.connected,
    );
    final handed = _vpn.onServerSelectionChanged.first;
    final over = _vpn.status.status == VpnStatus.connected;
    valueOf(await (over ? _home.reconnect() : _home.connect()));
    await up.timeout(
      const Duration(seconds: 10),
      onTimeout: () => fail('No session: ${_vpn.status.reason}'),
    );
    final VpnServerSelection(:engine, :servers) = await handed;
    await starting.cancel();
    expect(engine, _engine.name);
    pool = [for (final server in servers) server.name];
  }

  /// The page another program on this machine gets, null where the engine took
  /// the connection and closed it (52). Any other failure is no rule's answer.
  Future<String?> open(
    String site, {
    String? login,
    int? port,
    Duration patience = pagePatience,
  }) async {
    final read = await _read(
      site,
      login: login,
      port: port,
      patience: patience,
    );
    if (read.exitCode == 52) return null;
    expect(read.exitCode, 0, reason: '$site: ${read.stderr}');
    return '${read.stdout}';
  }

  /// Whether the proxy itself turns the program away (97).
  Future<bool> refuses(String site, {String? login}) async =>
      (await _read(site, login: login)).exitCode == 97;

  /// How long a page is waited for where the test names no time of its own.
  static const pagePatience = Duration(seconds: 5);

  Future<ProcessResult> _read(
    String site, {
    String? login,
    int? port,
    Duration patience = pagePatience,
  }) => Process.run('curl', [
    ...['-q', '-sS', '--noproxy', ''],
    ...['--max-time', '${patience.inSeconds}'],
    ...['--proxy', 'socks5h://127.0.0.1:${this.port}'],
    if (login != null) ...['--proxy-user', login],
    'http://$site:${port ?? _internet.port}',
  ]);

  /// Ends once the core has seen the session carry something.
  Future<void> carries() async {
    final known = Completer<void>();
    _container.listen(reportedStatsProvider, fireImmediately: true, (_, stats) {
      if (stats?.linkUp == true && !known.isCompleted) known.complete();
    });
    await known.future;
  }

  /// Ends once Home says «Reconnecting» in place of «Connected».
  Future<void> linkIsLost() async {
    final lost = Completer<void>();
    _container.listen(linkLostProvider, fireImmediately: true, (_, isLost) {
      if (isLost && !lost.isCompleted) lost.complete();
    });
    await lost.future;
  }

  Future<void> disconnect() => _home.disconnect();

  /// Ends once a change of server is on its way.
  Future<void> changing() => _vpn.onStatusChanged.firstWhere(
    (update) => update.status != VpnStatus.connected,
  );

  /// Changes the port under a session and has the app reconnect for it, which it
  /// does by itself where its window is there. Ends once a session is up again.
  Future<void> moveToAnotherPort() async {
    valueOf(await _settings.setProxyPort(_anotherPort));
    final up = _vpn.onStatusChanged.firstWhere(
      (update) => update.status == VpnStatus.connected,
    );
    valueOf((await _home.reconnectForChange())!);
    await up.timeout(
      const Duration(seconds: 10),
      onTimeout: () => fail('The session stayed on port $port'),
    );
    port = _anotherPort;
  }

  /// Starts a recording of routes.
  Future<void> record() =>
      _container.read(inspectorRecordingProvider.notifier).start();

  /// The way of each site in the recording, once it holds [sites] of them.
  Future<Map<String, Type>> recorded(int sites) async {
    final ways = <String, Type>{};
    while (ways.length < sites) {
      await settleRecordedFrame();
      for (final record
          in _container.read(inspectorRecordingProvider).records) {
        if (record.event.port == '${_internet.port}') {
          ways[record.event.host] = record.outcome.runtimeType;
        }
      }
    }
    return ways;
  }

  /// Whether anything on this machine takes a connection on [port].
  Future<bool> listens(int port) async {
    try {
      (await Socket.connect('127.0.0.1', port)).destroy();
      return true;
    } on SocketException {
      return false;
    }
  }
}
