// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// Conformance with docs/providers/geo.md in glitch-vpn/docs, section by
// section. Group names are the page's headings and test names quote or
// paraphrase its sentences. The address rules a profile's geo files are held to
// are routing_page_conformance_test.dart's, whose «Addresses you name» group
// walks every spelling of the user's own network; here each rule is held once
// for the geo fields.
//
// The page is the specification: a test the app fails keeps asserting the page
// and is skipped with the card that tracks the difference.
//
// Not held at the data layer, and where it is held instead:
// - The «Check your own file» tool and the measurements the page quotes («well
//   under a tenth», «one fiftieth», «roughly twice the largest build»): a web
//   page and results of measuring, not behaviour of the client.
// - That the refused file is shown to the user and the rules it would have
//   served are drawn as failing: the settings screen and the routing screen
//   read `refusedTooLarge` on the source row, which is held here.
// - That an unknown tag matches nothing in the engine and that traffic takes
//   the default path: the core; the slice that reaches it is held here.
// - What the tags of v2fly, Loyalsoldier and DigneZzZ builds contain: those are
//   other projects' files. The table's four shapes are held with made-up files
//   that have the same absences.
// - Advice: publish only the lists your rules use, check what your ad-block
//   list weighs, apply a list of tens of megabytes on your own servers, name
//   your tags, rebuild on any schedule.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/geo/geo_dat.dart';
import 'package:glitch_vpn/data/geo/geo_defaults.dart';
import 'package:glitch_vpn/data/geo/geo_fetch_result.dart';
import 'package:glitch_vpn/data/geo/geo_file_tags.dart';
import 'package:glitch_vpn/data/geo/geo_pipeline.dart';
import 'package:glitch_vpn/data/geo/geo_transport.dart';
import 'package:glitch_vpn/data/net/update_routes.dart';
import 'package:glitch_vpn/data/repositories/geo_repository.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/vpn/routing_rules_service.dart';
import 'package:path/path.dart' as p;

import '../support/fake_transport.dart';
import '../support/geo_stack.dart';
import '../support/geo_dat_fixtures.dart';
import '../support/results.dart';
import '../support/routing_fixtures.dart';
import '../support/scripted_server.dart';
import '../support/subscription_harness.dart';

const _vless =
    'vless://11111111-1111-1111-1111-111111111111@one.example.com:443#One';

/// What a profile naming both files looks like to the client.
String _profile({
  String? geoip,
  String? geosite,
  List<String> direct = const ['example.com'],
}) => jsonEncode({
  'name': 'rules',
  'direct': direct,
  if (geoip != null) 'geoip': geoip,
  if (geosite != null) 'geosite': geosite,
});

/// A build with the lists v2fly names: `ru`, and the ad list as
/// `category-ads-all`. Its geoip carries a real `cn`, its geosite none.
final _v2flyGeoip = datOf([
  record('cn', entries: 3),
  record('ru', entries: 4),
  record('us', entries: 5),
]);
final _v2flyGeosite = datOf([
  record('category-ru', entries: 3),
  record('category-ads-all', entries: 4),
  record('us', entries: 5),
]);

/// A build that names the same lists differently: the country list is
/// `whitelist`, the ad list `category-ads`.
final _renamedGeoip = datOf([record('whitelist', entries: 3)]);
final _renamedGeosite = datOf([
  record('category-ru', entries: 3),
  record('category-ads', entries: 4),
]);

String _digestOf(List<int> bytes) => sha256.convert(bytes).toString();

