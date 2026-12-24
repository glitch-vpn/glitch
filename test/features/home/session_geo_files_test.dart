// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/system_start.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_fetcher.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/vpn/session_geo.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fake_windows_kill_switch.dart';
import '../../support/geo_dat_fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/geo_downloads.dart';
import '../../support/held_routing.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';

const _ads = 'category-ads-all';

/// Brings [served] whatever the address, as a file held whole.
class _ServingFetcher implements GeoFetcher {
  _ServingFetcher(this._blobs, this._db, this.served);

  final GeoBlobStore _blobs;
  final AppDatabase _db;
  final Uint8List served;
  int fetches = 0;

  @override
  Future<GeoFetchResult> fetch(
    GeoSource source, {
    required UpdateOwner owner,
    required GeoTagKind kind,
    required Set<String> wanted,
    void Function(int received, int total)? onProgress,
  }) async {
    fetches++;
    final digest = await holdGeoBlob(_blobs, served);
    await holdGeoFile(_db, source.url, kind, wanted, sha256: digest);
    return GeoFetched(source.id, sha256: digest, bytes: served.length);
  }
}

// The files a session's rules lack are asked for once it is up, and taken up by
// the Reconnect the notice offers.
void main() {
  late AppDatabase db;
  late FakeVpnService vpn;
  late SessionGeoDownloads files;
  late ProviderContainer container;
  late HomeController home;
  late SaidNotices notices;

  /// «Wi-Fi only» is on, and the network carries a limit.
  late bool metered;

  late FakeWindowsKillSwitch killSwitch;

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    metered = false;
    killSwitch = FakeWindowsKillSwitch(
      const WindowsKillSwitchState(reported: true),
    );
    db = inMemoryStore();
    vpn = FakeVpnService()..reportsSteps = true;
    files = SessionGeoDownloads(
      db,
      backgroundAllowed: () async => !metered,
      windowsAutomaticTrafficAllowed:
          () => container.read(windowsAutomaticTrafficAllowedProvider),
    );
    container = makeContainer(
      db,
      overrides: [
        ...files.dataOverrides,
        vpnServiceProvider.overrideWithValue(vpn),
        windowsKillSwitchProvider.overrideWith(() => killSwitch),
      ],
    );
    await typeGeoAddresses(files.rules);
    container.listen(windowsAutomaticTrafficAllowedProvider, (_, _) {});
    home = container.read(homeControllerProvider.notifier);
    await home.addConfigs('vless://uuid@a.example.com:443#A');
    await home.selectServer((await db.select(db.servers).get()).single.id);
    notices = SaidNotices();
    container.read(heldRoutingChangeProvider.notifier).attach(notices);
    await pumpEventQueue();
  });

  Future<void> blockAds() async => valueOf(
    await files.rules.addRule(
      groupId: await files.rules.defaultGroupId(),
      kind: RuleKind.geosite,
      value: _ads,
      outcome: RuleOutcome.reject,
    ),
  );

  Iterable<String> sentRules() =>
      vpn.groups.expand((group) => group.rules).map((rule) => rule.value);

  Future<void> expectOk(Future<Result<void, ConnectFailure>> start) async {
    expect(await start, isA<Ok<void, ConnectFailure>>());
    await pumpEventQueue();
  }

  Future<void> failDownload() async {
    files.fail(typedGeositeUrl);
    await pumpEventQueue();
  }

  test('a first connect with the Kill switch on and ads blocked brings the '
      'file, and the Reconnect blocks them', () async {
    killSwitch.setOn(true);
    final watching = files.fetcher.watchRules();
    addTearDown(watching.cancel);
    await blockAds();
    await pumpEventQueue();
    expect(files.asked, isEmpty);

    await expectOk(home.connect());
    expect(sentRules(), isEmpty);
    expect(files.asked, [typedGeositeUrl]);
    expect(notices.said, isEmpty);

    files.land(typedGeositeUrl);
    await pumpEventQueue();
    expect(notices.said, [appliesLate]);

    await expectOk(home.reconnect());
    expect(sentRules(), ['gaa_$_ads']);
    expect(files.asked, [typedGeositeUrl]);
  });

  test('a file that failed a moment before the press is tried again through '
      'the session, once', () async {
    final watching = files.fetcher.watchRules();
    addTearDown(watching.cancel);
    await blockAds();
    await pumpEventQueue();
    await failDownload();
    expect(files.asked, hasLength(1));

    await expectOk(home.connect());
    expect(files.asked, hasLength(2));
    await failDownload();
    files.fetcher.scheduleUserGroups();
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();

    expect(files.asked, hasLength(2));
  });

  test('is asked for only once the session is up, however many presses '
      'asked for it', () async {
    vpn.reportsSteps = false;
    await blockAds();

    final presses = [home.connect(), home.connect()];
    for (final press in presses) {
      await expectOk(press);
    }
    expect(files.asked, isEmpty);
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();
    await failDownload();

    expect(files.asked, [typedGeositeUrl]);
  });

  test('is not asked for when the session does not come up', () async {
    vpn.reportsSteps = false;
    await blockAds();

    await expectOk(home.connect());
    vpn.emit(VpnStatus.error);
    await pumpEventQueue();

    expect(files.asked, isEmpty);
  });

  test('with Wi-Fi only on, a network with a limit holds back a start nobody '
      'pressed and not a press', () async {
    metered = true;
    await blockAds();

    await expectOk(home.connectStoredSelection());
    expect(files.asked, isEmpty);
    await expectOk(home.reconnect());

    expect(files.asked, [typedGeositeUrl]);
  });

  test('nothing is asked of a session whose rules lack nothing', () async {
    await expectOk(home.connect());

    expect(files.asked, isEmpty);
  });

  group('a second file behind the one on its way', () {
    late int otherServer;

    setUp(() async {
      await home.addConfigs('vless://uuid@b.example.com:443#B');
      otherServer = (await db.select(db.servers).get()).last.id;
      final groupId = await files.rules.defaultGroupId();
      for (final (kind, value) in [
        (RuleKind.geosite, _ads),
        (RuleKind.geoip, 'de'),
      ]) {
        valueOf(
          await files.rules.addRule(
            groupId: groupId,
            kind: kind,
            value: value,
            outcome: RuleOutcome.reject,
          ),
        );
      }
      await expectOk(home.connect());
      expect(files.asked, hasLength(1));
    });

    Future<void> landFirst() async {
      files.land(files.asked.first);
      await pumpEventQueue();
    }

    test('is asked for while the session runs', () async {
      await landFirst();

      expect(files.asked.toSet(), {typedGeoipUrl, typedGeositeUrl});
    });

    test('is not asked for past a Disconnect', () async {
      await home.disconnect();
      await landFirst();

      expect(files.asked, hasLength(1));
    });

    test('is asked for by the session on another server alone', () async {
      final stopping = vpn.replacedStopGate = Completer<void>();
      final moved = home.selectServer(otherServer);
      await pumpEventQueue();
      await landFirst();
      expect(files.asked, hasLength(1));

      stopping.complete();
      await expectOk(moved);
      expect(files.asked.toSet(), {typedGeoipUrl, typedGeositeUrl});
      expect(files.asked, hasLength(2));
    });

    test('is not fetched again once another download has brought it', () async {
      final second =
          files.asked.single == typedGeoipUrl
              ? (typedGeositeUrl, GeoTagKind.site, _ads)
              : (typedGeoipUrl, GeoTagKind.ip, 'de');
      await holdGeoFile(db, second.$1, second.$2, [second.$3]);
      await landFirst();

      expect(files.asked, hasLength(1));
    });
  });

  // The pipeline here is the app's own, over held files on the disk.
  group('held files that cannot be read', () {
    final served = record('de', entries: 1, addresses: true);
    late Directory cache;
    late GeoBlobStore blobs;
    late _ServingFetcher fetcher;

    /// False for a folder of held files that throws when it is asked for.
    late bool opens;

    setUp(() async {
      opens = true;
      cache = await Directory.systemTemp.createTemp('session_geo_');
      addTearDown(() => cache.delete(recursive: true));
      Future<Directory> folder() async =>
          opens ? cache : throw const FileSystemException('closed');
      blobs = GeoBlobStore(folder);
      final geo = GeoRepository(db);
      final rules = RuleRepository(db);
      fetcher = _ServingFetcher(blobs, db, served);
      container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          windowsKillSwitchProvider.overrideWith(
            () => FakeWindowsKillSwitch(killSwitch.held),
          ),
          geoPipelineProvider.overrideWithValue(
            GeoPipeline(
              fetcher: fetcher,
              blobStore: blobs,
              repository: geo,
              rules: rules,
              cacheDirectory: folder,
              supportDirectory: folder,
            ),
          ),
        ],
      );
      container.listen(windowsAutomaticTrafficAllowedProvider, (_, _) {});
      home = container.read(homeControllerProvider.notifier);
      notices = SaidNotices();
      container.read(heldRoutingChangeProvider.notifier).attach(notices);

      valueOf(
        await rules.addRule(
          groupId: await rules.defaultGroupId(),
          kind: RuleKind.geoip,
          value: 'de',
          outcome: RuleOutcome.reject,
        ),
      );
      final digest = await holdGeoBlob(
        blobs,
        truncatedGeoFile,
        content: served,
      );
      await holdGeoFile(db, typedGeoipUrl, GeoTagKind.ip, [
        'de',
      ], sha256: digest);
      await home.selectServer((await db.select(db.servers).get()).first.id);
    });

    Future<void> until(bool Function() reached) async {
      for (var turn = 0; turn < 500 && !reached(); turn++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(reached(), isTrue);
    }

    test('a closed-app start records a refusal before returning', () async {
      final digest = await holdGeoBlob(blobs, served);
      vpn.reportsSteps = false;
      final start = connectAndRecordAutomaticStart(
        container,
        trigger: AutomaticStartTrigger.quickAction,
        connect: null,
        connectionMode: ConnectionMode.vpn,
      );
      await until(() => vpn.connected != null);
      vpn.emit(VpnStatus.connecting);
      vpn.emit(
        VpnStatus.error,
        reason:
            '[Mihomo] Failed to start: [GeoIP] error when loading GeoIP: invalid IP',
      );
      await start;
      final source = await GeoRepository(db).sourceByUrl(typedGeoipUrl);
      expect(source?.refusedSha256, digest);
      expect(source?.sha256, isNull);
    });

    test('an unread file does not condemn its contents', () async {
      await holdGeoBlob(blobs, served);
      vpn.reportsSteps = false;
      await expectOk(home.connect());
      vpn.emit(
        VpnStatus.error,
        reason: '[Xray] Failed to start: failed to open geoip.dat',
      );
      await pumpEventQueue();
      vpn.reportsSteps = true;
      await expectOk(home.connect());
      expect(sentRules(), [endsWith('_de')]);
      expect(fetcher.fetches, 0);
    });

    for (final changeServer in [false, true]) {
      final action = changeServer ? 'change of server' : 'reconnect';
      test(
        'a refused $action keeps the session and leaves out the file on retry',
        () async {
          if (changeServer) {
            await home.addConfigs('vless://uuid@b.example.com:443#B');
          }
          final other = (await db.select(db.servers).get()).last.id;
          await holdGeoBlob(blobs, served);
          await expectOk(home.connect());
          expect(sentRules(), [endsWith('_de')]);
          vpn.swapFailure = const SwitchFailed(null, (
            kind: GeoTagKind.ip,
            namespace: null,
          ));
          final result =
              changeServer
                  ? await home.selectServer(other)
                  : await home.reconnect();
          expect(
            (failureOf(result) as SwitchFailed).geoFile?.kind,
            GeoTagKind.ip,
          );
          expect(vpn.status.status, VpnStatus.connected);
          expect(sentRules(), [endsWith('_de')]);
          vpn.swapFailure = null;
          await expectOk(home.reconnect());
          expect(sentRules(), isEmpty);
          final downloads = container.read(geoPipelineProvider).downloads;
          await until(
            () => fetcher.fetches == 1 && !downloads.of(typedGeoipUrl).coming,
          );
        },
      );
    }

    test('a refused start leaves its geo file out of the next connect', () async {
      await holdGeoBlob(blobs, served);
      vpn.reportsSteps = false;
      await expectOk(home.connect());
      expect(sentRules(), [endsWith('_de')]);
      vpn.emit(
        VpnStatus.error,
        reason:
            '[Mihomo] Failed to start: [GeoIP] error when loading GeoIP: invalid IP',
      );
      await pumpEventQueue();

      vpn.reportsSteps = true;
      await expectOk(home.connect());
      expect(sentRules(), isEmpty);
      expect(vpn.status.status, VpnStatus.connected);
      final downloads = container.read(geoPipelineProvider).downloads;
      await until(
        () => fetcher.fetches == 1 && !downloads.of(typedGeoipUrl).coming,
      );
    });

    test('one that does not parse is fetched again, and the Reconnect takes '
        'its rule up', () async {
      await expectOk(home.connect());
      expect(sentRules(), isEmpty);

      await until(() => notices.said.isNotEmpty);
      expect(notices.said, [appliesLate]);
      expect(fetcher.fetches, 1);

      await expectOk(home.reconnect());
      expect(sentRules(), [endsWith('_de')]);
      await pumpEventQueue();
      expect(fetcher.fetches, 1);
    });

    test('a change of server goes on without them where their folder does not '
        'open', () async {
      await home.addConfigs('vless://uuid@b.example.com:443#B');
      await expectOk(home.connect());
      await until(() => notices.said.isNotEmpty);
      opens = false;

      await expectOk(
        home.selectServer((await db.select(db.servers).get()).last.id),
      );

      expect(vpn.replacements, hasLength(1));
      expect(vpn.disconnects, 0);
      expect(vpn.status.status, VpnStatus.connected);
      expect(sentRules(), isEmpty);
      expect(
        container.read(sessionGeoWarningProvider)?.warning,
        GeoWarning.preparationFailed,
      );
    });
  });
}
