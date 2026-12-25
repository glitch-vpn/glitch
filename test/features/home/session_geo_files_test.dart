// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_fetcher.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/geo/geo_file_waits.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/service_resume.dart';
import 'package:glitch/data/vpn/session_geo.dart';
import 'package:glitch/data/vpn/session_geo_lists.dart';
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
import '../../support/until.dart';

const _ads = 'category-ads-all';

/// Holds [bytes] as the file of [url] with [tags], and gives its digest. A sweep
/// takes what no row names, so both come in one turn, as a download's do.
Future<String> _holdFile(
  GeoBlobStore blobs,
  AppDatabase db,
  Uint8List bytes, {
  required String url,
  required GeoTagKind kind,
  required Iterable<String> tags,
}) => blobs.inTurn(() async {
  final digest = await holdGeoBlob(blobs, bytes);
  await holdGeoFile(db, url, kind, tags, sha256: digest);
  return digest;
});

/// Brings [served] whatever the address, as a file held whole.
class _ServingFetcher implements GeoFetcher {
  _ServingFetcher(this._blobs, this._db, this.served);

  final GeoBlobStore _blobs;
  final AppDatabase _db;
  final Uint8List served;
  int fetches = 0;
  final addresses = <String>{};

  @override
  Future<GeoFetchResult> fetch(
    GeoSource source, {
    required UpdateOwner owner,
    required GeoTagKind kind,
    required Set<String> wanted,
    void Function(int received, int total)? onProgress,
  }) async {
    fetches++;
    addresses.add(source.url);
    final digest = await _holdFile(
      _blobs,
      _db,
      served,
      url: source.url,
      kind: kind,
      tags: wanted,
    );
    return GeoFetched(source.id, sha256: digest, bytes: served.length);
  }
}

