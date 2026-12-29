// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/features/home/application/no_servers_step.dart';

import '../../support/fixtures.dart';

const _account = 'https://spellbox.io/account';
const _support = 'https://t.me/spellbox_support';

void main() {
  final both = subscriptionWithProvider(
    webPageUrl: _account,
    supportUrl: _support,
  );

  Matcher opens(ProviderPage page, String address) => isA<OpenProviderPage>()
      .having((step) => step.page, 'page', page)
      .having((step) => step.address, 'address', address);

  test('each reason has the step that works from it', () {
    final steps = {
      NoServersReason.offline: isA<FetchAgain>(),
      NoServersReason.tooLarge: isA<FetchAgain>(),
      NoServersReason.unreachable: isA<FetchAgain>(),
      NoServersReason.providerDown: isA<FetchAgain>(),
      NoServersReason.deviceLimit: opens(ProviderPage.account, _account),
      NoServersReason.noSubscription: isA<PasteAnotherLink>(),
      NoServersReason.trafficUsed: opens(ProviderPage.renew, _account),
      NoServersReason.ended: opens(ProviderPage.renew, _account),
      NoServersReason.paymentRequired: opens(ProviderPage.renew, _account),
      NoServersReason.refused: isA<PasteAnotherLink>(),
      NoServersReason.insecureRedirect: isA<PasteAnotherLink>(),
      NoServersReason.unreadable: opens(ProviderPage.support, _support),
      NoServersReason.empty: opens(ProviderPage.support, _support),
    };
    expect(steps.keys, unorderedEquals(NoServersReason.values));
    for (final MapEntry(key: reason, value: step) in steps.entries) {
      expect(noServersStepFor(reason, both), step, reason: reason.name);
    }
  });

  test('the address the provider did give stands in for the other', () {
    expect(
      noServersStepFor(
        NoServersReason.ended,
        subscriptionWithProvider(supportUrl: _support),
      ),
      opens(ProviderPage.renew, _support),
    );
    expect(
      noServersStepFor(
        NoServersReason.empty,
        subscriptionWithProvider(webPageUrl: _account),
      ),
      opens(ProviderPage.account, _account),
    );
  });

  test('a page that failed to open gives way to the next, then to trying '
      'again', () {
    NoServersStep stepWithout(Set<String> unopened) =>
        noServersStepFor(NoServersReason.deviceLimit, both, unopened: unopened);

    expect(stepWithout({_account}), opens(ProviderPage.support, _support));
    expect(stepWithout({_account, _support}), isA<FetchAgain>());
  });

  test('renewal that did not open gives way to support under its own name', () {
    NoServersStep stepWithout(Set<String> unopened) =>
        noServersStepFor(NoServersReason.ended, both, unopened: unopened);

    expect(stepWithout({_account}), opens(ProviderPage.support, _support));
    expect(stepWithout({_account, _support}), isA<FetchAgain>());
  });

  test('an address no browser opens leaves trying again', () {
    for (final subscription in [
      null,
      subscriptionWithProvider(supportUrl: 'tg://resolve?domain=spellbox'),
    ]) {
      expect(
        noServersStepFor(NoServersReason.deviceLimit, subscription),
        isA<FetchAgain>(),
      );
    }
  });

  test(
    'a television shows the support address where the provider can help',
    () {
      final subscription = subscriptionWithProvider(
        supportUrl: 'https://t.me/spellbox_support',
      );
      final shown = [
        for (final reason in NoServersReason.values)
          if (supportAddressFor(reason, subscription) != null) reason,
      ];

      expect(shown, [
        NoServersReason.deviceLimit,
        NoServersReason.ended,
        NoServersReason.paymentRequired,
        NoServersReason.trafficUsed,
        NoServersReason.refused,
        NoServersReason.insecureRedirect,
        NoServersReason.unreadable,
        NoServersReason.empty,
      ]);
      expect(
        supportAddressFor(
          NoServersReason.empty,
          subscriptionWithProvider(supportUrl: 'tg://resolve?domain=example'),
        ),
        isNull,
      );
    },
  );
}
