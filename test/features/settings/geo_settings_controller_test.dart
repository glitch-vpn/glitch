// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/settings/application/geo_settings_controller.dart';

import '../../support/provider_container.dart';
import '../../support/results.dart';

/// A pipeline whose refresh returns a scripted outcome and, on the way, runs
/// [onRefresh] — handed the progress callback so a test can drive it — so it can
/// stand in the fetch and the bytes the real one would report and record. Its
/// transfer channel behaves as the real one: the current transfer on listening,
/// each change after, and null once the refresh ends; [publish] stands in a
/// refresh another caller runs.
class _FakePipeline implements GeoPipeline {
  _FakePipeline(this.result, {this.onRefresh, this.gate});

  final Result<GeoFetchResult, GeoStoringFailure> result;
  final Future<void> Function(
    String url,
    void Function(int received, int total) onProgress,
  )?
  onRefresh;
  final Future<void>? gate;
  int calls = 0;
  final asked = <String>[];
  final owners = <UpdateOwner>[];

  @override
  Future<String?> namespaceServed(GeoFileTags file, GeoTagKind kind) =>
      throw UnimplementedError();

  @override
  final GeoDownloads downloads = GeoDownloads();

  void publish(String url, GeoTransfer? transfer) =>
      transfer == null
          ? downloads.finish(url)
          : downloads.progress(url, transfer);

  /// [publish], then lets the listeners it reaches run.
  Future<void> publishAndSettle(String url, GeoTransfer? transfer) async {
    publish(url, transfer);
    await Future<void>.delayed(Duration.zero);
  }

  @override
  Future<Result<GeoFetchResult, GeoStoringFailure>> refreshSource(
    String url,
    GeoTagKind kind, {
    required UpdateOwner owner,
    DownloadPermission? mayBegin,
  }) async {
    calls++;
    asked.add(url);
    owners.add(owner);
    publish(url, const GeoTransfer(received: 0));
    try {
      if (gate != null) await gate;
      if (onRefresh != null) {
        await onRefresh!(
          url,
          (received, total) => publish(
            url,
            GeoTransfer(received: received, total: total < 0 ? null : total),
          ),
        );
      }
      return result;
    } finally {
      downloads.finish(
        url,
        failure: switch (geoRefreshOutcome(result)) {
          Err(:final failure) => failure,
          Ok() => null,
        },
      );
    }
  }

  @override
  Future<Result<GeoAssets, GeoPipelineFailure>> buildAssets({
    List<GeoFileTags> geoipFiles = const [],
    List<GeoFileTags> geositeFiles = const [],
  }) => throw UnimplementedError();

  @override
  Future<void> pruneStale({String? keep, bool Function()? stillCurrent}) =>
      throw UnimplementedError();

  @override
  Future<GeoSource?> heldSource(String url) => throw UnimplementedError();

  @override
  Future<GeoHold> settleHeld(
    String url,
    GeoTagKind kind, {
    required List<RuleGroupWithRules> groups,
  }) => throw UnimplementedError();

  @override
  Future<void> pruneUnreferencedSources() async {}
}

/// [time]'s day as the card writes it, in UTC.
String _dayOf(DateTime time) =>
    '${'${time.day}'.padLeft(2, '0')}.${'${time.month}'.padLeft(2, '0')}.${time.year}';

