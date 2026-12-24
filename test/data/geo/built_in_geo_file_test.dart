// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/built_in_geo_renewal.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_fetcher.dart';
import 'package:glitch/data/geo/geo_file_owner.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/geo/geo_group_fetcher.dart';
import 'package:glitch/data/geo/geo_packing.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/geo/geo_reduction.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/data/geo/geo_transport.dart';
import 'package:glitch/data/geo/renewed_geo_file.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/pending_removal_sweeper.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/session_geo.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/features/settings/application/add_rule_flow.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:path/path.dart' as p;

import '../../support/fixtures.dart' show preferences;
import '../../support/geo_dat_fixtures.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';

/// Where the newer releases are published. Nothing in [published] answers no
/// request, and each one made is noted.
class _Upstream implements GeoTransport {
  final requested = <Uri>[];
  final published = <String, Uint8List>{};

  /// What is told of the digest in place of the true one. Null in it is no
  /// digest.
  final digests = <String, String?>{};

  /// What happens once the digest is told.
  Future<void> Function()? afterDigest;

  /// Holds a transfer until it completes.
  Future<void>? gate;

  /// The size every file is refused for, null for none.
  int? refusedBytes;

  final _asked = Completer<void>();

  /// Completes once a file, not a digest, is asked for.
  Future<void> get fileAsked => _asked.future;

  void publish(BuiltInGeoFile file, List<String> tags, {String? empty}) =>
      published[file.url] = datOf([
        for (final tag in tags)
          record(tag, entries: 3, addresses: file.kind == GeoTagKind.ip),
        if (empty != null) record(empty),
      ]);

  String digestOf(BuiltInGeoFile file) =>
      crypto.sha256.convert(published[file.url]!).toString();

  @override
  Future<GeoHttpResult> fetch(
    Uri url, {
    required UpdateOwner owner,
    required File destination,
    String? etag,
    String? lastModified,
    void Function(int received, int total)? onProgress,
    DownloadPermission? permission,
  }) async {
    if (permission != null && !await permission()) {
      return const GeoHttpFailed(TransportFailure.unreachable);
    }
    requested.add(url);
    if (!_asked.isCompleted) _asked.complete();
    onProgress?.call(1, 4);
    await gate;
    if (refusedBytes case final bytes?) return GeoHttpTooLarge(bytes);
    final body = published['$url'];
    if (body == null) {
      return const GeoHttpFailed(TransportFailure.unreachable);
    }
    await destination.writeAsBytes(body);
    return GeoHttpDownloaded(
      file: destination,
      bytes: body.length,
      sha256: crypto.sha256.convert(body).toString(),
    );
  }

  @override
  Future<String?> fetchDigest(
    Uri url, {
    required UpdateOwner owner,
    DownloadPermission? permission,
  }) async {
    if (permission != null && !await permission()) return null;
    requested.add(url);
    final file = '$url'.replaceFirst(RegExp(r'\.sha256sum$'), '');
    final body = published[file];
    final digest =
        digests.containsKey(file)
            ? digests[file]
            : body == null
            ? null
            : crypto.sha256.convert(body).toString();
    await afterDigest?.call();
    return digest;
  }

  @override
  void broughtNoFile(Uri url) {}

  @override
  void close() {}
}

/// Lets something happen between the reading of a row and that of its file.
class _InterruptedRepository extends GeoRepository {
  _InterruptedRepository(super.db);

  Future<void> Function()? afterRead;

  @override
  Future<({GeoSource source, Set<String> held, Set<String> waiting})?>
  heldVersion(
    String url,
    Set<String> wanted, {
    required GeoTagKind kind,
  }) async {
    final read = await super.heldVersion(url, wanted, kind: kind);
    final interrupt = afterRead;
    afterRead = null;
    await interrupt?.call();
    return read;
  }
}

Future<ByteData> _readAsset(String asset) async =>
    ByteData.sublistView(await File(asset).readAsBytes());

const _ads = adsGeositeTag;

/// A category that no release of v2fly's has.
const _onlyNewer = 'glitch-only-newer';

