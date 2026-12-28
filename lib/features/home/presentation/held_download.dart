// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/data_providers.dart';
import '../../../data/net/fetch_leave.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../application/let_through_offer.dart';

/// A download of a subscription that the kill switch holds: what is said of it,
/// and the one button that leads on, the same wherever it was asked for.
@immutable
class HeldDownload {
  const HeldDownload._(
    this.title, {
    this.detail,
    required this.button,
    this.allowed,
    this.opensSetting = false,
  });

  final String title;
  final String? detail;
  final String button;

  /// What the person has allowed already, where nothing was sent; null where
  /// the press asks them.
  final Set<Uri>? allowed;

  FetchLeave? leave() => switch (allowed) {
    final origins? => FetchLeave(origins),
    null => null,
  };

  /// Whether the press opens the kill switch's row in Settings, and asks for
  /// nothing.
  final bool opensSetting;
}

/// Where a download that brought no answer stands with the kill switch, or null
/// where the subscription's own reason says why.
///
/// [origin] is the subscription's own (`letThroughOriginOf`). [held]: the kill
/// switch is why it was not asked, or why nothing answered. [last] is the leave
/// it went with, null where it went without. [offered]
/// (`letThroughOfferedProvider`): a download can be let through now; [holds]:
/// an ordinary one would be refused. [again] is the word of the button that asks
/// for it.
HeldDownload? heldDownload(
  Translations t, {
  required Uri? origin,
  required bool held,
  required bool offered,
  required bool holds,
  FetchLeave? last,
  String? again,
}) {
  final words = t.subscription.noServers;
  final letThrough = words.letThrough;
  HeldDownload retry(String title, {String? detail, Set<Uri>? allowed}) =>
      HeldDownload._(
        title,
        detail: detail,
        button: again ?? t.appUpdate.tryAgain,
        allowed: allowed,
      );

  switch (last?.end) {
    case NotLetThrough():
      return retry(letThrough.notLetThrough);
    case BrokenOff():
      return retry(letThrough.interrupted);
    case NoServiceAnswer() when offered:
      return retry(
        t.settings.killSwitch.unavailable,
        detail: words.restartComputer,
        allowed: last!.origins,
      );
    case NoServiceAnswer() || NeedsOrigin():
      break;
    case null:
      if (last != null || !held) return null;
  }

  if (!holds || offered && origin != null) return retry(words.killSwitch);
  return HeldDownload._(
    words.killSwitch,
    detail: words.connectOrTurnOff,
    button: t.settings.killSwitch.title,
    opensSetting: true,
  );
}

/// [heldDownload] of an update of [providerId] that got no answer just now:
/// refused by the kill switch, or let past it with [last].
Future<HeldDownload?> readHeldUpdate(
  ProviderContainer container,
  Translations t,
  int providerId, {
  required FetchLeave? last,
}) async {
  await container.read(fetchPassSupportedProvider.future);
  Uri? origin;
  try {
    // The store itself: a new address can be there before the lists have it.
    origin = letThroughOriginOf(
      await container
          .read(subscriptionRepositoryProvider)
          .subscriptionUrl(providerId),
    );
  } on StoreFailure {
    // Without an address there is nothing to ask leave for.
  }
  return heldDownload(
    t,
    origin: origin,
    held: true,
    offered: container.read(letThroughOfferedProvider),
    holds: container.read(windowsKillSwitchHoldsProvider),
    last: last,
  );
}
