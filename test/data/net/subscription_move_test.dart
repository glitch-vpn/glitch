// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/utils/untrusted_input.dart';
import 'package:glitch_vpn/data/net/subscription_move.dart';

// What a provider's `new-url` or `new-domain` comes to before the user is asked:
// judged against the stored address, offered once per target, and stored only
// by `applyMove`. Every address is made up.
const _stored = 'https://panel.example.com/sub/token';
const _moved = 'https://moved.example.com/sub/token';

MoveProposal? _judge(PendingMove move, {String stored = _stored}) =>
    judgeMove(storedUrl: stored, move: move);

void main() {
  group('judging a move', () {
    test('a new address is offered whole', () {
      final proposal = _judge(const PendingMove(newUrl: _moved))!;

      expect(proposal.target, _moved);
      expect(proposal.maskedTarget, 'https://moved.example.com/********');
      expect(proposal.maskedCurrent, 'https://panel.example.com/********');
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

    test('an http target is offered with the insecure warning', () {
      final proposal =
          _judge(const PendingMove(newUrl: 'http://moved.example.com/sub'))!;

      expect(proposal.warning, isNotNull);
      expect(proposal.refused, isFalse);
    });

    test('a local target under a public address is refused, not dropped', () {
      for (final target in const [
        'http://192.168.1.20/sub',
        'https://localhost/sub',
        'http://10.0.0.5:8080/sub',
        'http://[::1]/sub',
        'http://printer.local/sub',
      ]) {
        final proposal = _judge(PendingMove(newUrl: target));

        expect(proposal?.refused, isTrue, reason: target);
      }
    });

    test('a local new domain under a public address is refused', () {
      final proposal = _judge(const PendingMove(newDomain: '192.168.1.20'));

      expect(proposal?.refused, isTrue);
    });

    test('a local target under a local address is offered, with the mark', () {
      final proposal =
          _judge(
            const PendingMove(newUrl: 'http://192.168.1.21/sub'),
            stored: 'http://192.168.1.20/sub',
          )!;

      expect(proposal.refused, isFalse);
      expect(proposal.warning, SubscriptionAddressWarning.insecure);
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

    setUp(() => offers = MoveOffers());
    tearDown(() => offers.dispose());

    test('a move is offered once the response names it', () {
      offers.consider(1, _stored, const PendingMove(newUrl: _moved));

      expect(offers.next?.providerId, 1);
      expect(offers.next?.proposal.target, _moved);
    });

    test('a target the user kept is not offered again', () {
      offers.consider(1, _stored, const PendingMove(newUrl: _moved));
      offers.keep(1);

      offers.consider(1, _stored, const PendingMove(newUrl: _moved));

      expect(offers.next, isNull);
    });

    test('another target after a keep is offered', () {
      offers.consider(1, _stored, const PendingMove(newUrl: _moved));
      offers.keep(1);

      offers.consider(
        1,
        _stored,
        const PendingMove(newUrl: 'https://third.example.com/sub'),
      );

      expect(offers.next?.proposal.target, 'https://third.example.com/sub');
    });

    test('a keep holds for its own subscription only', () {
      offers.consider(1, _stored, const PendingMove(newUrl: _moved));
      offers.keep(1);

      offers.consider(2, _stored, const PendingMove(newUrl: _moved));

      expect(offers.next?.providerId, 2);
    });

    test('a response with no move withdraws one that waits', () {
      offers.consider(1, _stored, const PendingMove(newUrl: _moved));

      offers.consider(1, _stored, null);

      expect(offers.next, isNull);
    });

    test('a target that is not to be offered never waits', () {
      offers.consider(1, _stored, const PendingMove(newUrl: 'ftp://x.example'));

      expect(offers.next, isNull);
    });

    test('a local target waits as a refusal', () {
      offers.consider(
        1,
        _stored,
        const PendingMove(newUrl: 'http://192.168.1.20/sub'),
      );

      expect(offers.next?.proposal.refused, isTrue);
    });

    test('the same target arriving twice announces once', () async {
      final seen = <MoveOffer?>[];
      final subscription = offers.watch().listen(seen.add);
      await pumpEventQueue();

      offers.consider(1, _stored, const PendingMove(newUrl: _moved));
      offers.consider(1, _stored, const PendingMove(newUrl: _moved));
      await pumpEventQueue();
      await subscription.cancel();

      expect(seen.map((offer) => offer?.providerId), [null, 1]);
    });
  });
}
