// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/address_policy.dart';
import 'package:glitch/data/net/subscription_move.dart';

// What a provider's `new-url` or `new-domain` comes to, judged against the
// stored address and the fetch that named it. Every address is made up.
const _stored = 'https://panel.example.com/sub/token';
const _moved = 'https://moved.example.com/sub/token';
const _localStored = 'https://192.168.1.20/sub';

/// A fetch of [stored] that went nowhere else, over a public network unless
/// [onUsersNetwork] says it did not.
NamingSource _fetch(
  String stored, {
  bool onUsersNetwork = false,
  bool? https,
}) => NamingSource(
  Uri.parse(stored),
  everyHopOnUsersNetwork: onUsersNetwork,
  anyHopHttps: https ?? false,
);

String? _judge(
  PendingMove move, {
  String stored = _stored,
  NamingSource? source,
}) =>
    judgeMove(storedUrl: stored, move: move, source: source ?? _fetch(stored));

void main() {
  group('judging a move', () {
    test('a new address is taken whole', () {
      expect(_judge(const PendingMove(newUrl: _moved)), _moved);
    });

    test('a new domain replaces only the host and keeps the rest', () {
      expect(
        _judge(
          const PendingMove(newDomain: 'moved.example.com'),
          stored: 'https://panel.example.com:8443/sub/token?x=1',
        ),
        'https://moved.example.com:8443/sub/token?x=1',
      );
    });

    test('a new address wins when both are named', () {
      expect(
        _judge(
          const PendingMove(newUrl: _moved, newDomain: 'other.example.com'),
        ),
        _moved,
      );
    });

    test('an http stored address moves nowhere', () {
      const stored = 'http://panel.example.com/sub';

      for (final https in const [false, true]) {
        for (final move in const [
          PendingMove(newUrl: _moved),
          PendingMove(newUrl: 'http://moved.example.com/sub'),
          PendingMove(newDomain: 'moved.example.com'),
        ]) {
          expect(
            _judge(move, stored: stored, source: _fetch(stored, https: https)),
            isNull,
            reason: '${move.newUrl}',
          );
        }
      }
    });

    test('a name from an http fallback host moves nothing', () {
      final fallback = NamingSource(
        Uri.parse('http://fallback.example.com/sub'),
        everyHopOnUsersNetwork: false,
        anyHopHttps: false,
      );

      expect(
        _judge(const PendingMove(newUrl: _moved), source: fallback),
        isNull,
      );
    });

    test('an http target is not taken over an https fetch', () {
      expect(
        _judge(const PendingMove(newUrl: 'http://moved.example.com/sub')),
        isNull,
      );
    });

    test('a local target under a public address is dropped', () {
      for (final target in const [
        'https://localhost/sub',
        'https://10.0.0.5:8080/sub',
        'https://[::1]/sub',
        'https://printer.local/sub',
      ]) {
        expect(_judge(PendingMove(newUrl: target)), isNull, reason: target);
      }
      expect(_judge(const PendingMove(newDomain: '192.168.1.20')), isNull);
    });

    test('a local target is taken under a local address', () {
      expect(
        _judge(
          const PendingMove(newUrl: 'https://192.168.1.21/sub'),
          stored: _localStored,
          source: _fetch(_localStored, onUsersNetwork: true),
        ),
        'https://192.168.1.21/sub',
      );
    });

    test('a local origin that redirected out cannot name a local target', () {
      expect(
        _judge(
          const PendingMove(newUrl: 'https://192.168.1.99/admin'),
          stored: _localStored,
          source: NamingSource(
            Uri.parse(_localStored),
            everyHopOnUsersNetwork: false,
            anyHopHttps: true,
          ),
        ),
        isNull,
      );
    });

    test('a fallback host that answered is judged as the origin', () {
      // The stored address is local but the host that answered, a public
      // fallback, names a local target.
      expect(
        _judge(
          const PendingMove(newUrl: 'https://192.168.1.99/admin'),
          stored: _localStored,
          source: NamingSource(
            Uri.parse('https://fallback.example.com/sub'),
            everyHopOnUsersNetwork: false,
            anyHopHttps: false,
          ),
        ),
        isNull,
      );
    });

    test('a target the add field or the transport would refuse is dropped', () {
      for (final target in const [
        'ftp://moved.example.com/sub',
        'file:///etc/passwd',
        'moved.example.com/sub',
        'https:///sub',
        'https://moved.example.com/su b',
        'https://möved.example.com/sub',
        'https://１９２.168.1.1/sub',
        'javascript:alert(1)',
        '',
      ]) {
        expect(_judge(PendingMove(newUrl: target)), isNull, reason: target);
      }
      expect(
        _judge(PendingMove(newUrl: 'https://moved.example.com/${'a' * 70000}')),
        isNull,
      );
    });

    test('a host the engines would read differently is dropped', () {
      for (final target in const [
        'https://moved%2eexample.com/sub',
        'https://%31%39%32.168.1.1/sub',
        'https://moved.example.com../sub',
        'https://moved.example.com:80x/sub',
        'https://us er@moved.example.com/sub',
        'https://[::1/sub',
      ]) {
        expect(_judge(PendingMove(newUrl: target)), isNull, reason: target);
      }
    });

    test('a domain that is not a bare host is dropped', () {
      for (final domain in const [
        '',
        ' ',
        'moved.example.com:8443',
        'moved.example.com/path',
        'user@moved.example.com',
        'moved.example.com?x=1',
        'moved.example.com#x',
        'https://moved.example.com',
        '[::1]',
        'möved.example.com',
        'moved example.com',
        'moved%2eexample.com',
        'moved.example.com..',
      ]) {
        expect(_judge(PendingMove(newDomain: domain)), isNull, reason: domain);
      }
    });

    test('the stored address itself, or an unreadable one, moves nothing', () {
      expect(_judge(const PendingMove(newUrl: _stored)), isNull);
      expect(_judge(const PendingMove(newUrl: '$_stored#name')), isNull);
      expect(_judge(const PendingMove(newDomain: 'panel.example.com')), isNull);
      expect(
        _judge(const PendingMove(newUrl: _moved), stored: 'not an address'),
        isNull,
      );
    });
  });
}
