// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/utils/untrusted_input.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/server_display_name.dart';
import 'package:glitch/data/server_choice.dart';

import '../../support/fixtures.dart';

void main() {
  group('the best ping of a provider', () {
    test('is the lowest that was measured', () {
      expect(
        bestPingOf([
          savedServer(1, 'A').copyWith(lastPingMs: const Value(320)),
          savedServer(2, 'B').copyWith(lastPingMs: const Value(87)),
          savedServer(3, 'C'),
        ]),
        87,
      );
    });

    test('is none when no server was measured', () {
      expect(bestPingOf([savedServer(1, 'A')]), isNull);
    });

    test('leaves out a failed measurement', () {
      expect(
        bestPingOf([savedServer(1, 'A').copyWith(lastPingMs: const Value(-1))]),
        isNull,
      );
    });
  });

  group('the servers of a provider by ping', () {
    test('put the fastest first and a server never measured last', () {
      final ranked = serversByPing([
        savedServer(1, 'A'),
        savedServer(2, 'B').copyWith(lastPingMs: const Value(720)),
        savedServer(3, 'C').copyWith(lastPingMs: const Value(87)),
      ]);

      expect([for (final server in ranked) server.name], ['C', 'B', 'A']);
    });

    test('put a server whose ping failed after one never measured', () {
      final ranked = serversByPing([
        savedServer(1, 'A').copyWith(lastPingMs: const Value(-1)),
        savedServer(2, 'B'),
        savedServer(3, 'C').copyWith(lastPingMs: const Value(87)),
      ]);

      expect([for (final server in ranked) server.name], ['C', 'B', 'A']);
    });

    test('keep the stored order between two with the same ping', () {
      final ranked = serversByPing([
        savedServer(1, 'A').copyWith(lastPingMs: const Value(87)),
        savedServer(2, 'B').copyWith(lastPingMs: const Value(87)),
      ]);

      expect([for (final server in ranked) server.name], ['A', 'B']);
    });
  });

  group('the name a server is drawn under', () {
    test('has no format or control characters', () {
      final server = savedServer(1, 'Ams\u200bter\u202edam\u0007');

      expect(serverDisplayName(server), 'Amsterdam');
    });

    test('falls back to the host and port when nothing is left', () {
      final server = savedServer(1, '\u200b\u202e');

      expect(
        serverDisplayName(server),
        '\u200b\u202e.example.com:443'.replaceAll(RegExp('[\u200b\u202e]'), ''),
      );
    });
  });

  group('a search', () {
    final server = savedServer(
      1,
      'Amsterdam 1',
      countryCode: 'nl',
    ).copyWith(transport: const Value('xhttp'));

    test('matches the name in any case', () {
      expect(serverMatchesQuery(server, queryWords('amsterdam')), isTrue);
    });

    test('reads the stored name and the drawn one', () {
      final hidden = savedServer(1, 'Ams\u200bter\u202edam');

      expect(serverMatchesQuery(hidden, queryWords('ams\u200bter')), isTrue);
      expect(serverMatchesQuery(hidden, queryWords('amsterdam')), isTrue);
    });

    test('matches the protocol, the transport and the country', () {
      expect(
        serverMatchesQuery(server, queryWords(ServerProtocol.vless.label)),
        isTrue,
      );
      expect(serverMatchesQuery(server, queryWords('xhttp')), isTrue);
      expect(serverMatchesQuery(server, queryWords('nl')), isTrue);
    });

    test('needs every word to match', () {
      expect(serverMatchesQuery(server, queryWords('amsterdam xhttp')), isTrue);
      expect(
        serverMatchesQuery(server, queryWords('amsterdam hysteria2')),
        isFalse,
      );
    });

    test('matches everything when it is empty', () {
      expect(serverMatchesQuery(server, queryWords('  ')), isTrue);
    });

    test('matches a name too long to draw whole by what is drawn', () {
      final long = savedServer(2, 'a' * (maximumDisplayedText + 4));

      expect(
        serverMatchesQuery(long, queryWords(serverDisplayName(long))),
        isTrue,
      );
    });

    test('builds what a server is searched by once, and again for a renamed '
        'one', () {
      var built = 0;
      onServerSearchText = () => built++;
      addTearDown(() => onServerSearchText = null);
      final stored = savedServer(2, 'Rotterdam');

      expect(serverMatchesQuery(stored, queryWords('rotterdam')), isTrue);
      expect(serverMatchesQuery(stored, queryWords('vless')), isTrue);
      expect(built, 1);

      final renamed = stored.copyWith(name: 'Utrecht');
      expect(serverMatchesQuery(renamed, queryWords('utrecht')), isTrue);
      expect(serverMatchesQuery(renamed, queryWords('rotterdam')), isFalse);
      expect(built, 2);
    });
  });

  group('the usage of a subscription', () {
    test('is its traffic against its cap', () {
      final usage = usageOf(
        subscriptionWithProvider(
          trafficUp: 1,
          trafficDown: 2,
          trafficTotal: 10,
        ),
      );

      expect((usage.used, usage.total), (3, 10));
    });

    test('has no cap for a subscription that hides its traffic', () {
      final usage = usageOf(
        subscriptionWithProvider(
          hideTraffic: true,
          trafficUp: 1,
          trafficTotal: 10,
        ),
      );

      expect(usage.metered, isFalse);
    });

    test('has no cap for a provider without a subscription', () {
      expect(usageOf(null).metered, isFalse);
    });
  });
}
