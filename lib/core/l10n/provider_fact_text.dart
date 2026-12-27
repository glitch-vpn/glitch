// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/repositories/config_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/server_choice.dart';
import '../../i18n/translations.g.dart';
import '../format/deadline.dart';
import '../format/subscription_usage.dart';
import '../format/units.dart';
import 'no_servers_text.dart';
import 'subscription_text.dart';

/// K10's one fact about a provider, in the words and the tone of its rung. The
/// provider choice of the home and of the diagnostics read it the same way.
///
/// A provider with nothing else to say is its server count; [serversToCheck],
/// given by the diagnostics where a run checks only a part, adds how many.
///
/// [countsDown] marks the count to a subscription's end, which a narrow place
/// may break into two lines.
///
/// Why a subscription has no servers goes before any other fact, unless
/// [saysWhyEmpty] is false: the page then says it itself.
({String text, DeadlineTone tone, bool countsDown}) providerFactText(
  Translations translations, {
  required ProviderWithServers group,
  required SubscriptionWithProvider? subscription,
  required DateTime now,
  int? serversToCheck,
  bool saysWhyEmpty = true,
}) {
  final labels = translations.serverSelection;
  final empty = group.servers.isEmpty;
  if (empty && !saysWhyEmpty) {
    return (
      text: labels.serverCount(n: 0),
      tone: DeadlineTone.calm,
      countsDown: false,
    );
  }
  if (subscription?.noServers case final noServers? when empty) {
    return (
      text: noServersInCountPlace(
        translations,
        noServers,
        subscription: subscription,
        now: now,
      ),
      tone: DeadlineTone.calm,
      countsDown: false,
    );
  }

  return switch (providerFact(
    expiresAt: subscription?.expiresAt,
    now: now,
    usage: usageOf(subscription),
  )) {
    ProviderTrafficEnded() => (
      text: labels.meta.trafficEnded,
      tone: DeadlineTone.danger,
      countsDown: false,
    ),
    ProviderExpiry(:final deadline) => (
      text: deadline.localized(translations.subscription, DeadlineSlot.note),
      tone: deadline.tone,
      countsDown: deadline is DeadlineCountdown,
    ),
    ProviderTraffic(:final usage, :final tone) => (
      text: _traffic(translations, usage),
      tone: switch (tone) {
        UsageTone.nearlySpent => DeadlineTone.warning,
        UsageTone.calm || UsageTone.spent => DeadlineTone.calm,
      },
      countsDown: false,
    ),
    ProviderServerCount() => (
      text:
          serversToCheck == null
              ? labels.serverCount(n: group.servers.length)
              : translations.diagnostics.serversToCheck(
                n: group.servers.length,
                checked: serversToCheck,
              ),
      tone: DeadlineTone.calm,
      countsDown: false,
    ),
  };
}

String _traffic(Translations translations, SubscriptionUsage usage) {
  final figures = formatBytesAgainst(
    usage.used,
    usage.total!,
    translations.notification.units,
  );
  return translations.serverSelection.meta.traffic(
    used: figures.used,
    limit: figures.limit,
    unit: figures.unit,
  );
}
