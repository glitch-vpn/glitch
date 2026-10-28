// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/utils/untrusted_input.dart';
import 'package:glitch_vpn/data/net/address_policy.dart';
import 'package:glitch_vpn/data/net/subscription_move.dart';

// What a provider's `new-url` or `new-domain` comes to before the user is asked:
// judged against the stored address and the fetch that named it, and offered at
// most once per subscription. Every address is made up.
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

MoveProposal? _judge(
  PendingMove move, {
  String stored = _stored,
  NamingSource? source,
}) =>
    judgeMove(storedUrl: stored, move: move, source: source ?? _fetch(stored));

void main() {
  group('judging a move', () {
    test('a new address is offered whole', () {
      final proposal = _judge(const PendingMove(newUrl: _moved))!;

      expect(proposal.target, _moved);
      expect(proposal.maskedCurrent, 'https://panel.example.com/********');
      expect(proposal.maskedTarget, 'https://moved.example.com/********');
      expect(proposal.warning, isNull);
      expect(proposal.refused, isFalse);
    });

    test('a new domain replaces only the host and keeps the rest', () {
      final proposal =
          _judge(
            const PendingMove(newDomain: 'moved.example.com'),
            stored: 'https://panel.example.com:8443/sub/token?x=1',
          )!;

      expect(proposal.target, 'https://moved.example.com:8443/sub/token?x=1');
    });

    test('a new address wins when both are named', () {
      final proposal =
          _judge(
            const PendingMove(newUrl: _moved, newDomain: 'other.example.com'),
          )!;

      expect(proposal.target, _moved);
    });

    test('an https stored address and host arrive unflagged', () {
      expect(
        _judge(const PendingMove(newUrl: _moved))!.arrivedOverHttp,
        isFalse,
      );
    });

    test('an http stored address is offered, flagged', () {
      const stored = 'http://panel.example.com/sub';
      final http = _fetch(stored);

      for (final move in const [
        PendingMove(newUrl: _moved),
        PendingMove(newUrl: 'http://moved.example.com/sub'),
        PendingMove(newDomain: 'moved.example.com'),
      ]) {
        final proposal = _judge(move, stored: stored, source: http);

        expect(proposal, isNotNull, reason: '${move.newUrl}');
        expect(proposal!.arrivedOverHttp, isTrue);
        expect(proposal.refused, isFalse);
      }
    });

    test('an https hop leaves an http target of an http address refused', () {
      const stored = 'http://panel.example.com/sub';
      final hopped = _fetch(stored, https: true);

      expect(
        _judge(
          const PendingMove(newUrl: 'http://moved.example.com/sub'),
          stored: stored,
          source: hopped,
        ),
        isNull,
      );
      expect(
        _judge(
          const PendingMove(newUrl: _moved),
          stored: stored,
          source: hopped,
        )?.arrivedOverHttp,
        isTrue,
      );
    });

    test('an https address answered by an http fallback host is flagged', () {
      // The stored address still holds the target to https.
      final fallback = NamingSource(
        Uri.parse('http://fallback.example.com/sub'),
        everyHopOnUsersNetwork: false,
        anyHopHttps: false,
      );

      expect(
        _judge(
          const PendingMove(newUrl: _moved),
          source: fallback,
        )?.arrivedOverHttp,
        isTrue,
      );
      expect(
        _judge(
          const PendingMove(newUrl: 'http://moved.example.com/sub'),
          source: fallback,
        ),
        isNull,
      );
    });

    test('a local target over http is still refused', () {
      const stored = 'http://panel.example.com/sub';

      final proposal = _judge(
        const PendingMove(newUrl: 'http://192.168.1.20/sub'),
        stored: stored,
        source: _fetch(stored),
      );

      expect(proposal?.refused, isTrue);
      expect(proposal?.arrivedOverHttp, isTrue);
    });

    test('an http target is not offered over an https fetch', () {
      expect(
        _judge(const PendingMove(newUrl: 'http://moved.example.com/sub')),
        isNull,
      );
    });

    test('a local target under a public address is refused, not dropped', () {
      for (final target in const [
        'http://192.168.1.20/sub',
        'https://localhost/sub',
        'https://10.0.0.5:8080/sub',
        'https://[::1]/sub',
        'https://printer.local/sub',
      ]) {
        final proposal = _judge(PendingMove(newUrl: target));

        expect(proposal?.refused, isTrue, reason: target);
      }
    });

    test('a local new domain under a public address is refused', () {
      final proposal = _judge(const PendingMove(newDomain: '192.168.1.20'));

      expect(proposal?.refused, isTrue);
    });

    test('a local target is offered under a local address, with a warning', () {
      final proposal =
          _judge(
            const PendingMove(newUrl: 'https://192.168.1.21/sub'),
            stored: _localStored,
            source: _fetch(_localStored, onUsersNetwork: true),
          )!;

      expect(proposal.refused, isFalse);
      expect(proposal.warning, SubscriptionAddressWarning.local);
    });

    test('a local origin that redirected out cannot name a local target', () {
      final proposal = _judge(
        const PendingMove(newUrl: 'https://192.168.1.99/admin'),
        stored: _localStored,
        source: NamingSource(
          Uri.parse(_localStored),
          everyHopOnUsersNetwork: false,
          anyHopHttps: true,
        ),
      );

      expect(proposal?.refused, isTrue);
    });

    test('a fallback host that answered is judged as the origin', () {
      // The stored address is local but the host that answered, a public
      // fallback, names a local target.
      final proposal = _judge(
        const PendingMove(newUrl: 'https://192.168.1.99/admin'),
        stored: _localStored,
        source: NamingSource(
          Uri.parse('https://fallback.example.com/sub'),
          everyHopOnUsersNetwork: false,
          anyHopHttps: false,
        ),
      );

      expect(proposal?.refused, isTrue);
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

    test('the stored address itself, or an unreadable one, offers nothing', () {
      expect(_judge(const PendingMove(newUrl: _stored)), isNull);
      expect(_judge(const PendingMove(newDomain: 'panel.example.com')), isNull);
      expect(
        _judge(const PendingMove(newUrl: _moved), stored: 'not an address'),
        isNull,
      );
    });
  });

  group('the moves waiting for an answer', () {
    late MoveOffers offers;

    void consider(int providerId, PendingMove? move) =>
        offers.consider(providerId, _stored, move, _fetch(_stored));

    setUp(() => offers = MoveOffers());
    tearDown(() => offers.dispose());

    test('a move is offered once the response names it', () {
      consider(1, const PendingMove(newUrl: _moved));

      expect(offers.next?.providerId, 1);
      expect(offers.next?.proposal.target, _moved);
      expect(offers.pendingFor(1)?.target, _moved);
    });

    test('nothing more is offered for a subscription the user kept', () {
      consider(1, const PendingMove(newUrl: _moved));
      offers.keep(1);

      consider(1, const PendingMove(newUrl: _moved));
      expect(offers.next, isNull);

      consider(1, const PendingMove(newUrl: 'https://third.example.com/sub'));
      expect(offers.next, isNull);
    });

    test('a keep holds for its own subscription only', () {
      consider(1, const PendingMove(newUrl: _moved));
      offers.keep(1);

      consider(2, const PendingMove(newUrl: _moved));

      expect(offers.next?.providerId, 2);
    });

    test('a response with no move withdraws one that waits', () {
      consider(1, const PendingMove(newUrl: _moved));

      consider(1, null);

      expect(offers.next, isNull);
    });

    test(
      'a later response naming another address replaces the waiting one',
      () {
        consider(1, const PendingMove(newUrl: _moved));

        consider(1, const PendingMove(newUrl: 'https://third.example.com/sub'));

        expect(offers.pendingFor(1)?.target, 'https://third.example.com/sub');
      },
    );

    test('a target that is not to be offered never waits', () {
      consider(1, const PendingMove(newUrl: 'ftp://x.example'));

      expect(offers.next, isNull);
    });

    test('a local target waits as a refusal', () {
      consider(1, const PendingMove(newUrl: 'https://192.168.1.20/sub'));

      expect(offers.next?.proposal.refused, isTrue);
    });

    test('a move over http waits flagged', () {
      offers.consider(
        1,
        'http://panel.example.com/sub',
        const PendingMove(newUrl: _moved),
        _fetch('http://panel.example.com/sub'),
      );

      expect(offers.next?.proposal.arrivedOverHttp, isTrue);
    });

    test('the same target arriving twice announces once', () async {
      final seen = <MoveOffer?>[];
      final subscription = offers.watch().listen(seen.add);
      await pumpEventQueue();

      consider(1, const PendingMove(newUrl: _moved));
      consider(1, const PendingMove(newUrl: _moved));
      await pumpEventQueue();
      await subscription.cancel();

      expect(seen.map((offer) => offer?.providerId), [null, 1]);
    });
  });
}