void main() {
  late AppDatabase db;
  late GeoRepository geo;

  setUp(() {
    db = AppDatabase.inMemory();
    geo = GeoRepository(db);
  });

  tearDown(() => db.close());

  Future<void> recordFetch(String url, DateTime at) async {
    final source = valueOf(await geo.ensureSource(url));
    await geo.recordFetch(source.id, sha256: 'sha', bytes: 1, at: at);
  }

  test('a group that names no address has the file the app carries, dated by '
      'the day of its release wherever it is read', () async {
    final container = makeContainer(db);

    final state = await container.read(
      geoSettingsControllerProvider(
        groupId: 1,
        geoipUrl: null,
        geositeUrl: null,
      ).future,
    );

    expect(state.geoip.url, builtInGeoip.url);
    expect(state.geoip.fetchedAt, builtInGeoip.released);
    expect(state.geoip.bytes, builtInGeoip.bytes);
    expect(state.geoip.download.coming, isFalse);
    expect(state.geoip.dateText, _dayOf(builtInGeoip.released));
    expect(state.geosite.dateText, _dayOf(builtInGeosite.released));
  });

  test('a newer release fetched has the day of its download, and one older '
      'than the app carries is not dated', () async {
    final DateTime(:year, :month, :day) = builtInGeoip.released;
    final fetched = DateTime.utc(year, month, day + 1, 12);
    await recordFetch(builtInGeoip.url, fetched);
    await recordFetch(builtInGeosite.url, DateTime.utc(2026, 2));

    final state = await makeContainer(db).read(
      geoSettingsControllerProvider(
        groupId: 1,
        geoipUrl: null,
        geositeUrl: null,
      ).future,
    );

    expect(state.geoip.dateText, _dayOf(fetched));
    expect(state.geosite.dateText, _dayOf(builtInGeosite.released));
  });

  test('a source cut down to nothing reports the size of the file at its '
      'address', () async {
    const url = 'https://example.com/geoip.dat';
    final source = valueOf(await geo.ensureSource(url));
    await geo.recordFetch(
      source.id,
      sha256: 'sha',
      bytes: 0,
      upstreamSha256: 'served',
      upstreamBytes: 5000,
      at: DateTime.utc(2026),
    );

    final state = await makeContainer(db).read(
      geoSettingsControllerProvider(
        groupId: 1,
        geoipUrl: url,
        geositeUrl: null,
      ).future,
    );

    expect(state.geoip.bytes, 5000);
  });

  test(
    'an address whose download was no geo list reports no time of fetch',
    () async {
      const url = 'https://example.com/geoip.dat';
      final source = valueOf(await geo.ensureSource(url));
      await geo.markAttempted(source.id, at: DateTime.utc(2026, 8, 2));

      final state = await makeContainer(db).read(
        geoSettingsControllerProvider(
          groupId: 1,
          geoipUrl: url,
          geositeUrl: null,
        ).future,
      );

      expect(state.geoip.fetchedAt, isNull);
    },
  );

  test('a held file reports the time it was fetched, not a later failed '
      'attempt', () async {
    const url = 'https://example.com/geoip.dat';
    final held = DateTime.utc(2026, 8, 2, 14);
    await recordFetch(url, held);
    final source = valueOf(await geo.ensureSource(url));
    await geo.markAttempted(source.id, at: DateTime.utc(2026, 8, 5));

    final state = await makeContainer(db).read(
      geoSettingsControllerProvider(
        groupId: 1,
        geoipUrl: url,
        geositeUrl: null,
      ).future,
    );

    expect(state.geoip.fetchedAt!.isAtSameMomentAs(held), isTrue);
  });

  test('a fetched source reports when it was last fetched', () async {
    const url = 'https://example.com/geoip.dat';
    final at = DateTime.utc(2026, 8, 2, 14, 1);
    await recordFetch(url, at);

    final container = makeContainer(db);
    final state = await container.read(
      geoSettingsControllerProvider(
        groupId: 1,
        geoipUrl: url,
        geositeUrl: null,
      ).future,
    );

    expect(state.geoip.url, url);
    // Drift returns the instant in local time, so the moment is what matches,
    // not the UTC value handed in.
    expect(state.geoip.fetchedAt!.isAtSameMomentAs(at), isTrue);
  });

  test(
    'a refresh shows a download until the fetch lands, then updates its time and size',
    () async {
      const url = 'https://example.com/geoip.dat';
      await recordFetch(url, DateTime.utc(2026));
      final landed = DateTime.utc(2026, 8, 3, 9, 30);
      final gate = Completer<void>();

      final pipeline = _FakePipeline(
        const Ok(GeoNotModified(1)),
        gate: gate.future,
        onRefresh: (u, _) => recordFetch(u, landed),
      );
      final container = makeContainer(
        db,
        overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
      );

      final args = geoSettingsControllerProvider(
        groupId: 1,
        geoipUrl: url,
        geositeUrl: null,
      );
      // Hold a subscription so the auto-dispose provider keeps its state across
      // the reads either side of the refresh.
      container.listen(args, (_, _) {});
      await container.read(args.future);

      final pending = container.read(args.notifier).refresh(GeoTagKind.ip);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(args).value!.geoip.download.coming, isTrue);

      gate.complete();
      final outcome = await pending;

      expect(outcome, isA<Ok<void, KillSwitchHolding>>());
      final settled = container.read(args).value!;
      expect(settled.geoip.download.coming, isFalse);
      expect(settled.geoip.fetchedAt!.isAtSameMomentAs(landed), isTrue);
      expect(settled.geoip.bytes, 1);
      expect(pipeline.calls, 1);
    },
  );

  test('a refresh carries the transport progress onto the card', () async {
    const url = 'https://example.com/geoip.dat';
    await recordFetch(url, DateTime.utc(2026));
    final gate = Completer<void>();

    final pipeline = _FakePipeline(
      const Ok(GeoFetched(1, sha256: 'sha', bytes: 32)),
      onRefresh: (u, onProgress) async {
        onProgress(8, 32);
        onProgress(20, 32);
        await gate.future;
      },
    );
    final container = makeContainer(
      db,
      overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
    );

    final args = geoSettingsControllerProvider(
      groupId: 1,
      geoipUrl: url,
      geositeUrl: null,
    );
    container.listen(args, (_, _) {});
    await container.read(args.future);

    final pending = container.read(args.notifier).refresh(GeoTagKind.ip);
    await Future<void>.delayed(Duration.zero);

    final download = container.read(args).value!.geoip.download.transfer;
    expect(download, isNotNull);
    expect(download!.received, 20);
    expect(download.total, 32);

    gate.complete();
    await pending;
    expect(container.read(args).value!.geoip.download.coming, isFalse);
  });

  group('a refresh the user asks for', () {
    const url = 'https://example.com/geoip.dat';

    Future<List<UpdateOwner>> ownersOfRefreshIn(int groupId) async {
      final pipeline = _FakePipeline(
        const Ok(GeoFetched(1, sha256: 'sha', bytes: 32)),
      );
      final container = makeContainer(
        db,
        overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
      );
      final args = geoSettingsControllerProvider(
        groupId: groupId,
        geoipUrl: url,
        geositeUrl: null,
      );
      container.listen(args, (_, _) {});
      await container.read(args.future);

      await container.read(args.notifier).refresh(GeoTagKind.ip);

      return pipeline.owners;
    }

    test('is the provider\'s for a provider\'s group', () async {
      final providerId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      final groupId = await db
          .into(db.ruleGroups)
          .insert(RuleGroupsCompanion.insert(providerId: Value(providerId)));

      expect(await ownersOfRefreshIn(groupId), [ProviderOwner(providerId)]);
    });

    test('is the user\'s for the default group', () async {
      final groupId = await RuleRepository(db).defaultGroupId();

      expect(await ownersOfRefreshIn(groupId), [const UserOwner()]);
    });

    test('is the user\'s for a group made from a routing link', () async {
      final groupId = await db
          .into(db.ruleGroups)
          .insert(RuleGroupsCompanion.insert(name: const Value('Linked')));

      expect(await ownersOfRefreshIn(groupId), [const UserOwner()]);
    });

    test('takes the default group\'s file for a group that names none, as the '
        'user\'s own', () async {
      valueOf(
        await RuleRepository(
          db,
        ).setUserGeoUrls(geoipUrl: url, geositeUrl: null),
      );
      final providerId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      final groupId = await db
          .into(db.ruleGroups)
          .insert(RuleGroupsCompanion.insert(providerId: Value(providerId)));
      final pipeline = _FakePipeline(const Ok(GeoNotModified(1)));
      final container = makeContainer(
        db,
        overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
      );
      final args = geoSettingsControllerProvider(
        groupId: groupId,
        geoipUrl: null,
        geositeUrl: null,
      );
      container.listen(args, (_, _) {});
      final card = (await container.read(args.future)).geoip;
      expect(card.url, url);
      expect(card.inherited, isTrue);

      await container.read(args.notifier).refresh(GeoTagKind.ip);

      expect(pipeline.asked, [url]);
      expect(pipeline.owners, [const UserOwner()]);
    });

    test('downloads nothing for a group that is gone', () async {
      expect(await ownersOfRefreshIn(999), isEmpty);
    });
  });

  group('a download another caller runs for the address', () {
    const geoipUrl = 'https://example.com/geoip.dat';
    const geositeUrl = 'https://example.com/geosite.dat';
    final args = geoSettingsControllerProvider(
      groupId: 1,
      geoipUrl: geoipUrl,
      geositeUrl: geositeUrl,
    );

    test('moves the card\'s download and clears it when it ends', () async {
      final pipeline = _FakePipeline(const Ok(GeoNotModified(1)));
      final container = makeContainer(
        db,
        overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
      );
      container.listen(args, (_, _) {});
      await container.read(args.future);

      await pipeline.publishAndSettle(geoipUrl, const GeoTransfer(received: 0));
      expect(container.read(args).value!.geoip.download.transfer!.received, 0);

      await pipeline.publishAndSettle(
        geoipUrl,
        const GeoTransfer(received: 12, total: 48),
      );
      final download = container.read(args).value!.geoip.download.transfer!;
      expect(download.received, 12);
      expect(download.total, 48);
      expect(container.read(args).value!.geosite.download.coming, isFalse);

      await pipeline.publishAndSettle(geoipUrl, null);
      expect(container.read(args).value!.geoip.download.coming, isFalse);
    });

    test('reads the source again when it ends, for its new date and '
        'size', () async {
      final pipeline = _FakePipeline(const Ok(GeoNotModified(1)));
      final container = makeContainer(
        db,
        overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
      );
      container.listen(args, (_, _) {});
      final before = await container.read(args.future);
      expect(before.geoip.fetchedAt, isNull);

      await pipeline.publishAndSettle(geoipUrl, const GeoTransfer(received: 0));
      final landed = DateTime.utc(2026, 8, 3, 9, 30);
      await recordFetch(geoipUrl, landed);
      await pipeline.publishAndSettle(geoipUrl, null);

      final card = container.read(args).value!.geoip;
      expect(card.download.coming, isFalse);
      expect(card.fetchedAt!.isAtSameMomentAs(landed), isTrue);
      expect(card.bytes, 1);
    });

    test('is on the card that opens while it runs', () async {
      final pipeline = _FakePipeline(const Ok(GeoNotModified(1)));
      pipeline.publish(geositeUrl, const GeoTransfer(received: 7));
      final container = makeContainer(
        db,
        overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
      );

      final state = await container.read(args.future);

      expect(state.geosite.download.transfer!.received, 7);
      expect(state.geosite.download.transfer!.total, isNull);
      expect(state.geoip.download.coming, isFalse);
    });

    test('drops a tap on the card instead of queueing behind it', () async {
      final pipeline = _FakePipeline(const Ok(GeoNotModified(1)));
      final container = makeContainer(
        db,
        overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
      );
      container.listen(args, (_, _) {});
      await container.read(args.future);
      await pipeline.publishAndSettle(
        geoipUrl,
        const GeoTransfer(received: 3, total: 9),
      );

      final outcome = await container
          .read(args.notifier)
          .refresh(GeoTagKind.ip);

      expect(outcome, isA<Ok<void, KillSwitchHolding>>());
      expect(pipeline.calls, 0);
      expect(container.read(args).value!.geoip.download.transfer!.received, 3);
    });
  });

  test(
    'a refresh with no declared length leaves the total indeterminate',
    () async {
      const url = 'https://example.com/geoip.dat';
      await recordFetch(url, DateTime.utc(2026));
      final gate = Completer<void>();

      final pipeline = _FakePipeline(
        const Ok(GeoFetched(1, sha256: 'sha', bytes: 8)),
        onRefresh: (u, onProgress) async {
          onProgress(8, -1);
          await gate.future;
        },
      );
      final container = makeContainer(
        db,
        overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
      );

      final args = geoSettingsControllerProvider(
        groupId: 1,
        geoipUrl: url,
        geositeUrl: null,
      );
      container.listen(args, (_, _) {});
      await container.read(args.future);

      final pending = container.read(args.notifier).refresh(GeoTagKind.ip);
      await Future<void>.delayed(Duration.zero);

      final download = container.read(args).value!.geoip.download.transfer;
      expect(download!.received, 8);
      expect(download.total, isNull);

      gate.complete();
      await pending;
    },
  );

  test(
    'a refused refresh surfaces the size cause and stops spinning',
    () async {
      const url = 'https://example.com/geoip.dat';
      await recordFetch(url, DateTime.utc(2026));

      final pipeline = _FakePipeline(
        const Ok(GeoRefusedTooLarge(1, bytes: 999)),
      );
      final container = makeContainer(
        db,
        overrides: [geoPipelineProvider.overrideWithValue(pipeline)],
      );

      final args = geoSettingsControllerProvider(
        groupId: 1,
        geoipUrl: url,
        geositeUrl: null,
      );
      container.listen(args, (_, _) {});
      await container.read(args.future);

      final outcome = await container
          .read(args.notifier)
          .refresh(GeoTagKind.ip);

      expect(outcome, isA<Ok<void, KillSwitchHolding>>());
      expect(
        container.read(args).value!.geoip.download.failure,
        isA<GeoRefreshTooLarge>(),
      );
      expect(container.read(args).value!.geoip.download.coming, isFalse);
    },
  );

  test('editing one url leaves the other as it was', () async {
    const geoip = 'https://example.com/geoip.dat';
    const geosite = 'https://example.com/geosite.dat';
    const replacement = 'https://mirror.example.com/geoip.dat';
    final container = makeContainer(db);

    final args = geoSettingsControllerProvider(
      groupId: 1,
      geoipUrl: geoip,
      geositeUrl: geosite,
    );
    await container.read(args.future);

    final result = await container
        .read(args.notifier)
        .setUrl(GeoTagKind.ip, replacement);
    expect(result, isA<Ok>());

    final group =
        await (db.select(db.ruleGroups)
          ..where((g) => g.providerId.isNull())).getSingle();
    expect(group.geoipUrl, replacement);
    expect(group.geositeUrl, geosite);
  });

  test('emptying a url clears it back to the default', () async {
    const geoip = 'https://example.com/geoip.dat';
    final container = makeContainer(db);

    final args = geoSettingsControllerProvider(
      groupId: 1,
      geoipUrl: geoip,
      geositeUrl: null,
    );
    await container.read(args.future);

    await container.read(args.notifier).setUrl(GeoTagKind.ip, '   ');

    final group =
        await (db.select(db.ruleGroups)
          ..where((g) => g.providerId.isNull())).getSingle();
    expect(group.geoipUrl, isNull);
  });

  test('a held kill switch refreshes nothing', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const url = 'https://example.com/geoip.dat';
    await recordFetch(url, DateTime.utc(2026));
    final pipeline = _FakePipeline(const Ok(GeoNotModified(1)));
    final container = makeContainer(
      db,
      overrides: [
        geoPipelineProvider.overrideWithValue(pipeline),
        windowsKillSwitchProvider.overrideWithValue(
          const WindowsKillSwitchState(on: true, reported: true),
        ),
      ],
    );
    final args = geoSettingsControllerProvider(
      groupId: 1,
      geoipUrl: url,
      geositeUrl: null,
    );
    container.listen(args, (_, _) {});
    await container.read(args.future);

    final outcome = await container.read(args.notifier).refresh(GeoTagKind.ip);

    expect(failureOf(outcome), isA<KillSwitchHolding>());
    expect(pipeline.calls, 0);
  });
}