void main() {
  final harness = SubscriptionHarness();

  late GeoStack stack;
  late Directory cache;
  late GeoRepository geo;
  late GeoTransport transport;
  late GeoPipeline pipeline;

  setUp(() async {
    stack = await GeoStack.open(harness, name: 'geo-conformance');
    cache = stack.cache;
    geo = stack.repository;
    transport = stack.transport;
    pipeline = stack.pipeline;
    harness.geoFetcher = stack.groupFetcher;
  });

  tearDown(() => stack.close());

  ScriptedResponse file(List<int> bytes, {Map<String, String>? headers}) =>
      ScriptedResponse(status: 200, body: bytes, headers: headers ?? const {});

  Future<void> deliver(int id, String json) async {
    harness.server.script(
      ScriptedResponse.text(
        200,
        _vless,
        headers: {'routing': routingProfile(json)},
      ),
    );
    valueOf(await harness.refresher().refresh(id));
  }

  Future<RuleGroupWithRules?> groupOf(int id) async {
    for (final group in await harness.rules.loadGroups()) {
      if (group.group.providerId == id) return group;
    }
    return null;
  }

  var downloads = 0;

  /// The transport's fetch of [url] into a fresh file beside the cache.
  Future<GeoHttpResult> download(Uri url) => transport.fetch(
    url,
    owner: const UserOwner(),
    destination: File(p.join(cache.path, 'download-${downloads++}')),
  );

  Future<GeoSource> sourceOf(Uri url) async =>
      (await geo.sourceByUrl(url.toString()))!;

  /// Has the user's own group read [values] from [url], so a fetch of it holds
  /// them.
  Future<void> readsFrom(Uri url, GeoTagKind kind, Set<String> values) async {
    final user = (await harness.rules.loadGroups()).firstWhere(
      (entry) => entry.group.isDefault,
    );
    final ip = kind == GeoTagKind.ip;
    valueOf(
      await harness.rules.setUserGeoUrls(
        geoipUrl: ip ? url.toString() : user.group.geoipUrl,
        geositeUrl: ip ? user.group.geositeUrl : url.toString(),
      ),
    );
    for (final value in values) {
      valueOf(
        await harness.rules.addRule(
          groupId: user.group.id,
          kind: ip ? RuleKind.geoip : RuleKind.geosite,
          value: value,
          outcome: RuleOutcome.direct,
        ),
      );
    }
  }

  Future<GeoFetchResult> fetchOf(Uri url, GeoTagKind kind) async => valueOf(
    await pipeline.refreshSource(
      url.toString(),
      kind,
      owner: const UserOwner(),
    ),
  );

  /// The lists a written file holds, each without the namespace of the file it
  /// came from (`g<32 hex>_`), which is how the engine tells two files apart.
  Set<String> tagsIn(String path, GeoTagKind kind) => {
    for (final spec in geoInventory(File(path).readAsBytesSync(), kind))
      spec.tag.toLowerCase().replaceFirst(RegExp(r'^g[0-9a-f]{32}_'), ''),
  };

  int blobFiles() {
    final directory = Directory(p.join(cache.path, 'geo', 'blobs'));
    return directory.existsSync() ? directory.listSync().length : 0;
  }

  var publicSubscriptions = 0;

  Future<int> deliverFromPublic(String json) async {
    final id = await harness.create(
      Uri.parse('https://sub.example.com/token${publicSubscriptions++}'),
    );
    final fake = FakeSubscriptionTransport([
      fetchResponse(
        200,
        body: _vless,
        headers: {'routing': routingProfile(json)},
      ),
    ]);
    valueOf(await harness.refresher(over: fake).refresh(id));
    return id;
  }

  group('Geo databases', () {
    test('the client bundles none: the built-in addresses are downloads', () {
      final bundled = [
        for (final entry in Directory('assets').listSync(recursive: true))
          if (entry.path.endsWith('.dat')) entry.path,
      ];

      expect(bundled, isEmpty);
      expect(Uri.parse(defaultGeoipUrl).scheme, 'https');
      expect(Uri.parse(defaultGeositeUrl).scheme, 'https');
    });

    test('a routing profile names the files that define its tags', () async {
      final id = await harness.create();
      await deliver(
        id,
        _profile(
          geoip: 'https://example.com/geo/geoip.dat',
          geosite: 'https://example.com/geo/geosite.dat',
          direct: ['geoip:ru', 'geosite:category-ru'],
        ),
      );

      final group = (await groupOf(id))!;
      final inputs = resolveGeoInputs([group]);
      expect(inputs.geoip.single.url, 'https://example.com/geo/geoip.dat');
      expect(inputs.geosite.single.url, 'https://example.com/geo/geosite.dat');
      expect(inputs.geoip.single.tags, {'ru'});
      expect(inputs.geosite.single.tags, {'category-ru'});
    });
  });

  group('Files are shared between subscriptions', () {
    test(
      'by URL: two providers naming the same file hold one source',
      () async {
        final server = await harness.extraServer();
        final url = server.url('/geoip.dat');
        final first = await harness.create();
        final second = await harness.create(harness.server.url('/second'));
        await deliver(
          first,
          _profile(geoip: url.toString(), direct: ['geoip:ru']),
        );
        await deliver(
          second,
          _profile(geoip: url.toString(), direct: ['geoip:us']),
        );

        expect(await harness.rules.geoUrlsInUse(), contains(url.toString()));
        expect(
          (await harness.rules.geoUrlsInUse()).where(
            (u) => u == url.toString(),
          ),
          hasLength(1),
        );

        server.script(file(_v2flyGeoip, headers: {'etag': '"g1"'}));
        await fetchOf(url, GeoTagKind.ip);
        await fetchOf(url, GeoTagKind.ip);

        expect(await geo.sources(), hasLength(1));
      },
    );

    test('by URL: the second provider\'s check costs no download', () async {
      final server = await harness.extraServer();
      final url = server.url('/geoip.dat');
      server.script(file(_v2flyGeoip, headers: {'etag': '"g1"'}));
      // The sidecar probe that precedes a check once a digest is stored.
      server.script(ScriptedResponse.empty(404));
      server.script(ScriptedResponse.empty(304));

      final first = await fetchOf(url, GeoTagKind.ip);
      final second = await fetchOf(url, GeoTagKind.ip);

      expect(first, isA<GeoFetched>());
      expect(second, isA<GeoNotModified>());
      expect(server.requests.last.header('if-none-match'), '"g1"');
    });

    test('by content: two addresses serving the same bytes cost one stored '
        'file', () async {
      final server = await harness.extraServer();
      final mirror = await harness.extraServer();
      server.script(file(_v2flyGeoip));
      mirror.script(file(_v2flyGeoip));

      await fetchOf(server.url('/geoip.dat'), GeoTagKind.ip);
      await fetchOf(mirror.url('/mirror/geoip.dat'), GeoTagKind.ip);

      expect(blobFiles(), 1);
      expect(
        (await sourceOf(server.url('/geoip.dat'))).sha256,
        (await sourceOf(mirror.url('/mirror/geoip.dat'))).sha256,
      );
    });
  });

  group('The addresses are held to the same rules as everything else a '
      'profile names', () {
    test('http or https only', () async {
      final id = await deliverFromPublic(
        _profile(geoip: 'ftp://example.com/geoip.dat', direct: ['geoip:ru']),
      );

      expect((await groupOf(id))!.group.geoipUrl, isNull);
    });

    test('no downgrade out of TLS: an https subscription naming an http '
        'geo address', () async {
      for (final field in ['geoip', 'geosite']) {
        final id = await deliverFromPublic(
          jsonEncode({
            'name': 'rules',
            'direct': ['geoip:ru'],
            field: 'http://example.com/$field.dat',
          }),
        );

        final group = (await groupOf(id))!.group;
        expect(group.geoipUrl ?? group.geositeUrl, isNull, reason: field);
      }
    });

    test('no downgrade out of TLS: a redirect from a geo address may not '
        'leave it, and one that lands on another scheme is refused', () async {
      final server = await harness.extraServer();
      server.script(ScriptedResponse.redirect(302, 'ftp://example.com/g.dat'));

      expect(await download(server.url('/geoip.dat')), isA<GeoHttpFailed>());
    });

    test('a 303 is followed as a GET', () async {
      final server = await harness.extraServer();
      final target = await harness.extraServer();
      server.script(ScriptedResponse.redirect(303, target.url().toString()));
      target.script(file(_v2flyGeoip));

      expect(
        await download(server.url('/geoip.dat')),
        isA<GeoHttpDownloaded>(),
      );
      expect(target.requests, hasLength(1));
      expect(target.requests.single.method, 'GET');
    });

    test('not the user\'s own network: an https subscription naming a '
        'local geo address', () async {
      for (final host in [
        '192.168.1.10',
        'localhost',
        'nas.local',
        '2130706433',
      ]) {
        final id = await deliverFromPublic(
          _profile(geoip: 'https://$host/geoip.dat', direct: ['geoip:ru']),
        );

        expect((await groupOf(id))!.group.geoipUrl, isNull, reason: host);
      }
    });

    test('unless the subscription is served from there too', () async {
      final id = await harness.create();
      await deliver(
        id,
        _profile(geoip: 'http://192.168.1.10/geoip.dat', direct: ['geoip:ru']),
      );

      expect(
        (await groupOf(id))!.group.geoipUrl,
        'http://192.168.1.10/geoip.dat',
      );
    });

    test('a geo address that breaks one is dropped, and the rest of the '
        'profile applies', () async {
      final id = await harness.create();
      await deliver(id, _profile(direct: ['kept.example']));
      await deliver(
        id,
        jsonEncode({
          'name': 'rules',
          'direct': ['replaced.example'],
          'geoip': 'https://example.com/geoip.dat',
          'geosite': 'ftp://example.com/geosite.dat',
        }),
      );

      final group = (await groupOf(id))!;
      expect(group.rules.map((rule) => rule.value), ['replaced.example']);
      expect(group.group.geoipUrl, 'https://example.com/geoip.dat');
      expect(group.group.geositeUrl, isNull);
      expect(group.group.droppedEntryCount, 1);
    });

    test('a .sha256 beside the file is revalidation, not integrity: it comes '
        'from the same address, and a match takes the stored file as '
        'current', () async {
      final server = await harness.extraServer();
      final url = server.url('/geo/geoip.dat');
      server.script(file(_v2flyGeoip));
      await fetchOf(url, GeoTagKind.ip);
      final stored = (await sourceOf(url)).upstreamSha256!;

      // The sidecar vouches for the stored file while the address now serves
      // other bytes: nothing downloads, nothing is compared with the bytes.
      server.script(ScriptedResponse.text(200, stored));
      server.script(file(_v2flyGeosite));
      final second = await fetchOf(url, GeoTagKind.ip);

      expect(second, isA<GeoNotModified>());
      final sidecar = server.requests[1];
      expect(sidecar.path, '/geo/geoip.dat.sha256');
      expect(server.requests, hasLength(2));
      expect((await sourceOf(url)).upstreamSha256, stored);
    });
  });

  group('A tag only means something inside the file you name', () {
    Future<Map<String, bool?>> markedAfterFetching({
      required List<int> geoip,
      required List<int> geosite,
      bool fetchBeforeArrival = false,
    }) async {
      final geoipServer = await harness.extraServer();
      final geositeServer = await harness.extraServer();
      final geoipUrl = geoipServer.url('/geoip.dat');
      final geositeUrl = geositeServer.url('/geosite.dat');
      geoipServer.script(file(geoip));
      geositeServer.script(file(geosite));
      if (fetchBeforeArrival) {
        // The first fetch holds nothing, since no rule reads the addresses yet;
        // the profile's arrival fetches again for the categories it names.
        geoipServer.script(file(geoip));
        geositeServer.script(file(geosite));
      }

      final id = await harness.create();
      if (fetchBeforeArrival) {
        await fetchOf(geoipUrl, GeoTagKind.ip);
        await fetchOf(geositeUrl, GeoTagKind.site);
      }
      await deliver(
        id,
        _profile(
          geoip: geoipUrl.toString(),
          geosite: geositeUrl.toString(),
          direct: [
            'geoip:ru',
            'geosite:category-ru',
            'geosite:category-ads-all',
            'geosite:category-tr',
          ],
        ),
      );
      if (fetchBeforeArrival) {
        await stack.groupFetcher.idle;
      } else {
        await fetchOf(geoipUrl, GeoTagKind.ip);
        await fetchOf(geositeUrl, GeoTagKind.site);
      }

      return {
        for (final rule in (await groupOf(id))!.rules)
          '${rule.kind.name}:${rule.value}': rule.geoTagPresent,
      };
    }

    test(
      'a list that is present in one build is absent from another',
      () async {
        expect(
          await markedAfterFetching(geoip: _v2flyGeoip, geosite: _v2flyGeosite),
          {
            'geoip:ru': true,
            'geosite:category-ru': true,
            'geosite:category-ads-all': true,
            'geosite:category-tr': false,
          },
        );
        expect(
          await markedAfterFetching(
            geoip: _renamedGeoip,
            geosite: _renamedGeosite,
          ),
          {
            'geoip:ru': false,
            'geosite:category-ru': true,
            'geosite:category-ads-all': false,
            'geosite:category-tr': false,
          },
        );
      },
    );

    test('on import the client checks each tag against the file you named '
        'and marks any rule whose tag is missing', () async {
      expect(
        await markedAfterFetching(
          geoip: _renamedGeoip,
          geosite: _renamedGeosite,
          fetchBeforeArrival: true,
        ),
        {
          'geoip:ru': false,
          'geosite:category-ru': true,
          'geosite:category-ads-all': false,
          'geosite:category-tr': false,
        },
      );
    });

    test('importing a profile fetches the files it names', () async {
      final geoipServer = await harness.extraServer();
      geoipServer.script(file(_v2flyGeoip));
      final id = await harness.create();

      await deliver(
        id,
        _profile(
          geoip: geoipServer.url('/geoip.dat').toString(),
          direct: ['geoip:ru'],
        ),
      );

      expect(geoipServer.requests, hasLength(1));
      expect((await groupOf(id))!.rules.single.geoTagPresent, isTrue);
    });

    test('at connect a tag the file does not contain reaches the engine as '
        'nothing: the slice holds only the lists that exist', () async {
      final server = await harness.extraServer();
      server.script(file(_v2flyGeoip));
      await readsFrom(server.url('/geoip.dat'), GeoTagKind.ip, {
        'ru',
        'whitelist',
      });
      await fetchOf(server.url('/geoip.dat'), GeoTagKind.ip);

      final assets = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(
              url: server.url('/geoip.dat').toString(),
              tags: {'ru', 'whitelist'},
            ),
          ],
        ),
      );

      expect(tagsIn(p.join(assets.directory, 'geoip.dat'), GeoTagKind.ip), {
        'ru',
        'cn',
      });
    });
  });

  group('Publish a validator so clients skip unchanged downloads', () {
    test('a .sha256 of the 64-character hex digest is read, and a match '
        'skips the transfer', () async {
      final server = await harness.extraServer();
      final url = server.url('/geoip.dat');
      server.script(file(_v2flyGeoip));
      final first = await fetchOf(url, GeoTagKind.ip);
      expect(first, isA<GeoFetched>());

      server.script(ScriptedResponse.text(200, '${_digestOf(_v2flyGeoip)}\n'));
      final second = await fetchOf(url, GeoTagKind.ip);

      expect(second, isA<GeoNotModified>());
      expect(server.requests.map((r) => r.path), [
        '/geoip.dat',
        '/geoip.dat.sha256',
      ]);
    });

    test('a digest in capitals is read the same', () async {
      final server = await harness.extraServer();
      server.script(
        ScriptedResponse.text(200, _digestOf(_v2flyGeoip).toUpperCase()),
      );

      expect(
        await transport.fetchDigest(
          server.url('/geoip.dat.sha256'),
          owner: const UserOwner(),
        ),
        _digestOf(_v2flyGeoip),
      );
    });

    test('a sidecar that is not a digest is no validator, and the file is '
        'downloaded to find out', () async {
      final server = await harness.extraServer();
      final url = server.url('/geoip.dat');
      server.script(file(_v2flyGeoip));
      await fetchOf(url, GeoTagKind.ip);

      server.script(ScriptedResponse.text(200, '<html>not found</html>'));
      server.script(file(_v2flyGeoip));
      final second = await fetchOf(url, GeoTagKind.ip);

      expect(second, isA<GeoFetched>());
    });

    test('an ETag on the file itself works just as well', () async {
      final server = await harness.extraServer();
      final url = server.url('/geoip.dat');
      server.script(file(_v2flyGeoip, headers: {'etag': '"g1"'}));
      await fetchOf(url, GeoTagKind.ip);

      server.script(ScriptedResponse.empty(404));
      server.script(ScriptedResponse.empty(304));
      final second = await fetchOf(url, GeoTagKind.ip);

      expect(second, isA<GeoNotModified>());
      expect(server.requests.last.header('if-none-match'), '"g1"');
    });

    test('so does Last-Modified', () async {
      const modified = 'Wed, 21 Oct 2026 07:28:00 GMT';
      final server = await harness.extraServer();
      final url = server.url('/geoip.dat');
      server.script(file(_v2flyGeoip, headers: {'last-modified': modified}));
      await fetchOf(url, GeoTagKind.ip);

      server.script(ScriptedResponse.empty(404));
      server.script(ScriptedResponse.empty(304));
      final second = await fetchOf(url, GeoTagKind.ip);

      expect(second, isA<GeoNotModified>());
      expect(server.requests.last.header('if-modified-since'), modified);
    });

    test(
      'without a validator they download the file again to find out',
      () async {
        final server = await harness.extraServer();
        final url = server.url('/geoip.dat');
        server.script(file(_v2flyGeoip));
        server.script(ScriptedResponse.empty(404));
        server.script(file(_v2flyGeoip));

        await fetchOf(url, GeoTagKind.ip);
        final second = await fetchOf(url, GeoTagKind.ip);

        expect(second, isA<GeoFetched>());
        expect((await sourceOf(url)).upstreamBytes, _v2flyGeoip.length);
      },
    );

    test('GitHub releases need nothing added: the /latest/ redirect and '
        'GitHub\'s ETag are enough', () async {
      final latest = await harness.extraServer();
      final asset = await harness.extraServer();
      final entry = latest.url('/latest/download/geoip.dat');
      final target = asset.url('/asset/geoip.dat');

      latest.script(ScriptedResponse.redirect(302, target.toString()));
      asset.script(file(_v2flyGeoip, headers: {'etag': '"asset-1"'}));
      expect(await fetchOf(entry, GeoTagKind.ip), isA<GeoFetched>());

      latest.script(ScriptedResponse.empty(404));
      latest.script(ScriptedResponse.redirect(302, target.toString()));
      asset.script(ScriptedResponse.empty(304));
      final second = await fetchOf(entry, GeoTagKind.ip);

      expect(second, isA<GeoNotModified>());
      expect(asset.requests.last.header('if-none-match'), '"asset-1"');
    });

    test('clients re-check on their own interval', () async {
      final server = await harness.extraServer();
      final url = server.url('/geoip.dat');
      server.script(file(_v2flyGeoip, headers: {'etag': '"g1"'}));
      await readsFrom(url, GeoTagKind.ip, {'ru'});
      await fetchOf(url, GeoTagKind.ip);
      final id = await harness.create();
      // Each check is the sidecar probe, then the conditional request.
      server.script(ScriptedResponse.empty(404));
      server.script(ScriptedResponse.empty(304));
      await deliver(id, _profile(geoip: url.toString(), direct: ['geoip:ru']));
      expect(server.requests, hasLength(3));

      server.script(ScriptedResponse.empty(404));
      server.script(ScriptedResponse.empty(304));
      harness.server.script(ScriptedResponse.text(200, _vless));
      valueOf(await harness.refresher().refresh(id));

      expect(server.requests, hasLength(5));
      expect(server.requests.last.header('if-none-match'), '"g1"');
    });
  });

  group(
    'The client slices your file, the user still pays for the download',
    () {
      Future<GeoAssets> sliced({
        List<int>? geoip,
        List<int>? geosite,
        Set<String> geoipTags = const {},
        Set<String> geositeTags = const {},
      }) async {
        final geoipServer = await harness.extraServer();
        final geositeServer = await harness.extraServer();
        if (geoip != null) {
          geoipServer.script(file(geoip));
          await readsFrom(
            geoipServer.url('/geoip.dat'),
            GeoTagKind.ip,
            geoipTags,
          );
          await fetchOf(geoipServer.url('/geoip.dat'), GeoTagKind.ip);
        }
        if (geosite != null) {
          geositeServer.script(file(geosite));
          await readsFrom(
            geositeServer.url('/geosite.dat'),
            GeoTagKind.site,
            geositeTags,
          );
          await fetchOf(geositeServer.url('/geosite.dat'), GeoTagKind.site);
        }
        return valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              if (geoip != null)
                GeoFileTags(
                  url: geoipServer.url('/geoip.dat').toString(),
                  tags: geoipTags,
                ),
            ],
            geositeFiles: [
              if (geosite != null)
                GeoFileTags(
                  url: geositeServer.url('/geosite.dat').toString(),
                  tags: geositeTags,
                ),
            ],
          ),
        );
      }

      test('it keeps only the lists your rules name, and discards the rest '
          'before they reach the engine', () async {
        final assets = await sliced(
          geoip: _v2flyGeoip,
          geosite: _v2flyGeosite,
          geoipTags: {'ru'},
          geositeTags: {'category-ru'},
        );

        final geoip = p.join(assets.directory, 'geoip.dat');
        final geosite = p.join(assets.directory, 'geosite.dat');
        expect(tagsIn(geoip, GeoTagKind.ip), {'ru', 'cn'});
        expect(tagsIn(geosite, GeoTagKind.site), {'category-ru', 'cn'});
        expect(File(geoip).lengthSync(), lessThan(_v2flyGeoip.length));
        expect(File(geosite).lengthSync(), lessThan(_v2flyGeosite.length));
      });

      test('cn is always kept or synthesised, whatever your rules say, in both '
          'halves', () async {
        final assets = await sliced(
          geoip: _v2flyGeoip,
          geosite: _v2flyGeosite,
          geoipTags: {'us'},
          geositeTags: {'category-ru'},
        );

        expect(tagsIn(p.join(assets.directory, 'geoip.dat'), GeoTagKind.ip), {
          'us',
          'cn',
        });
        expect(
          tagsIn(p.join(assets.directory, 'geosite.dat'), GeoTagKind.site),
          {'category-ru', 'cn'},
        );
      });

      test(
        'a rule set naming nothing the file holds still carries cn',
        () async {
          final assets = await sliced(geoip: _renamedGeoip, geoipTags: {'ru'});

          expect(tagsIn(p.join(assets.directory, 'geoip.dat'), GeoTagKind.ip), {
            'cn',
          });
        },
      );

      test('slicing does not save the download: the whole file crosses the '
          'wire', () async {
        final server = await harness.extraServer();
        server.script(file(_v2flyGeoip));

        final result = await fetchOf(server.url('/geoip.dat'), GeoTagKind.ip);

        expect(result, isA<GeoFetched>());
        expect(
          (await sourceOf(server.url('/geoip.dat'))).upstreamBytes,
          _v2flyGeoip.length,
        );
      });

      test('the client never keeps a .dat whole', () async {
        await sliced(geoip: _v2flyGeoip, geoipTags: {'ru'});

        final kept = [
          for (final entry in cache.listSync(recursive: true))
            if (entry is File) entry.lengthSync(),
        ];
        expect(kept, isNotEmpty);
        expect(kept.every((length) => length < _v2flyGeoip.length), isTrue);
      });
    },
  );

  group('Files over 150 MB are refused', () {
    // A server that sends the headers and then nothing, so a client that
    // judges the size has to do it from `Content-Length` alone.
    Future<(HttpServer, Uri)> headersOnly(int declared) async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      unawaited(
        server.forEach((request) async {
          request.response
            ..statusCode = 200
            ..contentLength = declared
            ..add([0]);
          await request.response.flush();
        }),
      );
      addTearDown(() => server.close(force: true));
      return (
        server,
        Uri(
          scheme: 'http',
          host: '127.0.0.1',
          port: server.port,
          path: '/g.dat',
        ),
      );
    }

    test('the ceiling is 150 MB', () {
      expect(maximumGeoBytes, 150 * 1024 * 1024);
    });

    test('a file of exactly the ceiling is taken, and one byte over is '
        'refused', () async {
      final server = await harness.extraServer();
      server.script(file(Uint8List(maximumGeoBytes)));
      server.script(file(Uint8List(maximumGeoBytes + 1)));

      final at = await download(server.url());
      final over = await download(server.url());

      expect(at, isA<GeoHttpDownloaded>());
      expect((at as GeoHttpDownloaded).bytes, maximumGeoBytes);
      expect(over, isA<GeoHttpTooLarge>());
    });

    test('Content-Length is checked before the body is read', () async {
      final (_, url) = await headersOnly(maximumGeoBytes + 5);

      final result = await download(url);

      expect(result, isA<GeoHttpTooLarge>());
      expect((result as GeoHttpTooLarge).bytes, maximumGeoBytes + 5);
    });

    test('a response that omits it is read until the ceiling is passed, '
        'then abandoned', () async {
      final server = await harness.extraServer();
      server.script(
        ScriptedResponse(
          status: 200,
          body: Uint8List(maximumGeoBytes + 1024),
          chunked: true,
        ),
      );

      final result = await download(server.url());

      expect(result, isA<GeoHttpTooLarge>());
      expect((result as GeoHttpTooLarge).bytes, greaterThan(maximumGeoBytes));
    });

    test('a chunked response is not a way around the limit', () async {
      final server = await harness.extraServer();
      server.script(
        ScriptedResponse(
          status: 200,
          body: Uint8List(maximumGeoBytes + 1),
          chunked: true,
        ),
      );

      expect(await download(server.url()), isA<GeoHttpTooLarge>());
    });

    test('the client does not load the file, and records which file was '
        'refused and its size', () async {
      final (_, url) = await headersOnly(maximumGeoBytes + 1);

      final result = await fetchOf(url, GeoTagKind.ip);

      expect(result, isA<GeoRefusedTooLarge>());
      expect((result as GeoRefusedTooLarge).bytes, maximumGeoBytes + 1);
      final source = await sourceOf(url);
      expect(source.refusedTooLarge, isTrue);
      expect(source.upstreamBytes, maximumGeoBytes + 1);
      expect(source.sha256, isNull);
      expect(blobFiles(), 0);
      expect(await geo.tags(source.id), isEmpty);
    });

    test(
      'the limit is per file: a pair is judged one file at a time',
      () async {
        final (_, refusedUrl) = await headersOnly(maximumGeoBytes + 1);
        final server = await harness.extraServer();
        server.script(file(_v2flyGeosite));

        await fetchOf(refusedUrl, GeoTagKind.ip);
        await fetchOf(server.url('/geosite.dat'), GeoTagKind.site);

        expect((await sourceOf(refusedUrl)).refusedTooLarge, isTrue);
        final taken = await sourceOf(server.url('/geosite.dat'));
        expect(taken.refusedTooLarge, isFalse);
        expect(taken.sha256, isNotNull);
      },
    );

    test('a file the provider shrinks below the ceiling is taken on the next '
        'fetch', () async {
      final server = await harness.extraServer();
      final url = server.url('/geoip.dat');
      server.script(
        ScriptedResponse(
          status: 200,
          body: Uint8List(maximumGeoBytes + 1),
          chunked: true,
        ),
      );
      server.script(file(_v2flyGeoip));

      expect(await fetchOf(url, GeoTagKind.ip), isA<GeoRefusedTooLarge>());
      expect((await sourceOf(url)).refusedTooLarge, isTrue);
      expect(await fetchOf(url, GeoTagKind.ip), isA<GeoFetched>());

      expect((await sourceOf(url)).refusedTooLarge, isFalse);
    });
  });
}
