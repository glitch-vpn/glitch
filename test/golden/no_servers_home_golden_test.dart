// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/empty_subscription_home.dart';
import '../support/first_run_host.dart';
import '../support/fixtures.dart';
import '../support/golden_frames.dart';
import '../support/kill_switch_hold.dart';
import '../support/no_servers_store.dart';
import '../support/play_home_harness.dart' show playTabletPortrait;
import '../support/pump_screen.dart';

// Every Home while a subscription is in and has brought no servers (K3).

void _frame(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump, {
  TargetPlatform platform = TargetPlatform.android,
}) => goldenFrames(
  file: 'no_servers_home',
  name: name,
  label: label,
  pump: pump,
  variants: goldenVariants,
  platform: platform,
);

NoServersStore _store([NoServers? noServers]) =>
    NoServersStore(emptySubscription(noServers));

void main() {
  setUpAll(loadAppFonts);

  // Design golden: SM79 goldens/no_servers_home_sm79
  _frame('sm79', 'no internet', (tester, variant) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(offline),
      variant: variant,
    );
  });

  // Design golden: SM80 goldens/no_servers_home_sm80
  _frame('sm80', 'the app tries', (tester, variant) async {
    final store = _store(offline);
    await pumpEmptySubscriptionHome(tester, store: store, variant: variant);
    store.fetching = {2};
    await pumpFrames(tester);
  });

  // Design golden: SM81 goldens/no_servers_home_sm81
  _frame('sm81', 'the servers are in', (tester, variant) async {
    final store = _store(offline);
    final groups = await pumpEmptySubscriptionHome(
      tester,
      store: store,
      variant: variant,
      extraOverrides: [arrivedOverride],
    );
    store.row = emptySubscription(null);
    groups.add([spellbox(servers: 15)]);
    await pumpFrames(tester);
  });

  // Design golden: SM82 goldens/no_servers_home_sm82
  _frame('sm82', 'the device limit', (tester, variant) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(deviceLimit),
      variant: variant,
    );
  });

  // Design golden: SM83 goldens/no_servers_home_sm83
  _frame('sm83', 'its options', (tester, variant) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(unreachable),
      variant: variant,
    );
    await tester.tap(find.byType(GlitchOptionsMenu));
    await pumpFrames(tester);
  });

  // Design golden: SM84 goldens/no_servers_home_sm84
  _frame('sm84', 'a small phone, large text', (tester, variant) async {
    _largeText(tester);
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(unreachable),
      size: const Size(320, 640),
      locale: AppLocale.de,
      variant: variant,
    );
  });

  // Design golden: SM86 goldens/no_servers_home_sm86
  _frame('sm86', 'one of several in the choice', (tester, variant) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(refused),
      groups: [workingProvider(), spellbox()],
      variant: variant,
    );
    showServerSelection(tester.element(find.byType(Overlay).last));
    await pumpFrames(tester);
    await tester.tap(find.text(emptyHost));
    await pumpFrames(tester);
  });

  for (final (name, label, noServers, killSwitch) in [
    ('ss57', 'the address does not answer', unreachable, false),
    ('ss58', 'the kill switch', null, true),
    ('ss59', 'the device limit', deviceLimit, false),
  ]) {
    // Design golden: SS57 goldens/no_servers_home_ss57
    // Design golden: SS58 goldens/no_servers_home_ss58
    // Design golden: SS59 goldens/no_servers_home_ss59
    _frame(
      name,
      label,
      (tester, variant) async {
        await pumpEmptySubscriptionHome(
          tester,
          store: _store(noServers),
          mode: ShellMode.desktopSimple,
          hold: killSwitch ? KillSwitchHold() : null,
          variant: variant,
        );
      },
      platform: killSwitch ? TargetPlatform.windows : TargetPlatform.android,
    );
  }

  // Design golden: SP37 goldens/no_servers_home_sp37
  _frame('sp37', 'the table', (tester, variant) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(unreachable),
      mode: ShellMode.desktopAdvanced,
      variant: variant,
    );
  });

  _frame('table_one_of_several', 'the table, one of several', (
    tester,
    variant,
  ) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(refused),
      groups: [workingProvider(), spellbox()],
      mode: ShellMode.desktopAdvanced,
      variant: variant,
    );
  });

  // Design golden: SP38 goldens/no_servers_home_sp38
  _frame(
    'sp38',
    'the table, one of several, the kill switch',
    (tester, variant) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: _store(),
        groups: [workingProvider(), spellbox()],
        mode: ShellMode.desktopAdvanced,
        hold: KillSwitchHold(),
        variant: variant,
      );
    },
    platform: TargetPlatform.windows,
  );

  // Design golden: SP39 goldens/no_servers_home_sp39
  _frame(
    'sp39',
    'the table, an update the kill switch holds',
    (tester, variant) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(
          subscriptionWithProvider(providerId: 1, subscriptionHost: emptyHost),
        ),
        groups: [workingProvider()],
        mode: ShellMode.desktopAdvanced,
        hold: KillSwitchHold(address: 'https://$emptyHost/sub'),
        variant: variant,
      );
      await tester.tap(
        find.byTooltip(AppLocale.en.translations.accessibility.update).first,
      );
      await pumpFrames(tester);
    },
    platform: TargetPlatform.windows,
  );

  // Design golden: LM44 goldens/no_servers_home_lm44
  _frame('lm44', 'List', (tester, variant) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(offline),
      style: HomeStyle.list,
      variant: variant,
    );
  });

  // Design golden: LM45 goldens/no_servers_home_lm45
  _frame('lm45', 'List, the app tries', (tester, variant) async {
    final store = _store(offline);
    await pumpEmptySubscriptionHome(
      tester,
      store: store,
      style: HomeStyle.list,
      variant: variant,
    );
    store.fetching = {2};
    await pumpFrames(tester);
  });

  // Design golden: LM46 goldens/no_servers_home_lm46
  _frame('lm46', 'List, a small phone, large text', (tester, variant) async {
    _largeText(tester);
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(unreachable),
      style: HomeStyle.list,
      size: const Size(320, 640),
      locale: AppLocale.de,
      variant: variant,
    );
  });

  // Design golden: LS22 goldens/no_servers_home_ls22
  _frame('ls22', 'List on the desktop', (tester, variant) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(unreachable),
      mode: ShellMode.desktopSimple,
      style: HomeStyle.list,
      variant: variant,
    );
  });

  // Design golden: LS23 goldens/no_servers_home_ls23
  _frame('ls23', 'List on the desktop, the kill switch', (
    tester,
    variant,
  ) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(),
      mode: ShellMode.desktopSimple,
      style: HomeStyle.list,
      hold: KillSwitchHold(),
      variant: variant,
    );
  }, platform: TargetPlatform.windows);

  _frame('list_portrait', 'List on a tablet held upright', (
    tester,
    variant,
  ) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(unreachable),
      style: HomeStyle.list,
      size: playTabletPortrait,
      variant: variant,
    );
  });

  // Design golden: TB52 goldens/no_servers_home_tb52
  _frame('tb52', 'the tablet', (tester, variant) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: _store(unreachable),
      mode: ShellMode.tablet,
      variant: variant,
    );
  });

  // Design golden: OM26 goldens/no_servers_home_om26
  _firstRun('om26', 'the first run', ShellMode.mobile, offline);

  // Design golden: OS4 goldens/no_servers_home_os4
  _firstRun(
    'os4',
    'the first run on the desktop',
    ShellMode.desktopSimple,
    unreachable,
  );
}

void _firstRun(String name, String label, ShellMode mode, NoServers reason) =>
    _frame(name, label, (tester, variant) async {
      await pumpFirstRun(
        tester,
        mode: mode,
        variant: variant,
        groups: [spellbox()],
        subscriptions: {2: emptySubscription(reason)},
      );
    });

void _largeText(WidgetTester tester) {
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
