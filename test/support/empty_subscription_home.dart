// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/subscriptions_footer.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/device_network.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'home_harness.dart';
import 'kill_switch_hold.dart';
import 'no_servers_store.dart';
import 'tablet_harness.dart';

final _now = DateTime(2026, 8, 12, 13, 5);

/// The name a subscription has before its first answer.
const emptyHost = 'spellbox.io';

/// [text] outside the table's summary of subscriptions, which repeats why one
/// has no servers.
Finder findOutsideSummary(String text) => find.byElementPredicate(
  (element) =>
      element.widget is Text &&
      (element.widget as Text).data == text &&
      element.findAncestorWidgetOfExactType<SubscriptionsFooter>() == null,
);

const offline = NoServers(NoServersReason.offline);

/// An answer that came and lists none.
const noServersInAnswer = NoServers(NoServersReason.empty);

final unreachable = NoServers(
  NoServersReason.unreachable,
  failure: const FetchFailure(FetchFailureKind.timeout),
  nextTryAt: DateTime(2026, 8, 12, 13, 9),
);

final deviceLimit = NoServers(
  NoServersReason.deviceLimit,
  providerText:
      'Device limit reached: 3 of 3. Remove a device in the bot, then update '
      'the subscription.',
  nextTryAt: DateTime(2026, 8, 12, 13, 9),
);

final refused = NoServers(
  NoServersReason.refused,
  failure: const FetchFailure(FetchFailureKind.rejected, status: 404),
  nextTryAt: DateTime(2026, 8, 12, 13, 9),
);

SubscriptionWithProvider emptySubscription(
  NoServers? noServers, {
  int providerId = 2,
}) => subscriptionWithProvider(
  providerId: providerId,
  providerName: emptyHost,
  subscriptionHost: emptyHost,
  noServers: noServers,
  lastTryAt: DateTime(2026, 8, 12, 13, 4),
  webPageUrl: 'https://$emptyHost/account',
);

/// The controller as it answers of servers that came by themselves, without a
/// store or a ping run behind it.
final arrivedOverride = homeControllerProvider.overrideWith(
  _ArrivingController.new,
);

class _ArrivingController extends HomeController {
  /// Auto across every provider, which the store settles on.
  @override
  HomeState build() => const HomeState(selection: SelectedAllProviders());

  @override
  Future<AddedSubscription?> arrivedSubscription(int providerId) async =>
      AddedSubscription(
        providerId: providerId,
        name: 'Spellbox VPN',
        serverCount: 15,
      );
}

/// [servers] of the subscription that had none.
ProviderWithServers spellbox({int servers = 0, int id = 2}) =>
    ProviderWithServers(
      provider: subscriptionProvider(id, emptyHost),
      servers: [
        for (var index = 0; index < servers; index++)
          savedServer(id * 100 + index, 'Server $index', providerId: id),
      ],
    );

/// A provider that works.
ProviderWithServers workingProvider() => ProviderWithServers(
  provider: subscriptionProvider(1, 'Example VPN'),
  servers: [savedServer(11, 'Amsterdam 1'), savedServer(12, 'Berlin 1')],
);

/// The whole app on Home over [groups], with [store] behind the subscriptions.
Future<StreamController<List<ProviderWithServers>>> pumpEmptySubscriptionHome(
  WidgetTester tester, {
  required NoServersStore store,
  List<ProviderWithServers>? groups,
  ShellMode mode = ShellMode.mobile,
  HomeStyle style = HomeStyle.button,
  Size? size,
  ThemeVariant variant = ThemeVariant.dark,
  AppLocale locale = AppLocale.en,
  KillSwitchHold? hold,
  DeviceNetwork network = const UnknownDeviceNetwork(),
  DateTime Function()? clock,
  List<Override> extraOverrides = const [],
}) async {
  final shown = StreamController<List<ProviderWithServers>>.broadcast();
  addTearDown(shown.close);
  await pumpHome(
    tester,
    mode: mode,
    size: size ?? mode.frame,
    variant: variant,
    locale: locale,
    root:
        mode == ShellMode.tablet
            ? tabletShell()
            : const HomeShell(animate: false),
    overrides: [
      ...homeOverrides(
        vpn: hold?.vpn ?? FakeVpnService(),
        network: network,
        noServersStore: store,
        groupsStream: () async* {
          yield groups ?? [spellbox()];
          yield* shown.stream;
        }(),
      ),
      homeCollectingProvider.overrideWithValue(false),
      homeStyleProvider.overrideWithValue(style),
      clockProvider.overrideWithValue(clock ?? () => _now),
      ...?hold?.stateOverrides,
      ...extraOverrides,
    ],
  );
  return shown;
}
