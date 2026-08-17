// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/routing_delivery.dart';
import 'package:glitch_vpn/data/sources/routing_profile.dart';

import '../../support/results.dart';
import '../../support/routing_fixtures.dart';

/// The `happ://routing/onadd/` payload of `docs/happ/routing.md`, verbatim.
/// Decodes to a legacy profile named `test`.
const _happBase64 =
    'ewogICAgIk5hbWUiOiAidGVzdCIsCiAgICAiR2xvYmFsUHJveHkiOiAidHJ1ZSIsCiAgICAi'
    'UmVtb3RlRG5zIjogIiIsCiAgICAiRG9tZXN0aWNEbnMiOiAiIiwKICAgICJHZW9pcHVybCI6'
    'ICIiLAogICAgIkdlb3NpdGV1cmwiOiAiIiwKICAgICJEbnNIb3N0cyI6IHt9LAogICAgIkRp'
    'cmVjdFNpdGVzIjogW10sCiAgICAiRGlyZWN0SXAiOiBbXSwKICAgICJQcm94eVNpdGVzIjog'
    'W10sCiAgICAiUHJveHlJcCI6IFtdLAogICAgIkJsb2NrU2l0ZXMiOiBbXSwKICAgICJCbG9j'
    'a0lwIjogW10sCiAgICAiRG9tYWluU3RyYXRlZ3kiOiAiQXNJcyIKfQ==';

void main() {
  group('a routing carrier', () {
    test('unwraps a bare base64 header body to JSON', () {
      final json = routingPayloadFrom(nativeRoutingBase64);
      expect(json, isNotNull);
      expect(jsonDecode(json!), isA<Map<String, Object?>>());
    });

    test('unwraps already-decoded JSON unchanged', () {
      const json = '{"name": "x", "proxy": ["example.com"]}';
      expect(routingPayloadFrom(json), json);
    });

    test('peels a glitchvpn routing/add link', () {
      final json = routingPayloadFrom(
        'glitchvpn://routing/add/$nativeRoutingBase64',
      );
      expect(valueOf(parseRoutingProfile(json!)).name, 'example-rules');
    });

    test('peels a happ routing/onadd link', () {
      final json = routingPayloadFrom('happ://routing/onadd/$_happBase64');
      final content = valueOf(parseRoutingProfile(json!));
      expect(content.name, 'test');
      expect(content.domainStrategy, 'asis');
      expect(content.rules, isEmpty);
    });

    test('peels an incy routing/add link', () {
      final json = routingPayloadFrom(
        'incy://routing/add/$nativeRoutingBase64',
      );
      expect(valueOf(parseRoutingProfile(json!)).name, 'example-rules');
    });

    test('peels the link INCY sends with no scheme at all', () {
      for (final action in const ['add', 'onadd']) {
        final json = routingPayloadFrom(
          '://routing/$action/$nativeRoutingBase64',
        );
        expect(valueOf(parseRoutingProfile(json!)).name, 'example-rules');
      }
    });

    test('a full base64 profile survives the whole round trip', () {
      const profile = '{"name": "wrapped", "proxy": ["example.com"]}';
      final wrapped = base64.encode(utf8.encode(profile));
      final content = valueOf(
        parseRoutingProfile(routingPayloadFrom(wrapped)!),
      );
      expect(content.name, 'wrapped');
      expect(content.rules.single.value, 'example.com');
    });

    test('a non-routing deep link carries nothing', () {
      expect(
        routingPayloadFrom('glitchvpn://add/https://sub.example.com/token'),
        isNull,
      );
      expect(routingPayloadFrom('vless://uuid@host.example.com:443'), isNull);
    });

    test('plain text and an empty string carry nothing', () {
      expect(routingPayloadFrom('https://example.com'), isNull);
      expect(routingPayloadFrom('   '), isNull);
    });
  });
}