// The files a session's rules lack are asked for once it is up, and taken up by
// the reconnect that follows.
void main() {
  late AppDatabase db;
  late FakeVpnService vpn;
  late SessionGeoFiles files;
  late ProviderContainer container;
  late HomeController home;
  late ReconnectsAsked asks;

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
    files = SessionGeoFiles(
      db,
      backgroundAllowed: () async => !metered,
      windowsAutomaticTrafficAllowed:
          () => container.read(windowsAutomaticTrafficAllowedProvider),
    );
    asks = ReconnectsAsked();
    container = makeContainer(
      db,
      overrides: [
        ...files.dataOverrides,
        vpnServiceProvider.overrideWithValue(vpn),
        windowsKillSwitchProvider.overrideWith(() => killSwitch),
        ...asks.overrides,
      ],
    );
    await typeGeoAddresses(files.rules);
    container.listen(windowsAutomaticTrafficAllowedProvider, (_, _) {});
    home = container.read(homeControllerProvider.notifier);
    await home.addConfigs('vless://uuid@a.example.com:443#A');
    await home.selectServer((await db.select(db.servers).get()).single.id);
    container.read(heldRoutingChangeProvider.notifier).attach(asks);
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
    expect(asks.count, 0);

    files.land(typedGeositeUrl);
    await pumpEventQueue();
    expect(asks.count, 1);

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
    final served = datOf([record('de', entries: 1)]);
    late Directory cache;
    late GeoBlobStore blobs;
    late _ServingFetcher fetcher;

    /// False for a folder of held files that throws when it is asked for.
    late bool opens;

    /// Opens the app over the store and the session there are.
    late void Function() open;

    setUp(() async {
      opens = true;
      cache = await Directory.systemTemp.createTemp('session_geo_');
      // A download still under way writes into it once more.
      addTearDown(
        () => until(() {
          try {
            cache.deleteSync(recursive: true);
            return true;
          } on FileSystemException {
            return false;
          }
        }),
      );
      Future<Directory> folder() async =>
          opens ? cache : throw const FileSystemException('closed');
      blobs = GeoBlobStore(folder);
      final geo = GeoRepository(db);
      final rules = RuleRepository(db);
      fetcher = _ServingFetcher(blobs, db, served);
      asks = ReconnectsAsked();
      open = () {
        container = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(vpn),
            unattendedConnectProvider.overrideWith(connectHomeUnattended),
            windowsKillSwitchProvider.overrideWith(
              () => FakeWindowsKillSwitch(killSwitch.held),
            ),
            ...asks.overrides,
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
        container.read(heldRoutingChangeProvider.notifier).attach(asks);
      };
      open();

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

    test('one that does not parse is fetched again, and the Reconnect takes '
        'its rule up', () async {
      await expectOk(home.connect());
      expect(sentRules(), isEmpty);

      await until(() => asks.count > 0);
      expect(asks.count, 1);
      expect(fetcher.fetches, 1);

      await expectOk(home.reconnect());
      expect(sentRules(), [endsWith('_de')]);
      await pumpEventQueue();
      expect(fetcher.fetches, 1);
    });

    group('are left out by the engine', () {
      late String unread;

      /// Holds a file with the list «de» at the address, of as many entries, and
      /// gives the name of the list.
      Future<String> hold(int entries, {String url = typedGeoipUrl}) async {
        final bytes = datOf([record('de', entries: entries)]);
        final digest = await _holdFile(
          blobs,
          db,
          bytes,
          url: url,
          kind: GeoTagKind.ip,
          tags: ['de'],
        );
        return 'geoip:${geoNamespaceOf(digest)}de';
      }

      Future<GeoFileWaits> waits() async {
        await pumpEventQueue();
        return GeoFileWaits.read(
          await RuleRepository(db).loadGroups(),
          container.read(geoPipelineProvider).downloads,
        );
      }

      Future<void> expectSaid(Matcher said) async {
        final read = await waits();
        expect(
          read.ofRules({for (final waiting in read.rules) waiting.rule.id}),
          said,
        );
      }

      final out = equals(const GeoFileFailed(geoListUnread));

      Future<void> comes(int entries) async {
        await hold(entries);
        container.read(geoPipelineProvider).downloads.finish(typedGeoipUrl);
        await pumpEventQueue();
      }

      /// Every download under way has ended.
      Future<void> downloaded() async {
        final downloads = container.read(geoPipelineProvider).downloads;
        await until(
          () => fetcher.addresses.every((url) => !downloads.of(url).coming),
        );
      }

      /// The app closed and opened again.
      Future<void> relaunch() async {
        vpn =
            FakeVpnService()
              ..reportsSteps = true
              ..unreadGeoLists = vpn.unreadGeoLists
              ..brokenGeoLists.addAll(vpn.brokenGeoLists)
              ..groups = vpn.groups
              ..emit(vpn.status.status)
              ..sessionMark = vpn.sessionMark;
        open();
        await pumpEventQueue();
      }

      bool owed() => container.read(sessionGeoListsProvider) != null;

      setUp(() async => unread = await hold(1));

      test(
        'and their rules say so until another file comes, which is taken up',
        () async {
          await expectOk(home.connect());
          vpn.leaveOutGeoLists({unread});
          await expectSaid(out);
          vpn.leaveOutGeoLists({unread});
          await expectSaid(out);
          expect(asks.count, 0);

          await comes(2);
          await until(() => asks.count > 0);
          expect(asks.keptRules, [true]);
          await expectSaid(isNull);
          // The core names them again as the app comes back to its session.
          vpn.leaveOutGeoLists({unread});
          await expectSaid(isNull);

          await expectOk(home.reconnect());
          expect(owed(), isFalse);
          vpn.leaveOutGeoLists({});
          await expectSaid(isNull);
          expect(owed(), isFalse);
          await downloaded();
        },
      );

      test('and an app opened over the session says so, and that another file '
          'has come', () async {
        await expectOk(home.connect());
        vpn.leaveOutGeoLists({unread});
        await expectSaid(out);
        await relaunch();
        await expectSaid(out);
        expect(owed(), isFalse);

        await comes(2);
        await relaunch();
        expect(owed(), isTrue);
      });

      test(
        'and the rules say so after the session, until the app is closed',
        () async {
          await expectOk(home.connect());
          vpn.leaveOutGeoLists({unread});
          await expectSaid(out);
          await home.disconnect();
          vpn.unreadGeoLists = null;
          await expectSaid(out);
          await relaunch();
          await expectSaid(isNull);
          expect(owed(), isFalse);
        },
      );

      test('and the rules say so no more once another file has come after the '
          'session', () async {
        await expectOk(home.connect());
        vpn.leaveOutGeoLists({unread});
        await expectSaid(out);
        await home.disconnect();
        vpn.unreadGeoLists = null;
        await expectSaid(out);

        await comes(2);
        await expectSaid(isNull);
        expect(owed(), isFalse);
      });

      test(
        'and of two addresses with one file each says so, until its own list '
        'runs',
        () async {
          const other = 'https://other.example.com/geoip.dat';
          final rules = RuleRepository(db);
          await hold(1, url: other);
          final groupId = await db
              .into(db.ruleGroups)
              .insert(
                RuleGroupsCompanion.insert(
                  position: const Value(1),
                  geoipUrl: const Value(other),
                ),
              );
          valueOf(
            await rules.addRule(
              groupId: groupId,
              kind: RuleKind.geoip,
              value: '!de',
              outcome: RuleOutcome.direct,
            ),
          );

          await expectOk(home.connect());
          vpn.leaveOutGeoLists({unread});
          expect((await waits()).rules.map((waiting) => waiting.url).toSet(), {
            typedGeoipUrl,
            other,
          });

          await comes(2);
          expect(owed(), isTrue);
          await expectOk(home.reconnect());
          vpn.leaveOutGeoLists({unread});
          expect((await waits()).rules.map((waiting) => waiting.url), [other]);
          await downloaded();
        },
      );

      group('and a change nobody asked for', () {
        Future<void> givenUp() => until(
          () =>
              container.read(heldRoutingChangeProvider) ==
              ChangeStanding.refused,
        );

        /// Whose sites are blocked by a second list of the same file.
        Future<void> blockFrance() async => valueOf(
          await RuleRepository(db).addRule(
            groupId: await RuleRepository(db).defaultGroupId(),
            kind: RuleKind.geoip,
            value: 'fr',
            outcome: RuleOutcome.reject,
          ),
        );

        /// A file with both lists, of as many entries each, comes to the address.
        /// The answer names the lists of [broken] as the core does.
        Future<Set<String>> bothCome(
          int entries, {
          Set<String> broken = const {},
        }) async {
          final bytes = datOf([
            record('de', entries: entries),
            record('fr', entries: entries),
          ]);
          final digest = await _holdFile(
            blobs,
            db,
            bytes,
            url: typedGeoipUrl,
            kind: GeoTagKind.ip,
            tags: ['de', 'fr'],
          );
          final names = {
            for (final list in broken) 'geoip:${geoNamespaceOf(digest)}$list',
          };
          vpn.brokenGeoLists.addAll(names);
          container.read(geoPipelineProvider).downloads.finish(typedGeoipUrl);
          await pumpEventQueue();
          return names;
        }

        /// A session whose file has a broken «de» and a good «fr».
        Future<void> connectWithout() async {
          vpn.marksSessions = true;
          await blockFrance();
          final out = await bothCome(1, broken: {'de'});
          await expectOk(home.connect());
          vpn.leaveOutGeoLists(out);
          await pumpEventQueue();
        }

        late Future<void> lastStart;

        setUp(() {
          asks.answer = () {
            final start = home.reconnectForChange(
              keepsRules: asks.keptRules.last,
            );
            lastStart = start;
            return start;
          };
        });

        test('takes a mended file up in place', () async {
          await connectWithout();
          expect(asks.count, 0);

          await bothCome(2);
          await until(() => !owed());

          expect(vpn.inPlace, hasLength(1));
          expect(vpn.replacements, isEmpty);
          expect(sentRules(), hasLength(2));
          await expectSaid(isNull);
          expect(asks.failures, isEmpty);
          expect(asks.count, 1);
        });

        test('is brought back with it where Windows takes the tunnel away '
            'meanwhile', () async {
          debugDefaultTargetPlatformOverride = TargetPlatform.windows;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          container
            ..invalidate(serviceResumeProvider)
            ..listen(standingConnectFailureProvider, (_, _) {});
          await connectWithout();
          vpn.inPlaceGate = Completer<void>();
          await bothCome(2);
          await until(() => vpn.inPlace.isNotEmpty);
          vpn
            ..inPlaceFailure = const RulesWouldBeLost()
            ..loseTunnel();
          await pumpEventQueue();
          vpn.inPlaceGate!.complete();
          await until(() => vpn.status.status == VpnStatus.connected);
          await pumpEventQueue();

          expect(sentRules(), hasLength(2));
          expect(asks.failures, isEmpty);
          expect(container.read(standingConnectFailureProvider), isNull);
        });

        test('leaves the session alone where the mended file breaks a list in '
            'force, until another file comes', () async {
          await connectWithout();
          final ran = [...sentRules()];

          await bothCome(2, broken: {'fr'});
          await givenUp();
          expect(sentRules(), ran);
          expect(vpn.replacements, isEmpty);
          expect(vpn.disconnects, 0);
          expect(asks.failures, isEmpty);
          expect(asks.count, 1);
          await expectSaid(isNull);

          await bothCome(3);
          await until(() => !owed());
          expect(vpn.inPlace, hasLength(2));
          await expectSaid(isNull);
        });

        test('is made for no file that is as bad as the one before it, however '
            'many come', () async {
          await connectWithout();
          final ran = [...sentRules()];

          for (final entries in [2, 3, 4]) {
            await bothCome(entries, broken: {'de'});
            await givenUp();
          }

          expect(sentRules(), ran);
          expect(vpn.replacements, isEmpty);
          expect(asks.count, 3);
          expect(asks.failures, isEmpty);
          await expectSaid(out);
        });

        test('leaves the session of an app opened anew alone where the mended '
            'file has a list in force no more', () async {
          await connectWithout();
          final ran = [...sentRules()];
          await relaunch();

          await db.delete(db.geoTags).go();
          await comes(2);
          await givenUp();

          expect(vpn.inPlace, isEmpty);
          expect(vpn.replacements, isEmpty);
          expect(sentRules(), ran);
        });

        test('takes a mended file up in an app opened anew', () async {
          await connectWithout();
          await relaunch();

          await bothCome(2);
          await until(() => !owed());

          expect(vpn.inPlace, hasLength(1));
          await expectSaid(isNull);
        });

        test('leaves the session on record where the app is closed in the '
            'middle', () async {
          await connectWithout();
          vpn.inPlaceGate = Completer<void>();
          await bothCome(2);
          await until(() => vpn.inPlace.isNotEmpty);
          await relaunch();

          final active = container.read(activeConnectionProvider);
          expect(active.handedOver, isNotNull);
          expect(await active.recordedSessionMark(), vpn.sessionMark);
          await until(() => !owed());
          expect(vpn.inPlace, hasLength(1));
          expect(vpn.replacements, isEmpty);
        });

        test('goes by the file its own address had, and not by one with the '
            'same contents at another', () async {
          const other = 'https://other.example.com/geoip.dat';
          vpn.marksSessions = true;
          vpn.brokenGeoLists.add(unread);
          await hold(1, url: other);
          final groupId = await db
              .into(db.ruleGroups)
              .insert(
                RuleGroupsCompanion.insert(
                  position: const Value(1),
                  geoipUrl: const Value(other),
                  enabled: const Value(false),
                ),
              );
          valueOf(
            await RuleRepository(db).addRule(
              groupId: groupId,
              kind: RuleKind.geoip,
              value: 'de',
              outcome: RuleOutcome.direct,
            ),
          );
          await expectOk(home.connect());
          vpn.leaveOutGeoLists({unread});
          await relaunch();

          await hold(2, url: other);
          container.read(geoPipelineProvider).downloads.finish(other);
          await pumpEventQueue();
          expect(owed(), isFalse);

          await comes(3);
          await until(() => vpn.inPlace.isNotEmpty);
          await until(() => !owed());
          await expectSaid(isNull);
        });

        group('of a provider', () {
          const first = 'https://one.example.com/geoip.dat';
          const second = 'https://two.example.com/geoip.dat';

          Future<void> deliver(String url, {String? site}) async => valueOf(
            await RuleRepository(db).replaceProviderGroup(
              (await db.select(db.providers).get()).first.id,
              RuleGroupContent(
                geoipUrl: url,
                rules: [
                  RuleSpec(
                    kind: RuleKind.geoip,
                    value: 'de',
                    outcome: RuleOutcome.direct,
                  ),
                  if (site != null)
                    RuleSpec(
                      kind: RuleKind.domain,
                      value: site,
                      outcome: RuleOutcome.direct,
                    ),
                ],
              ),
            ),
          );

          setUp(() async {
            vpn.marksSessions = true;
            await hold(5, url: first);
            await deliver(first);
            await expectOk(home.connect());
            // The start sweeps away files no rule reads, and a test holds one
            // before the rule that reads it. This sweep waits for the start's.
            await container
                .read(geoPipelineProvider)
                .pruneUnreferencedSources();
          });

          test('does not cost its rule where the list at its new address is '
              'broken', () async {
            final ran = [...sentRules()];
            vpn.brokenGeoLists.add(await hold(6, url: second));
            await deliver(second);
            await givenUp();

            expect(sentRules(), ran);
            expect(vpn.replacements, isEmpty);
            expect(vpn.inPlace, hasLength(1));
          });

          test('waits for the next connect where it is for the other engine, '
              'which may not read the lists', () async {
            final ran = [...sentRules()];
            vpn.assembledEngine = VpnEngine.mihomo;
            await deliver(first, site: 'one.example.org');
            await givenUp();
            expect(sentRules(), ran);
            expect(vpn.replacements, isEmpty);
            expect(vpn.disconnects, 0);

            await expectOk(home.reconnect());
            expect(sentRules(), contains('one.example.org'));
          });
        });

        test('tells once of a mended file the engine did not start with, and '
            'tries the next', () async {
          await connectWithout();
          vpn.inPlaceFailure = const SwitchFailed();
          await bothCome(2);
          await givenUp();
          expect(asks.failures, [isA<SwitchFailed>()]);

          vpn.inPlaceFailure = null;
          await bothCome(3);
          await until(() => !owed());
          expect(vpn.inPlace, hasLength(2));
          expect(asks.failures, hasLength(1));
        });

        test('leaves the session alone where the file that came has no list in '
            'force any more', () async {
          vpn.marksSessions = true;
          await blockFrance();
          await bothCome(1);
          await expectOk(home.connect());
          final ran = [...sentRules()];
          expect(ran, hasLength(2));

          await db.delete(db.geoTags).go();
          await comes(2);
          await givenUp();

          expect(vpn.inPlace, isEmpty);
          expect(vpn.replacements, isEmpty);
          expect(sentRules(), ran);
          expect(asks.failures, isEmpty);
        });

        test('leaves a proxy for its next start, which cannot be changed in '
            'place', () async {
          valueOf(
            await SettingsRepository(
              db,
            ).setConnectionMode(ConnectionMode.proxy),
          );
          await connectWithout();

          await bothCome(2);
          await givenUp();

          expect(vpn.replacements, isEmpty);
          expect(vpn.disconnects, 0);
          expect(owed(), isTrue);
          await expectSaid(isNull);
        });

        test('says of two lists only that the one still broken is, while the '
            'mended one waits with it', () async {
          vpn.marksSessions = true;
          await blockFrance();
          final both = await bothCome(1, broken: {'de', 'fr'});
          await expectOk(home.connect());
          vpn.leaveOutGeoLists(both);
          await expectSaid(out);

          await bothCome(2, broken: {'fr'});
          await givenUp();

          final read = await waits();
          expect(
            [
              for (final waiting in read.rules)
                if (read.ofRules({waiting.rule.id}) != null) waiting.rule.value,
            ],
            ['fr'],
          );
          expect(asks.count, 1);
        });

        test('gives way to one the person makes, which goes through', () async {
          await connectWithout();
          await bothCome(2, broken: {'fr'});
          await givenUp();

          valueOf(
            await RuleRepository(db).addRule(
              groupId: await RuleRepository(db).defaultGroupId(),
              kind: RuleKind.domain,
              value: 'example.org',
              outcome: RuleOutcome.reject,
            ),
          );
          await until(() => sentRules().contains('example.org'));
          // The rules go to the core before the start that sends them is over.
          await lastStart;

          expect(asks.keptRules, [true, false]);
          expect(sentRules(), hasLength(3));
        });

        test(
          'of a subscription goes through where no geo file changes with it, '
          'and else in place',
          () async {
            vpn.marksSessions = true;
            await bothCome(1);
            await expectOk(home.connect());
            Future<void> renew(String site) async {
              final provider = (await db.select(db.providers).get()).first.id;
              valueOf(
                await RuleRepository(db).replaceProviderGroup(
                  provider,
                  RuleGroupContent(
                    rules: [
                      RuleSpec(
                        kind: RuleKind.domain,
                        value: site,
                        outcome: RuleOutcome.direct,
                      ),
                    ],
                  ),
                ),
              );
              await until(() => sentRules().contains(site));
            }

            await renew('one.example.org');
            expect(vpn.replacements, hasLength(1));
            expect(vpn.inPlace, isEmpty);

            await bothCome(2);
            await renew('two.example.org');
            expect(vpn.replacements, hasLength(1));
            expect(vpn.inPlace, hasLength(1));
            expect(asks.keptRules, [true, true]);
          },
        );
      });

      for (final (value, outcome, warning) in [
        ('de', RuleOutcome.proxy, GeoWarning.sitesGoDirect),
        ('!de', RuleOutcome.proxy, GeoWarning.sitesGoDirect),
        ('de', RuleOutcome.direct, null),
      ]) {
        test(
          'and a session that sends the rest direct warns of ${outcome.name} '
          'rules on $value: ${warning != null}',
          () async {
            final rules = RuleRepository(db);
            valueOf(
              await rules.addRule(
                groupId: await rules.defaultGroupId(),
                kind: RuleKind.geoip,
                value: value,
                outcome: outcome,
              ),
            );
            valueOf(
              await SettingsRepository(db).setCatchAll(CatchAll.directAll),
            );

            await expectOk(home.connect());
            vpn.leaveOutGeoLists({unread});
            await pumpEventQueue();

            expect(container.read(sessionGeoWarningProvider)?.warning, warning);
          },
        );
      }
    });

    test('a change of server goes on without them where their folder does not '
        'open', () async {
      await home.addConfigs('vless://uuid@b.example.com:443#B');
      await expectOk(home.connect());
      await until(() => asks.count > 0);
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
