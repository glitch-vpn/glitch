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

String? _json(String raw) => switch (routingDeliveryFrom(raw)) {
  RoutingProfileDelivered(:final json) => json,
  RoutingProfileAt() || RoutingWithdrawn() || null => null,
};

void main() {
  group('a routing carrier', () {
    test('unwraps a bare base64 header body to JSON', () {
      final json = _json(nativeRoutingBase64);
      expect(json, isNotNull);
      expect(jsonDecode(json!), isA<Map<String, Object?>>());
    });

    test('unwraps already-decoded JSON unchanged', () {
      const json = '{"name": "x", "proxy": ["example.com"]}';
      expect(_json(json), json);
    });

    test('peels a glitchvpn routing/add link', () {
      final json = _json('glitchvpn://routing/add/$nativeRoutingBase64');
      expect(valueOf(parseRoutingProfile(json!)).name, 'example-rules');
    });

    test('peels a happ routing/onadd link', () {
      final json = _json('happ://routing/onadd/$_happBase64');
      expect((jsonDecode(json!) as Map<String, Object?>)['Name'], 'test');
      // The documented example sets no rule, so it is not a profile to apply.
      expect(failureOf(parseRoutingProfile(json)), isA<RoutingProfileEmpty>());
    });

    test('peels an incy routing/add link', () {
      final json = _json('incy://routing/add/$nativeRoutingBase64');
      expect(valueOf(parseRoutingProfile(json!)).name, 'example-rules');
    });

    test('peels the link INCY sends with no scheme at all', () {
      for (final action in const ['add', 'onadd']) {
        final json = _json('://routing/$action/$nativeRoutingBase64');
        expect(valueOf(parseRoutingProfile(json!)).name, 'example-rules');
      }
    });

    test('a full base64 profile survives the whole round trip', () {
      const profile = '{"name": "wrapped", "proxy": ["example.com"]}';
      final wrapped = base64.encode(utf8.encode(profile));
      final content = valueOf(parseRoutingProfile(_json(wrapped)!));
      expect(content.name, 'wrapped');
      expect(content.rules.single.value, 'example.com');
    });

    test('a non-routing deep link carries nothing', () {
      expect(
        routingDeliveryFrom('glitchvpn://add/https://sub.example.com/token'),
        isNull,
      );
      expect(routingDeliveryFrom('vless://uuid@host.example.com:443'), isNull);
    });

    test('reads autorouting as an address to fetch, not a payload', () {
      for (final action in const ['add', 'onadd']) {
        expect(
          routingDeliveryFrom('incy://autorouting/$action/https://p.example/r'),
          isA<RoutingProfileAt>().having(
            (d) => d.url,
            'url',
            'https://p.example/r',
          ),
          reason: action,
        );
      }
      expect(
        routingDeliveryFrom('://autorouting/add/https://p.example/r'),
        isA<RoutingProfileAt>(),
      );
    });

    test('autorouting with no address carries nothing', () {
      expect(routingDeliveryFrom('incy://autorouting/add/'), isNull);
      expect(routingDeliveryFrom('incy://autorouting/add/   '), isNull);
    });

    test('reads the bare off value as a withdrawal', () {
      for (final raw in const ['off', 'OFF', '  off  ']) {
        expect(routingDeliveryFrom(raw), isA<RoutingWithdrawn>(), reason: raw);
      }
    });

    test('reads routing/off as the same withdrawal, scheme or none', () {
      expect(
        routingDeliveryFrom('happ://routing/off'),
        isA<RoutingWithdrawn>(),
      );
      expect(routingDeliveryFrom('://routing/off'), isA<RoutingWithdrawn>());
    });

    test('plain text and an empty string carry nothing', () {
      expect(routingDeliveryFrom('https://example.com'), isNull);
      expect(routingDeliveryFrom('   '), isNull);
    });
  });
}
