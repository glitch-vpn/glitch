// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../../core/utils/open_url.dart';
import '../../../data/net/no_servers.dart';
import '../../../data/repositories/subscription_repository.dart';

/// The one step that works from a reason a subscription has no servers.
sealed class NoServersStep {
  const NoServersStep();
}

/// Ask the same address again.
final class FetchAgain extends NoServersStep {
  const FetchAgain();
}

/// The address cannot supply a subscription.
final class PasteAnotherLink extends NoServersStep {
  const PasteAnotherLink();
}

enum ProviderPage { account, renew, support }

/// Only the provider can help, on [page] at [address].
final class OpenProviderPage extends NoServersStep {
  const OpenProviderPage(this.page, this.address);

  final ProviderPage page;
  final String address;
}

/// The provider's support address where [reason] is the provider's to settle,
/// for a television to show as text: it has no browser to open it in.
String? supportAddressFor(
  NoServersReason reason,
  SubscriptionWithProvider? subscription,
) {
  final support = subscription?.supportUrl;
  return switch (reason) {
    NoServersReason.offline ||
    NoServersReason.unreachable ||
    NoServersReason.tooLarge ||
    NoServersReason.providerDown ||
    NoServersReason.noSubscription => null,
    NoServersReason.deviceLimit ||
    NoServersReason.paymentRequired ||
    NoServersReason.ended ||
    NoServersReason.trafficUsed ||
    NoServersReason.refused ||
    NoServersReason.insecureRedirect ||
    NoServersReason.unreadable ||
    NoServersReason.empty => opensInBrowser(support) ? support : null,
  };
}

/// The step from [reason]. A provider that gave no address a browser opens
/// leaves trying again; [unopened] are the ones it failed to. Support stands in
/// for renewal under that name only where the provider gave no other page: after
/// a page that did not open, the same name would read as no answer.
NoServersStep noServersStepFor(
  NoServersReason reason,
  SubscriptionWithProvider? subscription, {
  Set<String> unopened = const {},
}) {
  final account = subscription?.webPageUrl;
  final support = subscription?.supportUrl;
  final pages = switch (reason) {
    NoServersReason.offline ||
    NoServersReason.unreachable ||
    NoServersReason.tooLarge ||
    NoServersReason.providerDown => const <(ProviderPage, String?)>[],
    NoServersReason.refused ||
    NoServersReason.insecureRedirect ||
    NoServersReason.noSubscription => null,
    NoServersReason.deviceLimit => [
      (ProviderPage.account, account),
      (ProviderPage.support, support),
    ],
    NoServersReason.paymentRequired ||
    NoServersReason.ended ||
    NoServersReason.trafficUsed => [
      (ProviderPage.renew, account),
      (
        unopened.contains(account) ? ProviderPage.support : ProviderPage.renew,
        support,
      ),
    ],
    NoServersReason.unreadable || NoServersReason.empty => [
      (ProviderPage.support, support),
      (ProviderPage.account, account),
    ],
  };
  if (pages == null) return const PasteAnotherLink();
  for (final (page, address) in pages) {
    if (address != null &&
        opensInBrowser(address) &&
        !unopened.contains(address)) {
      return OpenProviderPage(page, address);
    }
  }
  return const FetchAgain();
}
