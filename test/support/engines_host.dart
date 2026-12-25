// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_file_waits.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/sources/dns_editor_text.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/session_geo_lists.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/glitch_vpn_core_ffi.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import 'geo_dat_fixtures.dart' show truncatedGeoFile;
import 'home_harness.dart' show inMemoryStore;
import 'no_internet.dart';
import 'provider_container.dart';
import 'results.dart';
import 'scripted_server.dart';
import 'until.dart';
import 'xray_server.dart';

void onEachEngine(
  String name,
  Future<void> Function(Glitch glitch) body, {
  List<VpnEngine> engines = VpnEngine.values,
}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final engine in engines) {
    test(
      '$name, on ${engine.name}',
      () async => body(await Glitch.start(engine)),
      timeout: const Timeout(Duration(seconds: 30)),
      skip: xrayProgram == null ? 'XRAY names no server program' : null,
    );
  }
}

/// The files of this run. The core keeps the folder it was given first, so the
/// tests of a process share it.
final _files = Directory('build/engines_$pid').absolute;

/// Its own for each process, and below the ports a system hands out by itself.
final _proxyPort = 20000 + pid % 10000;

/// The app without its interface, in proxy mode, with nothing but this machine
/// behind its servers.
class Glitch {
  Glitch._(this._engine, this._container, this._internet);

  static Future<Glitch> start(VpnEngine engine) async {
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

  /// The servers the engine was handed, in their order.
  late List<String> pool;

  List<String> get askedDirectly => sitesAsked(_internet);

  /// Adds a provider that names [links], and answers how many servers came.
  Future<int> addSubscription(List<String> links) async {
    final provider = await startExit(links.join('\n'));
    final fetched = valueOf(await _home.addSubscription('${provider.url()}'));
    final added = (fetched as FirstFetchLanded).added;
    _provider = added.providerId;
    return added.serverCount;
  }

  Future<void> choose(XrayServer server) async {
    final saved = await _db.select(_db.servers).get();
    final chosen = saved.singleWhere((row) => row.name == server.name);
    valueOf(await _home.selectServer(chosen.id));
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

  /// Has the address of the ads serve [file] from now on, and the app fetch it.
  Future<void> adsChangeTo(Uint8List file) async {
    _lists.whenExhausted = ScriptedResponse(body: file);
    final fetcher = _container.read(geoGroupFetcherProvider);
    await fetcher.refreshAwaited({'${_lists.url()}'});
    await adsCome();
  }

  Future<void> disconnect() => _home.disconnect();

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
  Future<String?> open(String site) async {
    final read = await Process.run('curl', [
      ...['-q', '-sS', '--max-time', '5', '--noproxy', ''],
      ...['--proxy', 'socks5h://127.0.0.1:$_proxyPort'],
      'http://$site:${_internet.port}',
    ]);
    if (read.exitCode == 52) return null;
    expect(read.exitCode, 0, reason: '$site: ${read.stderr}');
    return '${read.stdout}';
  }
}
