// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/geo/geo_transport.dart';
import 'package:glitch/data/net/update_routes.dart';

import 'package:glitch/data/repositories/geo_repository.dart';

import 'package:glitch/data/sources/rule_content.dart';

import '../../support/geo_dat_fixtures.dart';
import '../../support/geo_stack.dart';
import '../../support/results.dart';
import '../../support/scripted_server.dart';
import '../../support/subscription_harness.dart';

/// What the held file of an address does as the rules that read it change:
/// a category no rule reads any more is cut out in place, one a rule reads that
/// the file lacks is downloaded, and a file stored whole before is cut once.
void main() {
  final harness = SubscriptionHarness();
  final upstream = datOf([
    record('ru', entries: 4),
    record('us', entries: 2),
    record('de', entries: 1),
  ]);

  late GeoStack stack;
  late ScriptedServer server;
  late Uri url;
  late int groupId;
  var windowsAutomaticTrafficAllowed = true;

  setUp(() async {
    windowsAutomaticTrafficAllowed = true;
    stack = await GeoStack.open(
      harness,
      name: 'geo-settling',
      windowsAutomaticTrafficAllowed: () => windowsAutomaticTrafficAllowed,
    );
    server = await harness.extraServer();
    url = server.url('/geoip.dat');
    groupId = await harness.rules.defaultGroupId();
    valueOf(
      await harness.rules.setUserGeoUrls(
        geoipUrl: url.toString(),
        geositeUrl: null,
      ),
    );
  });

  tearDown(() => stack.close());

  void serve([Uint8List? bytes]) => server.script(
    ScriptedResponse(status: 200, body: bytes ?? upstream, headers: const {}),
  );

  Future<void> read(String value) async => valueOf(
    await harness.rules.addRule(
      groupId: groupId,
      kind: RuleKind.geoip,
      value: value,
      outcome: RuleOutcome.direct,
    ),
  );

  Future<void> forget(String value) async {
    final rule = (await harness.rules.loadGroups())
        .expand((entry) => entry.rules)
        .firstWhere((rule) => rule.value == value);
    valueOf(await harness.rules.deleteRule(rule.id));
  }

  Future<GeoSource> source() async =>
      (await stack.repository.sourceByUrl(url.toString()))!;

  Future<Set<String>> heldTags() async => {
    for (final tag in await stack.repository.tags((await source()).id))
      if (tag.held) tag.tag,
  };

  Future<Uint8List> heldBytes() async =>
      (await GeoBlobStore(
        () async => stack.cache,
      ).read((await source()).sha256!))!;

  Future<void> fetch() async => valueOf(
    await stack.pipeline.refreshSource(
      url.toString(),
      GeoTagKind.ip,
      owner: const UserOwner(),
    ),
  );

  /// What an earlier build left: the whole upstream under its own digest, its
  /// every tag held and the digest its own upstream.
  Future<void> storeWhole() async {
    final digest = sha256.convert(upstream).toString();
    final created = valueOf(
      await stack.repository.ensureSource(url.toString()),
    );
    final blobs = GeoBlobStore(() async => stack.cache);
    final scratch = await blobs.createScratch();
    await scratch.writeAsBytes(upstream);
    await blobs.adopt(scratch, digest);
    blobs.release(digest);
    valueOf(
      await stack.repository.recordFetch(
        created.id,
        sha256: digest,
        bytes: upstream.length,
        at: harness.now,
        tags: [
          for (final (tag, entries) in [('ru', 4), ('us', 2), ('de', 1)])
            GeoTagSpec(
              kind: GeoTagKind.ip,
              tag: tag,
              entries: entries,
              bytes: 10,
            ),
        ],
      ),
    );
  }

  group('settleHeld', () {
    test('a file with exactly what is read is current', () async {
      await read('ru');
      serve();
      await fetch();

      expect(
        await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip),
        GeoHold.current,
      );
    });

    test('an address never fetched needs a download', () async {
      expect(
        await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip),
        GeoHold.needsDownload,
      );
    });

    test('a category read that the file lacks needs a download', () async {
      await read('ru');
      serve();
      await fetch();

      await read('us');

      expect(
        await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip),
        GeoHold.needsDownload,
      );
    });

    test('a category the file never listed does not', () async {
      await read('ru');
      serve();
      await fetch();

      await read('nowhere');

      expect(
        await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip),
        GeoHold.current,
      );
    });

    test('removing a rule cuts its category out without the network', () async {
      await read('ru');
      await read('us');
      serve();
      await fetch();
      final before = await source();
      expect(await heldTags(), {'ru', 'us'});

      await forget('us');
      final hold = await stack.pipeline.settleHeld(
        url.toString(),
        GeoTagKind.ip,
      );

      expect(hold, GeoHold.shrunk);
      expect(server.requests, hasLength(1));
      final after = await source();
      expect(await heldTags(), {'ru'});
      expect(await heldBytes(), datOf([record('ru', entries: 4)]));
      expect(after.sha256, isNot(before.sha256));
      expect(after.bytes, lessThan(before.bytes!));
      expect(after.upstreamSha256, before.upstreamSha256);
      expect(after.upstreamBytes, before.upstreamBytes);
      expect(after.etag, before.etag);
      final listed = await stack.repository.tags(after.id);
      expect(listed.map((tag) => tag.tag), containsAll(['ru', 'us', 'de']));
    });

    test('a category cut out comes back only through a download', () async {
      await read('ru');
      await read('us');
      serve();
      await fetch();
      await forget('us');
      await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip);

      await read('us');

      expect(
        await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip),
        GeoHold.needsDownload,
      );
      serve();
      await fetch();
      expect(await heldTags(), {'ru', 'us'});
    });

    test('a shrink that cannot read the file asks for a download', () async {
      await read('ru');
      await read('us');
      serve();
      await fetch();
      await forget('us');
      await File(
        (await GeoBlobStore(
          () async => stack.cache,
        ).fileFor((await source()).sha256!)).path,
      ).writeAsBytes(const [0x0A]);

      expect(
        await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip),
        GeoHold.needsDownload,
      );
      expect((await heldTags()), {'ru', 'us'});
    });

    group('a file refused for size', () {
      Future<void> refuse(int bytes) async {
        final created = valueOf(
          await stack.repository.ensureSource(url.toString()),
        );
        valueOf(
          await stack.repository.markRefused(
            created.id,
            bytes: bytes,
            at: harness.now,
          ),
        );
      }

      test('under the ceiling is fetched at once', () async {
        await refuse(60 * 1024 * 1024);

        expect(
          await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip),
          GeoHold.needsDownload,
        );
      });

      test('over the ceiling is left alone', () async {
        await refuse(maximumGeoBytes + 1);

        expect(
          await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip),
          GeoHold.current,
        );
      });
    });
  });

  group('a file stored whole before the cut', () {
    test('is cut once to what the rules read', () async {
      await read('ru');
      await storeWhole();

      final hold = await stack.pipeline.settleHeld(
        url.toString(),
        GeoTagKind.ip,
      );

      expect(hold, GeoHold.shrunk);
      expect(await heldBytes(), datOf([record('ru', entries: 4)]));
      expect(
        (await source()).upstreamSha256,
        sha256.convert(upstream).toString(),
      );
      expect(
        await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip),
        GeoHold.current,
      );
    });

    test('is cut to nothing where no rule reads the address', () async {
      await storeWhole();

      await stack.pipeline.settleHeld(url.toString(), GeoTagKind.ip);

      expect(await heldBytes(), isEmpty);
      expect(await heldTags(), isEmpty);
    });
  });

  group('watching the rules', () {
    StreamSubscription<void>? watching;

    void start() => watching = stack.groupFetcher.watchRules();

    tearDown(() => watching?.cancel());

    /// Lets the groups stream emit and the work it starts finish.
    Future<void> settle() async {
      for (var round = 0; round < 5; round++) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await stack.groupFetcher.idle;
      }
    }

    test(
      'a held block leaves a file due for a single download on restart',
      () async {
        await read('ru');
        serve();
        windowsAutomaticTrafficAllowed = false;
        start();
        stack.groupFetcher.scheduleDefaultGroup(onlyDue: true);
        await settle();
        expect(server.requests, isEmpty);
        expect(
          (await stack.repository.sourceByUrl(url.toString()))?.fetchedAt,
          isNull,
        );

        await watching!.cancel();
        windowsAutomaticTrafficAllowed = true;
        start();
        stack.groupFetcher.scheduleDefaultGroup(onlyDue: true);
        await settle();
        expect(server.requests, hasLength(1));
        expect(await heldTags(), {'ru'});
      },
    );

    test(
      'a rule reading a category the file lacks starts a download',
      () async {
        await read('ru');
        serve();
        start();
        await settle();
        expect(server.requests, hasLength(1));
        expect(await heldTags(), {'ru'});

        serve();
        await read('us');
        await settle();

        expect(server.requests.length, greaterThan(1));
        expect(await heldTags(), {'ru', 'us'});
        final rules = (await harness.rules.loadGroups()).expand((e) => e.rules);
        expect(rules.every((rule) => rule.geoTagPresent == true), isTrue);
      },
    );

    test('a rule removed cuts the file without a request', () async {
      await read('ru');
      await read('us');
      serve();
      start();
      await settle();
      final requests = server.requests.length;

      await forget('us');
      await settle();

      expect(server.requests, hasLength(requests));
      expect(await heldTags(), {'ru'});
    });

    test(
      'a group switched off is fetched, and switching it on needs no download',
      () async {
        valueOf(await harness.rules.setGroupEnabled(groupId, false));
        await read('ru');
        serve();
        start();
        await settle();
        expect(server.requests, hasLength(1));

        valueOf(await harness.rules.setGroupEnabled(groupId, true));
        await settle();

        expect(server.requests, hasLength(1));
        expect(await heldTags(), {'ru'});
      },
    );

    test('a file stored whole is cut when the app starts', () async {
      await read('ru');
      await storeWhole();

      start();
      await settle();

      expect(await heldTags(), {'ru'});
      expect(await heldBytes(), datOf([record('ru', entries: 4)]));
    });

    test(
      'a file refused below the ceiling is fetched when the app starts',
      () async {
        final created = valueOf(
          await stack.repository.ensureSource(url.toString()),
        );
        valueOf(
          await stack.repository.markRefused(
            created.id,
            bytes: 60 * 1024 * 1024,
            at: harness.now,
          ),
        );
        await read('ru');
        serve();

        start();
        await settle();

        expect(await heldTags(), {'ru'});
        expect((await source()).refusedTooLarge, isFalse);
      },
    );

    test('a download that is not a geo list is not dialled again before the '
        'interval is up', () async {
      await read('ru');
      serve(Uint8List.fromList('<html>blocked</html>'.codeUnits));
      start();
      await settle();
      expect(server.requests, hasLength(1));

      await read('us');
      await settle();
      await watching?.cancel();
      start();
      await settle();

      expect(server.requests, hasLength(1));
    });

    group('the address of a provider', () {
      Future<void> providerNames(Uri origin) async {
        final providerId = await harness.create(origin);
        valueOf(
          await harness.rules.replaceProviderGroup(
            providerId,
            RuleGroupContent(
              geoipUrl: url.toString(),
              rules: [
                RuleSpec(
                  kind: RuleKind.geoip,
                  value: 'ru',
                  outcome: RuleOutcome.direct,
                ),
              ],
            ),
          ),
        );
        valueOf(
          await harness.rules.setUserGeoUrls(geoipUrl: null, geositeUrl: null),
        );
      }

      test(
        'on the user network is dialled when its subscription is too',
        () async {
          await providerNames(server.url('/sub'));
          serve();

          start();
          await settle();

          expect(server.requests, hasLength(1));
          expect(await heldTags(), {'ru'});
        },
      );

      test('on the user network is not dialled for a subscription '
          'on the internet', () async {
        await providerNames(Uri.parse('https://sub.example.com/token'));
        serve();

        start();
        await settle();

        expect(server.requests, isEmpty);
      });
    });
  });
}
