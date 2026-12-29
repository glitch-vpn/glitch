// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/features/home/presentation/tv/tv_shelf.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/home_harness.dart' show CountingRefresh;
import '../support/golden_frames.dart';
import '../support/no_servers_store.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_providers_harness.dart';

// Flow T's Home as K32 and K33 draw it, at 960×540 in the four themes. The
// choice in force is Example VPN's Auto; connected, the tunnel runs through
// Amsterdam 1. A subscription's tile options and details are Example VPN's.

const _right = LogicalKeyboardKey.arrowRight;
const _left = LogicalKeyboardKey.arrowLeft;
const _down = LogicalKeyboardKey.arrowDown;
const _select = LogicalKeyboardKey.select;
const _longName = 'Office in Frankfurt behind the second router';

final _labels = AppLocale.en.translations;

List<ProviderWithServers> _groupsWithLinkSecurity() {
  final groups = homeGroups();
  final provider = groups.first;
  return [
    ProviderWithServers(
      provider: provider.provider,
      servers: [
        for (final server in provider.servers)
          switch (server.id) {
            12 => server.copyWith(
              rawLink: 'vless://id@nl.example.invalid:443?security=reality',
            ),
            13 || 15 => server.copyWith(
              protocol: ServerProtocol.trojan,
              transport: const Value('httpupgrade'),
              rawLink: 'trojan://id@example.invalid:443?type=httpupgrade',
            ),
            14 || 16 => server.copyWith(
              transport: const Value('tcp'),
              rawLink: 'vless://id@example.invalid:443?type=tcp',
            ),
            _ => server,
          },
      ],
    ),
    ...groups.skip(1),
  ];
}

void _expectLongestProtocolFits(WidgetTester tester) {
  final line = find.text('trojan tls httpupgrade', findRichText: true).first;
  expect(tester.renderObject<RenderParagraph>(line).didExceedMaxLines, isFalse);
}

final _timedOut = NoServers(
  NoServersReason.unreachable,
  failure: const FetchFailure(FetchFailureKind.timeout),
  nextTryAt: DateTime(2026, 7, 20, 13, 9),
);

