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
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/vpn/session_geo.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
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

  /// The address still serves the held file.
  bool unchanged = false;

  @override
  Future<GeoFetchResult> fetch(
    GeoSource source, {
    required UpdateOwner owner,
    required GeoTagKind kind,
    required Set<String> wanted,
    void Function(int received, int total)? onProgress,
  }) async {
    fetches++;
    if (unchanged) return GeoNotModified(source.id);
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
    vpn = FakeVpnService(engines: {VpnEngine.xray})..reportsSteps = true;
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
  group('held files', () {
    final served = datOf([record('de', entries: 1)]);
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

    group('the engine refuses', () {
      setUp(() async {
        fetcher.unchanged = true;
        await holdGeoBlob(blobs, served);
      });

      Future<String> breaks(String url) async {
        final source = await GeoRepository(db).sourceByUrl(url);
        final namespace = geoNamespaceOf(source!.sha256!);
        vpn.brokenGeoFiles.add(namespace);
        return namespace;
      }

      Future<bool?> mark(RuleKind kind) async =>
          (await db.select(db.rules).get())
              .firstWhere((rule) => rule.kind == kind)
              .geoTagPresent;

      Future<void> connected() =>
          until(() => vpn.status.status == VpnStatus.connected);

      test('cost one press: the session comes up without its rule', () async {
        final broken = await breaks(typedGeoipUrl);
        expect(await mark(RuleKind.geoip), isTrue);

        await expectOk(home.connect());
        await connected();

        expect(vpn.geoFilesRead, [
          {broken},
          <String>{},
        ]);
        expect(sentRules(), isEmpty);
        expect(vpn.geoRuleIdsWithoutFile, hasLength(1));
        expect(await mark(RuleKind.geoip), isNull);
      });

      test('are left out though the store does not take it', () async {
        await breaks(typedGeoipUrl);
        await db.customStatement(
          'CREATE TRIGGER full BEFORE UPDATE OF refused_by ON geo_sources '
          "BEGIN SELECT RAISE(ABORT, 'full'); END",
        );

        await expectOk(home.connect());
        await connected();

        expect(vpn.geoFilesRead, hasLength(2));
      });

      test('are left out of the next start at once', () async {
        await breaks(typedGeoipUrl);
        await expectOk(home.connect());
        await connected();
        await home.disconnect();
        vpn.geoFilesRead.clear();

        await expectOk(home.connect());

        expect(vpn.geoFilesRead, [<String>{}]);
        expect(vpn.status.status, VpnStatus.connected);
      });

      test('serve the other engine, whose rule reads as working', () async {
        await breaks(typedGeoipUrl);
        await expectOk(home.connect());
        await connected();
        await home.disconnect();
        vpn.brokenGeoFiles.clear();
        vpn.engines
          ..clear()
          ..add(VpnEngine.mihomo);

        await expectOk(home.connect());

        expect(sentRules(), [endsWith('_de')]);
        expect(await mark(RuleKind.geoip), isTrue);
      });

      test('are each left out where two are broken', () async {
        final rules = container.read(ruleRepositoryProvider);
        valueOf(
          await rules.addRule(
            groupId: await rules.defaultGroupId(),
            kind: RuleKind.geosite,
            value: _ads,
            outcome: RuleOutcome.reject,
          ),
        );
        final digest = await holdGeoBlob(
          blobs,
          datOf([record(_ads, entries: 1)]),
        );
        await holdGeoFile(db, typedGeositeUrl, GeoTagKind.site, [
          _ads,
        ], sha256: digest);
        final both = {
          await breaks(typedGeoipUrl),
          await breaks(typedGeositeUrl),
        };

        await expectOk(home.connect());
        await connected();

        expect(vpn.geoFilesRead.map((files) => files.length), [2, 1, 0]);
        expect(vpn.geoFilesRead.first, both);
      });

      test('do not keep a change of server from being made', () async {
        await home.addConfigs('vless://uuid@b.example.com:443#B');
        await expectOk(home.connect());
        await breaks(typedGeoipUrl);
        final other = (await db.select(db.servers).get()).last;

        await expectOk(home.selectServer(other.id));

        expect(vpn.connected!.single.host, 'b.example.com');
        expect(vpn.status.status, VpnStatus.connected);
        expect(vpn.disconnects, 0);
        expect(sentRules(), isEmpty);
      });

      test('start nothing after a disconnect', () async {
        await breaks(typedGeoipUrl);
        await home.connect();
        await home.disconnect();
        await pumpEventQueue();

        expect(vpn.geoFilesRead, hasLength(1));
      });

      test('cost a start nobody pressed for nothing either', () async {
        await breaks(typedGeoipUrl);

        await connectAndRecordAutomaticStart(
          container,
          trigger: AutomaticStartTrigger.alwaysOn,
          connect: null,
          connectionMode: ConnectionMode.vpn,
        );

        expect(vpn.status.status, VpnStatus.connected);
        expect(vpn.geoFilesRead, hasLength(2));
        final start = await db.select(db.automaticStarts).getSingle();
        expect(start.reason, isNull);
      });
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