void main() {
  late AppDatabase db;
  late RuleRepository rules;
  late GeoRepository geo;
  late Directory cache;
  late Directory support;
  late _Upstream network;
  late DateTime now;
  late Future<ByteData> Function(String asset) loadAsset;
  late List<String> loaded;
  late bool killSwitchEngaged;
  late bool wifiGone;
  late GeoPipeline pipeline;
  late GeoGroupFetcher fetcher;

  GeoPipeline openPipeline({
    GeoFileOwner owner = GeoFileOwner.interface,
    GeoRepository? repository,
    Future<Directory> Function()? cacheDirectory,
  }) {
    final folder = cacheDirectory ?? () async => cache;
    final blobs = GeoBlobStore(folder);
    return GeoPipeline(
      fetcher: GeoFetcher(
        transport: network,
        blobStore: blobs,
        repository: geo,
        now: () => now,
      ),
      blobStore: blobs,
      repository: repository ?? geo,
      rules: rules,
      cacheDirectory: folder,
      supportDirectory: () async => support,
      owner: owner,
      loadAsset: (asset) {
        loaded.add(asset);
        return loadAsset(asset);
      },
    );
  }

  /// The interface as it is after a start of the app.
  void startApp() {
    pipeline = openPipeline();
    fetcher = GeoGroupFetcher(
      pipeline: pipeline,
      rules: rules,
      geo: geo,
      nowUtc: () => now,
      renewal: BuiltInGeoRenewal(
        transport: network,
        repository: geo,
        rules: rules,
        downloads: pipeline.downloads,
        supportDirectory: () async => support,
        nowUtc: () => now,
        backgroundAllowed: () async => !wifiGone,
        windowsAutomaticTrafficAllowed: () => !killSwitchEngaged,
      ),
    );
  }

  setUp(() async {
    db = AppDatabase.inMemory();
    rules = RuleRepository(db);
    geo = GeoRepository(db);
    cache = await Directory.systemTemp.createTemp('built_in_geo_cache_');
    support = await Directory.systemTemp.createTemp('built_in_geo_support_');
    network = _Upstream();
    now = DateTime.utc(2026, 12, 24);
    loadAsset = _readAsset;
    loaded = [];
    killSwitchEngaged = false;
    wifiGone = false;
    startApp();
  });

  tearDown(() async {
    await fetcher.idle;
    await db.close();
    await cache.delete(recursive: true);
    await support.delete(recursive: true);
  });

  Future<void> addRule(
    RuleKind kind,
    String value, {
    RuleOutcome outcome = RuleOutcome.reject,
  }) async => valueOf(
    await rules.addRule(
      groupId: await rules.defaultGroupId(),
      kind: kind,
      value: value,
      outcome: outcome,
    ),
  );

  Future<void> block(String category) => addRule(RuleKind.geosite, category);

  Future<int> addProvider(RuleGroupContent content) async {
    final id = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Example',
            kind: ProviderKind.subscription,
          ),
        );
    valueOf(await rules.replaceProviderGroup(id, content));
    return id;
  }

  Future<SessionGeo> connect({
    int providerId = 1,
    GeoPipeline? through,
  }) async => prepareSessionGeo(
    pipeline: () => through ?? pipeline,
    groups: await rules.loadGroups(),
    scope: ProviderServers(providerId),
  );

  /// The values of the geo rules [session] runs, as they were written.
  Future<Set<String>> valuesRunning(SessionGeo session) async {
    final running = {
      for (final entry in session.resolve())
        for (final rule in entry.rules) rule.id,
    };
    return {
      for (final entry in await rules.loadGroups())
        for (final rule in entry.rules)
          if (running.contains(rule.id)) rule.value,
    };
  }

  Future<bool?> markOf(String value) async =>
      (await rules.loadGroups())
          .expand((entry) => entry.rules)
          .singleWhere((rule) => rule.value == value)
          .geoTagPresent;

  Future<void> tick() async {
    fetcher.scheduleUserGroups();
    await fetcher.idle;
  }

  Future<void> press() => fetcher.refresh(
    builtInGeosite.url,
    GeoTagKind.site,
    owner: const UserOwner(),
  );

  Future<GeoSource?> row() => geo.sourceByUrl(builtInGeosite.url);

  List<String> renewedFiles() =>
      renewedGeoFolder(support).existsSync()
          ? [
            for (final entry in renewedGeoFolder(support).listSync())
              p.basename(entry.path),
          ]
          : const [];

  /// Has a newer release of the sites with [tags] fetched.
  Future<File> fetchNewer(List<String> tags) async {
    network.publish(builtInGeosite, tags);
    await press();
    expect((await row())!.sha256, network.digestOf(builtInGeosite));
    network.requested.clear();
    return renewedGeoFile(
      support,
      builtInGeosite,
      network.digestOf(builtInGeosite),
    );
  }

  String carriedNamespace() => geoNamespaceOf(builtInGeosite.sha256);

  group('the files that ship', () {
    for (final (file, offered) in [
      (builtInGeoip, {'ru', 'cn', 'private'}),
      (builtInGeosite, {_ads, 'category-ru', 'cn'}),
    ]) {
      test('${file.asset} is the release it names, with the categories listed '
          'of it', () async {
        final unpacked = File(p.join(cache.path, 'unpacked.dat'));
        await unpackGeoFile(
          await _readAsset(file.asset),
          unpacked,
          bytes: file.bytes,
        );
        final content = await unpacked.readAsBytes();

        expect(crypto.sha256.convert(content).toString(), file.sha256);
        expect(await listGeoFile(unpacked, file.kind), isNotEmpty);
        expect({
          for (final record in recordsOf(content))
            if (record.entries > 0) record.tag.toLowerCase(),
        }, file.codes);
        expect(file.codes, containsAll(offered));
      });
    }
  });

  group('a packed file', () {
    late File source;
    late File packed;
    late File destination;
    final content = datOf([record('ru', entries: 20000)]);

    setUp(() async {
      source = File(p.join(cache.path, 'source'))..writeAsBytesSync(content);
      packed = File(p.join(cache.path, 'packed'));
      destination = File(p.join(cache.path, 'destination'));
      await packGeoFile(source, packed);
    });

    Future<void> unpack(Uint8List bytes) => unpackGeoFile(
      ByteData.sublistView(bytes),
      destination,
      bytes: content.length,
    );

    test('comes back as it was', () async {
      await unpack(await packed.readAsBytes());

      expect(await destination.readAsBytes(), content);
    });

    test('with another checksum is refused', () async {
      final bytes = await packed.readAsBytes();
      // The checksum stands before the last four bytes, which are the length.
      bytes[bytes.length - 5] ^= 0xFF;

      await expectLater(unpack(bytes), throwsFormatException);
    });

    test('cut short is refused', () async {
      final bytes = await packed.readAsBytes();

      for (final length in [0, bytes.length ~/ 2, bytes.length * 9 ~/ 10]) {
        await expectLater(
          unpack(Uint8List.sublistView(bytes, 0, length)),
          throwsFormatException,
          reason: '$length of ${bytes.length}',
        );
      }
    });
  });

  group('the release that serves', () {
    for (final (carried, renewed, newer, serves) in [
      ({'a', 'b'}, {'a', 'b'}, true, true),
      ({'a', 'b'}, {'a', 'b'}, false, false),
      // One lacks a category that is asked for.
      ({'a', 'b'}, {'a'}, true, false),
      ({'a', 'b'}, {'a'}, false, false),
      ({'a'}, {'a', 'b'}, true, true),
      ({'a'}, {'a', 'b'}, false, true),
      // Neither has both.
      ({'a'}, {'b'}, true, true),
      ({'a'}, {'b'}, false, false),
      (<String>{}, <String>{}, true, true),
    ]) {
      test('of the carried $carried and the fetched $renewed, '
          '${newer ? 'newer' : 'older'}, is the '
          '${serves ? 'fetched' : 'carried'} one', () {
        expect(
          renewedServes(
            carried: carried,
            renewed: renewed,
            renewedIsNewer: newer,
          ),
          serves,
        );
      });
    }
  });

  test('the carried files have every category the app itself writes', () async {
    final written = [
      (RuleKind.geosite, _ads),
      for (final code in countryChoices('de'))
        ...rulesOfEntry(StandardEntryKind.country, code, RuleKind.app),
    ];
    for (final (file, kind) in [
      (builtInGeoip, RuleKind.geoip),
      (builtInGeosite, RuleKind.geosite),
    ]) {
      expect(
        file.codes,
        containsAll([
          for (final (writtenKind, value) in written)
            if (writtenKind == kind) value,
        ]),
      );
    }
  });

  group('a first connect with nothing fetched and no network', () {
    test('runs Ads and trackers', () async {
      await block(_ads);

      final session = await connect();

      expect(await valuesRunning(session), {_ads});
      expect(session.assets!.hasGeoip, isFalse);
      expect(session.failure, isNull);
      expect(network.requested, isEmpty);
      expect(await row(), isNull);
    });

    for (final engine in VpnEngine.values) {
      test('hands $engine every rule of every country', () async {
        final written = <String>{};
        for (final code in countryChoices('de')) {
          for (final (kind, value) in rulesOfEntry(
            StandardEntryKind.country,
            code,
            RuleKind.app,
          )) {
            await addRule(kind, value, outcome: RuleOutcome.direct);
            written.add('${kind.name}:$value');
          }
        }

        final session = await connect();
        const scope = ProviderServers(1);
        final assembled = const RoutingRulesService().assemble(
          engine: engine,
          platform: RoutingPlatform.android,
          plan: planRouting(
            groups: session.resolve(),
            scope: scope,
            depth: RoutingDepth.standard,
            preferences: preferences(),
            engine: engine,
          ),
          scope: scope,
          preferences: preferences(),
          geoRuleIdsWithoutFile: session.ruleIdsWithoutFile,
        );

        expect(session.failure, isNull);
        expect(assembled.ruleSupport.map((rule) => rule.support).toSet(), {
          RuleSupportState.supported,
        });
        expect({
          for (final matcher in assembled.routing!.tiers.single.direct)
            matcher.replaceFirst(RegExp('(?<=:)g[0-9a-f]+_'), ''),
        }, written);
      });
    }

    test('runs the rules of a provider that names no file', () async {
      final id = await addProvider(
        const RuleGroupContent(
          rules: [
            RuleSpec(
              kind: RuleKind.geosite,
              value: 'category-ru',
              outcome: RuleOutcome.direct,
            ),
          ],
        ),
      );

      expect(await valuesRunning(await connect(providerId: id)), {
        'category-ru',
      });
    });
  });

  test('a provider\'s own file that is missing is not stood in for', () async {
    final id = await addProvider(
      const RuleGroupContent(
        geositeUrl: 'https://panel.example.com/geosite.dat',
        rules: [
          RuleSpec(
            kind: RuleKind.geosite,
            value: 'category-ru',
            outcome: RuleOutcome.proxy,
          ),
        ],
      ),
    );

    expect(await valuesRunning(await connect(providerId: id)), isEmpty);
    expect(loaded, isEmpty);
  });

  test('the file of addresses named for the sites too does not stand in for '
      'the one of the sites', () async {
    final id = await addProvider(
      RuleGroupContent(
        geositeUrl: builtInGeoip.url,
        rules: const [
          RuleSpec(
            kind: RuleKind.geosite,
            value: 'ru',
            outcome: RuleOutcome.direct,
          ),
        ],
      ),
    );
    await block(_ads);

    final session = await connect(providerId: id);

    expect(session.failure, isA<GeoSliceUnsound>());
    expect(await valuesRunning(session), {_ads});
    final records = {
      for (final record in recordsOf(
        await File(
          p.join(session.assets!.directory, 'geosite.dat'),
        ).readAsBytes(),
      ))
        record.tag.toLowerCase(),
    };
    expect(records, {'cn', '${carriedNamespace()}$_ads'});
  });

  test('a typed address that does not answer is not stood in for', () async {
    valueOf(
      await rules.setUserGeoUrls(
        geoipUrl: null,
        geositeUrl: 'https://files.example.com/geosite.dat',
      ),
    );
    await block(_ads);
    expect((await connect()).assets, isNull);
    expect(loaded, isEmpty);

    valueOf(await rules.setUserGeoUrls(geoipUrl: null, geositeUrl: null));
    expect(await valuesRunning(await connect()), {_ads});
  });

  group('the folder of a session', () {
    setUp(() async {
      await block(_ads);
      await connect();
      loaded.clear();
    });

    test('serves the next connect without unpacking', () async {
      expect((await connect()).assets!.reused, isTrue);
      expect(loaded, isEmpty);
    });

    test('that the system cleared is made again', () async {
      await Directory(p.join(cache.path, 'geo')).delete(recursive: true);

      expect(await valuesRunning(await connect()), {_ads});
    });

    test('is another for a rule added since, and holds no unpacked '
        'file', () async {
      await block('category-ru');

      final session = await connect();

      expect(await valuesRunning(session), {_ads, 'category-ru'});
      expect(
        [
          for (final entry in Directory(session.assets!.directory).listSync())
            p.basename(entry.path),
        ],
        ['geosite.dat'],
      );
    });
  });

  group('where a release cannot be read', () {
    Future<ByteData> damaged(String asset) async => ByteData(16);

    test('a damaged carried file of one kind is told of, and the other kind '
        'runs', () async {
      await block(_ads);
      await addRule(RuleKind.geoip, 'ru');
      loadAsset =
          (asset) =>
              asset == builtInGeoip.asset ? damaged(asset) : _readAsset(asset);

      final session = await connect();

      expect(await valuesRunning(session), {_ads});
      expect(session.warningUnder(CatchAll.proxyAll), GeoWarning.filesDamaged);
    });

    test('a damaged carried file gives way to the fetched one, though older '
        'and without a category', () async {
      await block(_ads);
      await fetchNewer([_ads]);
      await block('category-ru');
      loadAsset = damaged;

      final session = await connect();

      expect(await valuesRunning(session), {_ads});
      expect(session.failure, isNull);
    });

    for (final (state, spoil) in [
      ('gone', (File file) => file.deleteSync()),
      ('damaged', (File file) => file.writeAsBytesSync(List.filled(64, 7))),
    ]) {
      test('a fetched one that is $state gives way to the carried one, and a '
          'rule that only it had is marked', () async {
        final file = await fetchNewer([_ads, _onlyNewer]);
        await block(_ads);
        await block(_onlyNewer);
        expect(await markOf(_onlyNewer), isTrue);
        spoil(file);

        expect(await valuesRunning(await connect()), {_ads});

        expect((await row())!.sha256, isNull);
        expect(await markOf(_onlyNewer), isFalse);
        expect(await markOf(_ads), isTrue);
      });

      test('a start from the tile passes over a fetched one that is $state and '
          'writes nothing of it', () async {
        final file = await fetchNewer([_ads]);
        await block(_ads);
        spoil(file);
        final before = await row();

        final tile = openPipeline(owner: GeoFileOwner.systemStart);
        expect(await valuesRunning(await connect(through: tile)), {_ads});

        expect(await row(), before);
      });
    }

    for (final (cause, error, warning) in [
      (
        'a full disk',
        FileSystemException(
          'full',
          'geo',
          OSError('', Platform.isWindows ? 112 : 28),
        ),
        GeoWarning.notEnoughStorage,
      ),
      (
        'a folder that something is in the way of',
        const FileSystemException('exists', 'geo'),
        GeoWarning.preparationFailed,
      ),
    ]) {
      test('$cause is told as what it is', () async {
        await block(_ads);

        final session = await connect(
          through: openPipeline(cacheDirectory: () async => throw error),
        );

        expect(session.warningUnder(CatchAll.proxyAll), warning);
      });
    }
  });

  group('a fetched release', () {
    test(
      'a refused carried copy stays out until another release serves',
      () async {
        await block(_ads);
        final assets = (await connect()).assets!;
        await assets.onRefused!((
          kind: GeoTagKind.site,
          namespace: carriedNamespace(),
        ));
        startApp();
        expect(await valuesRunning(await connect()), isEmpty);
        expect(await markOf(_ads), isFalse);
        await fetchNewer([_ads]);
        expect(await valuesRunning(await connect()), {_ads});
        expect(await markOf(_ads), isTrue);
      },
    );

    for (final owner in GeoFileOwner.values) {
      test(
        'a renewal refused by $owner gives way to the carried file across starts',
        () async {
          await block(_ads);
          await fetchNewer([_ads]);
          final assets =
              (await connect(through: openPipeline(owner: owner))).assets!;
          final name = assets.geositeFiles.single.namespace;
          expect(name, isNot(carriedNamespace()));
          await assets.onRefused!((kind: GeoTagKind.site, namespace: name));
          startApp();
          await press();
          final next = await connect();
          expect(await valuesRunning(next), {_ads});
          expect(
            next.assets!.geositeFiles.single.namespace,
            carriedNamespace(),
          );
          expect(network.requested, [builtInGeosite.publishedDigest]);
          await fetchNewer([_ads, _onlyNewer]);
          expect(
            (await connect()).assets!.geositeFiles.single.namespace,
            isNot(carriedNamespace()),
          );
        },
      );
    }

    test('serves from the next connect, whole, with the marks of what it '
        'has', () async {
      await block(_ads);
      await block(_onlyNewer);
      expect(await markOf(_onlyNewer), isFalse);

      await fetchNewer([_ads, _onlyNewer]);

      expect(await markOf(_onlyNewer), isTrue);
      expect(await valuesRunning(await connect()), {_ads, _onlyNewer});
      expect(loaded, isEmpty);
    });

    test('that dropped a category nothing read then gives way to the carried '
        'one when a rule comes to read it', () async {
      await block(_ads);
      await fetchNewer([_ads]);
      expect(
        (await connect()).assets!.geositeFiles.single.namespace,
        isNot(carriedNamespace()),
      );

      await block('category-ru');

      expect(await markOf('category-ru'), isTrue);
      final session = await connect();
      expect(await valuesRunning(session), {_ads, 'category-ru'});
      // One release speaks for every rule, never a part of each.
      expect(session.assets!.geositeFiles.single.namespace, carriedNamespace());
    });

    test('last known to be the latest before the carried one came out gives '
        'way to it', () async {
      await block(_ads);
      now = builtInGeosite.released.subtract(const Duration(days: 1));
      await fetchNewer([_ads]);

      final session = await connect();

      expect(session.assets!.geositeFiles.single.namespace, carriedNamespace());
    });

    test('stays when the cache is cleared and when nothing reads it', () async {
      final file = await fetchNewer([_ads]);
      await cache.delete(recursive: true);
      await cache.create();

      await pipeline.pruneUnreferencedSources();

      expect(await file.exists(), isTrue);
      expect((await row())!.sha256, isNotNull);
    });

    test('replaced between its row and its file is read again', () async {
      await block(_ads);
      await fetchNewer([_ads]);
      final repository = _InterruptedRepository(db)
        ..afterRead = () => fetchNewer([_ads, _onlyNewer]);

      final session = await connect(
        through: openPipeline(
          owner: GeoFileOwner.systemStart,
          repository: repository,
        ),
      );

      expect(await valuesRunning(session), {_ads});
      expect(
        session.assets!.geositeFiles.single.namespace,
        geoNamespaceOf(network.digestOf(builtInGeosite)),
      );
    });
  });

  test('a start of the app judges the rules by the files it carries '
      'now', () async {
    await block(_ads);
    await db
        .update(db.rules)
        .write(const RulesCompanion(geoTagPresent: Value(false)));

    makeContainer(
      db,
      overrides: [
        // One that sweeps nothing, so no delete outlives the test.
        geoPipelineProvider.overrideWithValue(
          openPipeline(owner: GeoFileOwner.systemStart),
        ),
      ],
    ).read(geoSourceSweeperProvider);
    await pumpEventQueue();

    expect(await markOf(_ads), isTrue);
  });

  group('a look for a newer release', () {
    setUp(() => block(_ads));

    test('is made on a tick for a file a rule reads and no other, and says '
        'nothing', () async {
      network.publish(builtInGeosite, [_ads]);
      final changes = <String>[];
      final watching = pipeline.downloads.changes.listen((url) {
        if (pipeline.downloads.of(url).coming) changes.add(url);
      });
      addTearDown(watching.cancel);

      await tick();

      expect(network.requested, [
        builtInGeosite.publishedDigest,
        Uri.parse(builtInGeosite.url),
      ]);
      expect((await row())!.sha256, network.digestOf(builtInGeosite));
      expect(changes, isEmpty);
    });

    test('is not made where nothing reads the file', () async {
      valueOf(await rules.setGroupEnabled(await rules.defaultGroupId(), false));

      await tick();

      expect(network.requested, isEmpty);
    });

    test('is due again after the interval of its file, over a start of the '
        'app', () async {
      network.publish(builtInGeosite, [_ads]);
      await tick();
      network.requested.clear();

      now = now.add(builtInGeosite.renewEvery - const Duration(minutes: 1));
      startApp();
      await tick();
      expect(network.requested, isEmpty);

      now = now.add(const Duration(minutes: 1));
      await tick();
      expect(network.requested, [builtInGeosite.publishedDigest]);
      expect((await row())!.fetchedAt!.isAtSameMomentAs(now), isTrue);
    });

    test('that finds the carried release downloads nothing', () async {
      network.digests[builtInGeosite.url] = builtInGeosite.sha256;

      await tick();

      expect(network.requested, [builtInGeosite.publishedDigest]);
      expect((await row())!.sha256, isNull);
      expect((await row())!.fetchedAt, isNull);
    });

    test('that comes to nothing is not told, and is made again in a day, over '
        'a start of the app', () async {
      await tick();
      expect(pipeline.downloads.of(builtInGeosite.url).failure, isNull);
      expect(network.requested, hasLength(1));

      now = now.add(const Duration(hours: 23));
      startApp();
      await tick();
      expect(network.requested, hasLength(1));

      now = now.add(const Duration(hours: 1));
      await tick();
      expect(network.requested, hasLength(2));
    });

    test('is written down before the first request, so one that was cut off is '
        'not made again at the next start', () async {
      DateTime? written;
      network.afterDigest = () async => written = (await row())!.nextTryAt;

      await tick();

      expect(
        written!.isAtSameMomentAs(now.add(geoRenewalRetryInterval)),
        isTrue,
      );
    });

    test('is due where a clock that was wrong put the next one years '
        'ahead', () async {
      final right = now;
      now = DateTime.utc(2031);
      await tick();
      network.requested.clear();

      now = right;
      await tick();

      expect(network.requested, [builtInGeosite.publishedDigest]);
    });

    test('leaves the release it finds where that lacks a category a rule '
        'reads, and does not look again for the interval', () async {
      await fetchNewer([_ads, _onlyNewer]);
      await block(_onlyNewer);
      final before = (await row())!.sha256;
      network.publish(builtInGeosite, [_ads]);

      await press();

      expect((await row())!.sha256, before);
      expect(renewedFiles(), hasLength(1));
      expect(pipeline.downloads.of(builtInGeosite.url).failure, isNull);
      expect(await valuesRunning(await connect()), {_ads, _onlyNewer});
      network.requested.clear();
      now = now.add(builtInGeosite.renewEvery - const Duration(minutes: 1));
      await tick();
      expect(network.requested, isEmpty);
    });

    test('leaves a release that has a category a rule reads empty', () async {
      network.publish(builtInGeosite, ['cn'], empty: _ads);

      await tick();

      expect((await row())!.sha256, isNull);
      expect(renewedFiles(), isEmpty);
      expect(await valuesRunning(await connect()), {_ads});
    });

    test('judges what it found by the rules there are by then', () async {
      final transfer = Completer<void>();
      network
        ..publish(builtInGeosite, [_ads])
        ..gate = transfer.future;
      fetcher.scheduleUserGroups();
      await network.fileAsked;
      await block('category-ru');

      // A connect waits for none of it.
      expect(await valuesRunning(await connect()), {_ads, 'category-ru'});

      transfer.complete();
      await fetcher.idle;
      expect((await row())!.sha256, isNull);
      expect(await valuesRunning(await connect()), {_ads, 'category-ru'});
    });

    for (final (name, digest) in [
      ('another digest', 'a' * 64),
      ('no digest', null),
    ]) {
      test('does not take a file with $name', () async {
        network
          ..publish(builtInGeosite, [_ads])
          ..digests[builtInGeosite.url] = digest;

        await tick();

        expect((await row())!.sha256, isNull);
        expect(renewedFiles(), isEmpty);
      });
    }

    test('that finds too large a file leaves the one that serves as it '
        'is', () async {
      await fetchNewer([_ads]);
      final before = await row();
      now = now.add(const Duration(days: 30));
      network
        ..publish(builtInGeosite, [_ads, 'cn'])
        ..refusedBytes = maximumGeoBytes + 1;

      await tick();

      expect((await row())!.sha256, before!.sha256);
      expect((await row())!.refusedTooLarge, isFalse);
      expect(pipeline.downloads.of(builtInGeosite.url).failure, isNull);
    });

    test('deletes the release before, and what one that was cut off left '
        'behind', () async {
      final first = await fetchNewer([_ads]);
      final second = await fetchNewer([_ads, 'cn']);
      expect(await first.exists(), isFalse);
      final prefix = renewedGeoFilePrefix(builtInGeosite);
      for (final name in ['$prefix${'b' * 64}.packed', '${prefix}1-0.tmp']) {
        File(p.join(renewedGeoFolder(support).path, name)).createSync();
      }

      startApp();
      await tick();

      expect(renewedFiles(), [p.basename(second.path)]);
      expect(network.requested, isEmpty);
    });

    for (final (cause, lose) in [
      ('the Kill switch lets nothing out', () => killSwitchEngaged = true),
      ('Wi-Fi is gone', () => wifiGone = true),
    ]) {
      test('makes no request once $cause', () async {
        lose();

        await tick();

        expect(network.requested, isEmpty);
        expect(await row(), isNull);
      });

      test('does not ask for the file once $cause after the digest', () async {
        network
          ..publish(builtInGeosite, [_ads])
          ..afterDigest = () async => lose();

        await tick();

        expect(network.requested, [builtInGeosite.publishedDigest]);
      });
    }

    test('does not ask for the file once no rule reads it, and does for a '
        'person', () async {
      network
        ..publish(builtInGeosite, [_ads])
        ..afterDigest = () async {
          valueOf(
            await rules.setGroupEnabled(await rules.defaultGroupId(), false),
          );
        };

      await tick();
      expect(network.requested, [builtInGeosite.publishedDigest]);

      await press();
      expect((await row())!.sha256, network.digestOf(builtInGeosite));
    });

    group('asked for by a person', () {
      test('is made at once, whenever the last one was', () async {
        await tick();
        network
          ..requested.clear()
          ..publish(builtInGeosite, [_ads]);

        await press();

        expect((await row())!.sha256, network.digestOf(builtInGeosite));
      });

      test('says why it came to nothing', () async {
        await press();

        expect(
          pipeline.downloads.of(builtInGeosite.url).failure,
          isA<GeoRefreshUnreachable>(),
        );
      });

      test('shows the one already on its way, and does not make '
          'another', () async {
        final transfer = Completer<void>();
        network
          ..publish(builtInGeosite, [_ads])
          ..digests[builtInGeosite.url] = 'a' * 64
          ..gate = transfer.future;
        fetcher.scheduleUserGroups();
        await network.fileAsked;
        final downloads = pipeline.downloads;
        expect(downloads.of(builtInGeosite.url).coming, isFalse);

        final pressed = press();
        await pumpEventQueue();
        expect(downloads.of(builtInGeosite.url).transfer, isNotNull);
        transfer.complete();
        await pressed;

        expect(downloads.of(builtInGeosite.url).coming, isFalse);
        expect(
          downloads.of(builtInGeosite.url).failure,
          isA<GeoRefreshPipelineFailed>(),
        );
        expect(network.requested, hasLength(2));
      });

      test('does not wait for Wi-Fi', () async {
        wifiGone = true;
        network.publish(builtInGeosite, [_ads]);

        await press();

        expect((await row())!.sha256, isNotNull);
      });
    });
  });

  group('the interface and a start from the tile', () {
    late GeoPipeline tile;

    setUp(() async {
      await block(_ads);
      tile = openPipeline(owner: GeoFileOwner.systemStart);
    });

    test('prepare the same rules at once, each in a folder of its '
        'own', () async {
      final sessions = await Future.wait([connect(), connect(through: tile)]);

      expect({
        for (final session in sessions) session.assets!.directory,
      }, hasLength(2));
      for (final session in sessions) {
        expect(await valuesRunning(session), {_ads});
      }
    });

    test('never sweep the folder the other is about to use', () async {
      final taken = (await connect(through: tile)).assets!.directory;

      await pipeline.pruneStale();
      expect(await File(p.join(taken, 'geosite.dat')).exists(), isTrue);

      await tile.pruneStale();
      expect(await Directory(taken).exists(), isFalse);
    });

    test('the tile leaves the fetched files and their rows', () async {
      const url = 'https://files.example.com/geosite.dat';
      valueOf(await geo.ensureSource(url));

      await tile.pruneUnreferencedSources();

      expect(await geo.sourceByUrl(url), isNotNull);
    });
  });
}