/// Home with one subscription, which brought no servers.
Future<NoServersStore> _pumpNoServers(
  WidgetTester tester,
  ThemeVariant variant,
  NoServers noServers,
) async {
  final store = NoServersStore(
    subscriptionWithProvider(
      providerId: 7,
      providerName: 'spellbox.io',
      subscriptionHost: 'spellbox.io',
      supportUrl: 'https://t.me/spellbox_support',
      lastTryAt: DateTime(2026, 7, 20, 13, 4),
      noServers: noServers,
    ),
  );
  await pumpHomeOver(
    tester,
    variant: variant,
    groups: [
      ProviderWithServers(
        provider: subscriptionProvider(7, 'spellbox.io'),
        servers: const [],
      ),
    ],
    noServersStore: store,
    selection: null,
  );
  await settleTv(tester);
  return store;
}

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) => goldenFrames(file: 'tv_home', name: name, label: label, pump: pump);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    // The flags decode off the frame, and the image cache outlives a test, so
    // a frame drawn first would show none.
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  // TV1: the D-pad starts on the mascot, the one main action.
  // Design golden: TV1 goldens/tv_home_tv1
  _frames('tv1', 'Home, not connected', (tester, variant) async {
    await pumpHomeOver(tester, variant: variant);
  });

  // TV4: connected, the focus where it was; Auto is the choice, Amsterdam 1
  // the live node.
  // Design golden: TV4 goldens/tv_home_tv4
  _frames('tv4', 'Home, connected', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
  });

  // Design golden: TV81 goldens/tv_home_tv81
  _frames('tv81', 'Russian shelf with Favourites selected', (
    tester,
    variant,
  ) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      locale: AppLocale.ru,
      selection: const SelectedBalancer(GroupKey.favourites),
      connected: true,
      liveServerId: 12,
    );
  });

  Future<String> openLongSubscription(
    WidgetTester tester,
    ThemeVariant variant,
  ) async {
    final last = homeGroups(many: true).last;
    final northern = ProviderWithServers(
      provider: last.provider.copyWith(
        lastUsedAt: Value(DateTime(2026, 7, 20)),
      ),
      servers: last.servers,
    );
    await pumpHomeOver(
      tester,
      variant: variant,
      locale: AppLocale.ru,
      groups: [northern, ...homeGroups()],
      subscriptions: homeSubscriptions(many: true),
      selection: SelectedBalancer.ofProvider(northern.provider.id),
    );
    await pressKeys(tester, [_right]);
    await settleTv(tester);
    return northern.provider.name;
  }

  // Design golden: TV82 goldens/tv_home_tv82
  _frames('tv82', 'a long subscription name under the D-pad', (
    tester,
    variant,
  ) async {
    final name = await openLongSubscription(tester, variant);
    await pumpToRunMiddle(tester, name, within: find.byType(TvShelf));
  });

  // Design golden: TV83 goldens/tv_home_tv83
  _frames('tv83', 'ping beside the selected Auto has focus', (
    tester,
    variant,
  ) async {
    await openLongSubscription(tester, variant);
    await pressKeys(tester, [_down, _right, _right]);
    await settleTv(tester);
  });

  // TV8: the D-pad on the Example VPN tile, its servers already under the shelf.
  // Design golden: TV8 goldens/tv_home_tv8
  _frames('tv8', 'the D-pad on a tile', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right]);
    await settleTv(tester);
  });

  // TV9: down in the list on Amsterdam 2, the shelf folded into its strip and
  // the countries into their flags.
  // Design golden: TV9 goldens/tv_home_tv9
  _frames('tv9', 'down in the list', (tester, variant) async {
    await pumpHomeOver(
      tester,
      groups: _groupsWithLinkSecurity(),
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _down, _down, _down]);
    await settleTv(tester);
    _expectLongestProtocolFits(tester);
  });

  // TV12: the D-pad in the countries column, on Germany: the column has
  // unfolded and the list followed it.
  // Design golden: TV12 goldens/tv_home_tv12
  _frames('tv12', 'on a country', (tester, variant) async {
    await pumpHomeOver(
      tester,
      groups: _groupsWithLinkSecurity(),
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _down, _down, _left, _down]);
    await settleTv(tester);
    _expectLongestProtocolFits(tester);
  });

  // TV14: Favourites with the D-pad on its second server: its Auto pinned under
  // the head as a provider's is, then the starred servers, each with its
  // provider.
  // Design golden: TV14 goldens/tv_home_tv14
  _frames('tv14', 'Favourites, on its second server', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _left]);
    await settleTv(tester);
    for (var step = 0; step < 3; step++) {
      await pressKeys(tester, [_down]);
      await settleTv(tester);
    }
  });

  // TV73: the mascot holds the D-pad, so the rows keep only the star slot.
  // Design golden: TV73 goldens/tv_home_tv73
  _frames('tv73', 'the list without the D-pad', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _down, _down, _left, _down, _right]);
    await pressKeys(tester, [_down, _left, _left]);
    await settleTv(tester);
  });

  // TV74: the list holds the D-pad, so every row opens its ping button slot.
  // Design golden: TV74 goldens/tv_home_tv74
  _frames('tv74', 'back in the list', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _down, _down, _left, _down, _right]);
    await pressKeys(tester, [_down, _left, _left, _down, _down]);
    await settleTv(tester);
  });

  // TV75: connected, the D-pad on the last server of Example VPN's long list: the
  // list has scrolled to its end and the bottom fade has gone, the last row on
  // the area's foot with its ring whole.
  // Design golden: TV75 goldens/tv_home_tv75
  _frames('tv75', 'the last server', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 1,
      groups: glitchWithServers(
        12,
        perCountry: 4,
        countries: const ['nl', 'de', 'fi'],
      ),
    );
    await pressKeys(tester, [_right, _down, _down]);
    for (var step = 0; step < 11; step++) {
      await pressKeys(tester, [_down]);
    }
    await settleTv(tester);
  });

  // TV35: ten subscriptions, the D-pad far right on the last tile: the row has
  // slid under the focus and stopped at its end, a cut tile fades at the left.
  // Design golden: TV35 goldens/tv_home_tv35
  _frames('tv35', 'ten subscriptions, the last tile', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      groups: homeGroups(many: true),
      subscriptions: homeSubscriptions(many: true),
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [
      _right,
      for (var tile = 0; tile < 7; tile++) _right,
    ]);
    await settleTv(tester);
  });

  // TV104: ten subscriptions, the D-pad on the first tile at the column's left
  // edge: the tile grown to 1.04 with its ring whole in the shelf's room.
  // Design golden: TV104 goldens/tv_home_tv104
  _frames('tv104', 'the first tile at the left edge', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      groups: homeGroups(many: true),
      subscriptions: homeSubscriptions(many: true),
    );
    await pressKeys(tester, [_right, _left, _left]);
    await settleTv(tester);
  });

  // TV105: the same shelf at its end, the D-pad on Add at the column's right
  // edge, the ring whole against the row's clip.
  // Design golden: TV105 goldens/tv_home_tv105
  _frames('tv105', 'the last tile at the right edge', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      groups: homeGroups(many: true),
      subscriptions: homeSubscriptions(many: true),
    );
    await pressKeys(tester, [for (var press = 0; press < 20; press++) _right]);
    await settleTv(tester);
  });

  // TV59: connected, the D-pad on a long own server's row, its name halfway
  // through its run, the hidden sides faded. A run never settles, so the pump
  // walks to the run's middle instead of settling.
  // Design golden: TV59 goldens/tv_home_tv59
  _frames('tv59', 'a long name running', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      groups: [...homeGroups().take(2), ownServersGroup(longName: _longName)],
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _right, _right, _down, _down, _down]);
    await settleTv(tester);
    await pumpToRunMiddle(tester, _longName);
  });

  // TV55: a long OK on a subscription's tile; the menu under it, left edge on
  // it, the tile raised without a ring, the D-pad on Delete.
  // Design golden: TV55 goldens/tv_home_tv55
  _frames('tv55', 'a tile options', (tester, variant) async {
    CountingRefresh.reset();
    await pumpTvProviders(tester, variant: variant);
    await focusTile(tester, exampleTileSpot);
    await openTileMenu(tester);
    await pressKeys(tester, [_down]);
    await pumpFrames(tester, frames: 3);
  });

  // TV56: OK on Delete, F13 with Cancel in focus.
  // Design golden: TV56 goldens/tv_home_tv56
  _frames('tv56', 'Delete provider', (tester, variant) async {
    CountingRefresh.reset();
    await pumpTvProviders(tester, variant: variant);
    await focusTile(tester, exampleTileSpot);
    await openTileMenu(tester);
    await chooseInMenu(tester, _labels.home.delete);
    await pumpFrames(tester, frames: 12);
  });

  // TV57: SecureNet deleted, Auto open and focused.
  // Design golden: TV57 goldens/tv_home_tv57
  _frames('tv57', 'a provider deleted', (tester, variant) async {
    CountingRefresh.reset();
    final providers = await pumpTvProviders(tester, variant: variant);
    await focusTile(tester, secureNetTileSpot);
    await openTileMenu(tester);
    await chooseInMenu(tester, _labels.home.delete);
    await pumpFrames(tester, frames: 12);
    await pressKeys(tester, [_right, _select]);
    await pumpFrames(tester, frames: 12);
    await providers.without(3, homeGroups().take(3).toList());
    await pumpFrames(tester, frames: 12);
  });

  Future<void> openDetails(WidgetTester tester, ThemeVariant variant) async {
    CountingRefresh.reset();
    await pumpTvProviders(tester, variant: variant);
    await openGlitchDetails(tester);
  }

  // TV63: Details, the D-pad on Update.
  // Design golden: TV63 goldens/tv_home_tv63
  _frames('tv63', 'a subscription details', openDetails);

  _frames('refused', 'the provider’s words on Home', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      subscriptions: {
        2: subscriptionWithProvider(
          providerId: 2,
          state: SubscriptionState.rejected,
          refusalText: 'Renew at https://pay.example/plan',
        ),
      },
    );
  });

  _frames('refusal', 'the provider’s words in Details', (
    tester,
    variant,
  ) async {
    CountingRefresh.reset();
    await pumpTvProviders(
      tester,
      variant: variant,
      rows: NoServersStore(
        subscriptionWithProvider(
          providerId: 2,
          state: SubscriptionState.rejected,
          refusalText: 'Renew at https://pay.example/plan',
        ),
      ),
    );
    await openGlitchDetails(tester);
    await pressKeys(tester, [_down, _down]);
    await settleTv(tester);
  });

  // TV64: ↓ past Interval to the DNS, the column moved up to hold it whole.
  // Design golden: TV64 goldens/tv_home_tv64
  _frames('tv64', 'the DNS as a reading stop', (tester, variant) async {
    await openDetails(tester, variant);
    await pressKeys(tester, [_down, _down, _down]);
    await settleTv(tester);
  });

  // TV65: Update did not go through; the warning under Updates, the D-pad
  // still on Update.
  // Design golden: TV65 goldens/tv_home_tv65
  _frames('tv65', 'an update that failed', (tester, variant) async {
    CountingRefresh.reset();
    await pumpTvProviders(
      tester,
      variant: variant,
      state: SubscriptionState.transient,
    );
    await openGlitchDetails(tester);
    CountingRefresh.fetchFails = true;
    await pressKeys(tester, [_select]);
    await pumpFrames(tester, frames: 6);
  });

  // Home under Reduce motion (K40): Power Comet for the mascot, the D-pad
  // on it in the four states, then elsewhere with it at rest.
  // Design golden: TV87 goldens/tv_home_tv87
  _frames('tv87', 'Power Comet, not connected', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
    );
  });

  // Design golden: TV88 goldens/tv_home_tv88
  _frames('tv88', 'Power Comet, connecting', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
      phase: ConnectionPhase.connecting,
    );
  });

  // Design golden: TV89 goldens/tv_home_tv89
  _frames('tv89', 'Power Comet, connected', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
      connected: true,
      liveServerId: 11,
    );
  });

  // Design golden: TV90 goldens/tv_home_tv90
  _frames('tv90', 'Power Comet, error', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
      phase: ConnectionPhase.error,
    );
  });

  // Design golden: TV91 goldens/tv_home_tv91
  _frames('tv91', 'Power Comet at rest, the D-pad on a tile', (
    tester,
    variant,
  ) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
    );
    await pressKeys(tester, [_right]);
    await settleTv(tester);
  });

  // Design golden: TV92 goldens/tv_home_tv92
  _frames('tv92', 'Power Comet at rest, down in the list', (
    tester,
    variant,
  ) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _down, _down, _down]);
    await settleTv(tester);
  });
  // Home under Reduce motion with the mascot (K40): it stands still, the D-pad
  // on it in the four states, then in the list with it at rest.
  // Design golden: TV114 goldens/tv_home_tv114
  _frames('tv114', 'still mascot, not connected', (tester, variant) async {
    await pumpHomeOver(tester, variant: variant, reduceMotion: true);
  });

  // Design golden: TV115 goldens/tv_home_tv115
  _frames('tv115', 'still mascot, connecting', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      phase: ConnectionPhase.connecting,
    );
  });

  // Design golden: TV116 goldens/tv_home_tv116
  _frames('tv116', 'still mascot, connected', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      connected: true,
      liveServerId: 11,
    );
  });

  // Design golden: TV117 goldens/tv_home_tv117
  _frames('tv117', 'still mascot, error', (tester, variant) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      phase: ConnectionPhase.error,
    );
  });

  // Design golden: TV118 goldens/tv_home_tv118
  _frames('tv118', 'still mascot at rest, down in the list', (
    tester,
    variant,
  ) async {
    await pumpHomeOver(
      tester,
      variant: variant,
      reduceMotion: true,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _down, _down, _down]);
    await settleTv(tester);
  });

  // A subscription with no servers, the D-pad on Update: why, the app's own try
  // with Delete gone, and a device limit in the provider's words.
  // Design golden: TV191 goldens/tv_home_tv191
  _frames('tv191', 'a subscription with no servers', (tester, variant) async {
    await _pumpNoServers(tester, variant, _timedOut);
  });

  // Design golden: TV192 goldens/tv_home_tv192
  _frames('tv192', 'the servers on their way', (tester, variant) async {
    final store = await _pumpNoServers(tester, variant, _timedOut);
    store.fetching = {7};
    await settleTv(tester);
  });

  // Design golden: TV193 goldens/tv_home_tv193
  _frames('tv193', 'a device limit', (tester, variant) async {
    await _pumpNoServers(
      tester,
      variant,
      NoServers(
        NoServersReason.deviceLimit,
        providerText:
            'Device limit reached: 3 of 3. Remove a device in the bot, then '
            'update the subscription.',
        nextTryAt: DateTime(2026, 7, 20, 13, 9),
      ),
    );
  });
}
