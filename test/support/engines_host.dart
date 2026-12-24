// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/glitch_vpn_core_ffi.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import 'geo_downloads.dart';
import 'home_harness.dart';
import 'provider_container.dart';
import 'results.dart';

/// The program that plays the servers. CI's Engines job fetches it and the core.
final _xray = Platform.environment['XRAY'];

/// A user made up for the test servers.
const madeUpUser = '6f1c1c52-0d3b-4b7a-9a55-3d1f0c2b7e10';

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
      skip: _xray == null ? 'XRAY names no server program' : null,
    );
  }
}

/// Answers every site with its own page, so a page tells who was asked for it.
class SiteHost {
  SiteHost._(this.name, this._sites) {
    addTearDown(() => _sites.close(force: true));
    _sites.listen((request) {
      asked.add(request.headers.host!);
      printOnFailure('$name was asked for ${asked.last}');
      request.response
        ..write(page)
        ..close();
    });
  }

  static Future<SiteHost> start(String name) async =>
      SiteHost._(name, await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final String name;
  final HttpServer _sites;
  final List<String> asked = [];

  int get port => _sites.port;
  String get page => 'from $name';
}

/// The app without its interface, in proxy mode, with nothing but this machine
/// behind its servers.
class Glitch {
  Glitch._(this._container, this.internet, this._proxyPort);

  static Future<Glitch> start(VpnEngine engine) async {
    final folder = await Directory.systemTemp.createTemp('glitch_engines_');
    // Windows keeps mihomo's cache open past its session.
    addTearDown(
      () => folder.delete(recursive: true).then((_) {}, onError: (_) {}),
    );
    // Where mihomo keeps its cache in a session with no geo files. Linux has no
    // folder of its own for it.
    GlitchVpnCoreFfi.setEnvVar('xray.location.asset', folder.path);
    final container = makeContainer(
      inMemoryStore(),
      overrides: [
        appFoldersProvider.overrideWithValue(
          AppFolders(portableDataDirectory: folder),
        ),
        systemProxyProvider.overrideWithValue(null),
      ],
    );
    container.listen(standardRoutingProvider, (_, _) {});
    final internet = await SiteHost.start('the open internet');
    final glitch = Glitch._(container, internet, await _freePort());

    final settings = container.read(settingsRepositoryProvider);
    valueOf(await settings.setConnectionMode(ConnectionMode.proxy));
    valueOf(await settings.setProxyPort(glitch._proxyPort));
    valueOf(await settings.setProxyAuth(false));
    valueOf(
      await settings.setEngineMode(EngineMode.values.byName(engine.name)),
    );
    final rules = container.read(ruleRepositoryProvider);
    // The names that lead somewhere past the VPN.
    const openSites = ['bank.ru', 'bank.example', 'news.example'];
    valueOf(
      await rules.setGroupDnsHosts(
        await rules.defaultGroupId(),
        jsonEncode({for (final site in openSites) site: '127.0.0.1'}),
      ),
    );
    final vpn = container.read(vpnServiceProvider);
    await vpn.setLogLevel(LogLevelChoice.debug);
    final log = vpn.onLog.listen(
      (line) => printOnFailure('${line.component}: ${line.message}'),
    );
    addTearDown(log.cancel);
    addTearDown(glitch._home.disconnect);
    return glitch;
  }

  final ProviderContainer _container;
  final int _proxyPort;

  /// Who answers a site opened past the VPN.
  final SiteHost internet;

  HomeController get _home => _container.read(homeControllerProvider.notifier);
  StandardRoutingEditor get _routing =>
      _container.read(standardRoutingEditorProvider);

  Future<SiteHost> addServer(String name) async {
    final sites = await SiteHost.start(name);
    final port = await _freePort();
    await _startXray(port: port, sitesPort: sites.port);
    await addLink(
      'vless://$madeUpUser@127.0.0.1:$port#${Uri.encodeComponent(name)}',
    );
    return sites;
  }

  Future<void> addLink(String link) async =>
      expect((await _home.addConfigs(link)).added, 1);

  Future<void> choose(SiteHost server) async {
    final db = _container.read(appDatabaseProvider);
    final saved = await db.select(db.servers).get();
    final chosen = saved.singleWhere((row) => row.name == server.name);
    valueOf(await _home.selectServer(chosen.id));
  }

  Future<void> chooseAuto() async {
    final db = _container.read(appDatabaseProvider);
    final provider = await db.select(db.providers).getSingle();
    valueOf(await _home.selectGroupAuto(ProviderGroupKey(provider.id)));
  }

  Future<void> sendOnlyListedThroughVpn() async => valueOf(
    await _container
        .read(settingsRepositoryProvider)
        .setCatchAll(CatchAll.directAll),
  );

  Future<void> list(
    String value,
    RuleOutcome outcome, {
    StandardEntryKind kind = StandardEntryKind.site,
  }) async =>
      valueOf(await _routing.add(kind: kind, value: value, outcome: outcome));

  Future<void> blockAds() async => valueOf(
    await _routing.setAdsBlocked(
      await _container.read(standardRoutingProvider.future),
      blocked: true,
    ),
  );

  /// Has the ads come from an address of the user's own: [held] is the file as
  /// it lies on the disk, null for one that never came.
  Future<void> readAdsFromOwnFile(Uint8List? held) async {
    await typeGeoAddresses(_container.read(ruleRepositoryProvider));
    if (held == null) return;
    await holdGeoFile(
      _container.read(appDatabaseProvider),
      typedGeositeUrl,
      GeoTagKind.site,
      [adsGeositeTag],
      sha256: await holdGeoBlob(_container.read(geoBlobStoreProvider), held),
    );
  }

  /// Returns once the session is up, and throws what refused it.
  Future<void> connect() async {
    final settled = _container
        .read(vpnServiceProvider)
        .onStatusChanged
        .firstWhere(
          (update) =>
              update.status == VpnStatus.connected ||
              update.status == VpnStatus.error,
        );
    if (await _home.connect() case Err(:final failure)) throw failure;
    final VpnStatusUpdate(:status, :reason) = await settled;
    if (status == VpnStatus.error) throw StateError('$reason');
  }

  /// The page another program on this machine gets, null when none comes.
  Future<String?> open(String site) async {
    final answer = await Process.run('curl', [
      ...['--silent', '--max-time', '5'],
      ...['--proxy', 'socks5h://127.0.0.1:$_proxyPort'],
      'http://$site:${internet.port}',
    ]);
    return answer.exitCode == 0 ? answer.stdout as String : null;
  }
}

/// A VLESS server whose every connection ends at [sitesPort] on this machine.
Future<void> _startXray({required int port, required int sitesPort}) async {
  final xray = await Process.start(_xray!, ['run']);
  addTearDown(xray.kill);
  // Without the firewall's rule its own machine is out of a server's reach.
  xray.stdin.write(
    '''
{"inbounds": [{"listen": "127.0.0.1", "port": $port, "protocol": "vless",
  "settings": {"decryption": "none", "clients": [{"id": "$madeUpUser"}]}}],
 "outbounds": [{"protocol": "freedom",
  "settings": {"redirect": "127.0.0.1:$sitesPort", "firewall": [{"action": "allow"}]}}]}''',
  );
  await xray.stdin.close();
  final lines = xray.stdout.transform(utf8.decoder).asBroadcastStream();
  lines.listen(printOnFailure);
  await lines.firstWhere((line) => line.contains(' started'));
}

Future<int> _freePort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}
