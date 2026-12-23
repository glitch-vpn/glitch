// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show LinkCheckCode;

import '../support/advanced_home_harness.dart' show storeWithGroups;
import '../support/fake_vpn_service.dart';
import '../support/favourites_harness.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/link_verdicts.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// The phone's favourites as flow S draws them: the first star and the list without it (SM3, SM18),
// the opened list (SM14), an own server's options by a long press (SM23, SS16),
// a subscription's options (AM13, AS11), one server's ping (SM16) and the list
// after its last star was removed (SM17).
final _now = DateTime(2026, 8, 26, 13, 4);

SavedServer _server(
  int id,
  String name,
  String country,
  int? ping,
  int providerId, {
  bool favourite = false,
  String security = 'tls',
  String transport = 'tcp',
}) {
  final host = 'server-$id.example.net';
  return savedServer(
    id,
    name,
    countryCode: country,
    providerId: providerId,
  ).copyWith(
    rawLink:
        'vless://uuid@$host:443?security=$security&type=$transport'
        '#${Uri.encodeComponent(name)}',
    host: host,
    transport: Value(transport),
    lastPingMs: Value(ping),
    favourite: favourite,
  );
}

final _example = subscriptionProvider(2, 'Example VPN');

/// More subscriptions after Example VPN: a list this long fills the sheet, so a
/// menu opened on Example VPN has room under its row, as in the design.
List<ProviderWithServers> _groups({
  required bool favourites,
  bool moreProviders = false,
}) => [
  ProviderWithServers(
    provider: manualProvider,
    servers: [
      _server(
        10,
        'Home lab',
        'nl',
        24,
        1,
        favourite: favourites,
        security: 'none',
      ),
      _server(11, 'Office', 'de', 112, 1),
    ],
  ),
  ProviderWithServers(
    provider: _example,
    servers: [
      _server(
        40,
        'Amsterdam 1',
        'nl',
        87,
        2,
        favourite: favourites,
        security: 'reality',
      ),
      _server(41, 'Sindre Germany', 'de', 320, 2),
      _server(
        42,
        'Ragadas Helsinki 4',
        'fi',
        720,
        2,
        favourite: favourites,
        security: 'reality',
        transport: 'xhttp',
      ),
    ],
  ),
  if (moreProviders)
    for (final (id, name) in [
      (3, 'SecureNet VPN'),
      (4, 'Eazy VPN'),
      (5, 'Not A VPN'),
      (6, 'StreamGuard VPN'),
      (7, 'PrivacyLink'),
      (8, 'Harbor VPN'),
      (9, 'Mug VPN'),
    ])
      ProviderWithServers(
        provider: subscriptionProvider(id, name),
        servers: [_server(id * 10, '$name 1', 'nl', 150 + id, id)],
      ),
];

class _PingingOne extends HomeController {
  _PingingOne(this.id);

  final int id;

  @override
  HomeState build() => HomeState(pingingServers: {id});
}

Widget _providers() => ProviderChoiceBody(
  now: _now,
  onOpen: (_) {},
  onDetails: (_) {},
  onShare: (_) {},
  onSendToTv: (_) {},
  onPicked: () {},
);

Widget _own() => ServerChoiceBody(
  group: ProviderGroupKey(manualProvider.id),
  now: _now,
  onShare: (_) {},
  onEditConfig: (_) {},
  onSendToTv: (_) {},
  onPicked: () {},
);

Widget _favourites() => ServerChoiceBody(
  group: GroupKey.favourites,
  now: _now,
  onShare: (_) {},
  onSendToTv: (_) {},
  onPicked: () {},
);

Future<void> _settle(WidgetTester tester) async {
  await precacheVisibleImages(tester, settle: false);
  await tester.pump(const Duration(milliseconds: 300));
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell in goldenShells.entries) {
      final touch = !shell.value.isDesktopScope;

      Future<void> frame(
        WidgetTester tester,
        String name, {
        required Widget Function(BuildContext) body,
        required String title,
        bool favourites = true,
        bool settles = true,
        bool moreProviders = false,
        Map<int, SubscriptionWithProvider> subscriptions = const {},
        HomeController Function()? controller,
        Future<void> Function()? act,
        LiveGroups? live,
        AppDatabase? db,
        FakeVpnService? vpn,
      }) async {
        await pumpPanelHost(
          tester,
          mode: shell.value,
          variant: variant.value,
          overrides: [
            ...homeOverrides(
              vpn: vpn ?? FakeVpnService(),
              db: db,
              groups: _groups(
                favourites: favourites,
                moreProviders: moreProviders,
              ),
              subscriptions: subscriptions,
              groupsStream: live?.stream.stream,
            ),
            if (controller != null)
              homeControllerProvider.overrideWith(controller),
          ],
        );
        await showPanelOverHost(
          tester,
          settle: settles,
          builder:
              (panelContext) => GlitchPanelContent.slivers(
                title: title,
                onBack: () {},
                slivers: [body(panelContext)],
              ),
        );
        await _settle(tester);
        if (act != null) {
          await act();
          await _settle(tester);
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/server_favourites_${name}_${shell.key}_${variant.key}.png',
          ),
        );
      }

      String label(String subject) => '$subject ${shell.key} ${variant.key}';

      testWidgets(label('providers with favourites'), (tester) async {
        await frame(
          tester,
          'providers',
          title: 'Choose a provider',
          body: (_) => _providers(),
        );
      });

      // Flow S step 21: the Favourites row stands selected while its Auto is the
      // choice (SS14), and the opened list marks that Auto (SM20).
      // Design golden: SS14 goldens/server_favourites_providers_auto_simple
      testWidgets(label('providers, favourites\' Auto chosen'), (tester) async {
        await frame(
          tester,
          'providers_auto',
          title: 'Choose a provider',
          controller:
              () => SelectedHomeController(
                const SelectedBalancer(GroupKey.favourites),
              ),
          body: (_) => _providers(),
        );
      });

      // Design golden: SM20 goldens/server_favourites_list_auto_mobile
      testWidgets(label('favourites, their Auto chosen'), (tester) async {
        await frame(
          tester,
          'list_auto',
          title: 'Favourites',
          controller:
              () => SelectedHomeController(
                const SelectedBalancer(GroupKey.favourites),
              ),
          // The core refuses Ragadas Helsinki 4 on both engines, so Auto leaves
          // it out.
          vpn:
              FakeVpnService()
                ..verdictAnswer =
                    (link, _) =>
                        link.contains('server-42.')
                            ? linkVerdictResult(
                              xray: false,
                              mihomo: false,
                              xrayCode: LinkCheckCode.invalid,
                              mihomoCode: LinkCheckCode.invalid,
                            )
                            : defaultStubVerdict(link),
          body: (_) => _favourites(),
        );
      });

      // Flow S step 22: a server picked from the favourites keeps the Favourites
      // row and its own row there selected (SS15, SM21, SM22), and no row under
      // its provider.
      // Design golden: SS15 goldens/server_favourites_providers_picked_simple
      // Design golden: SM21 goldens/server_favourites_providers_picked_mobile
      testWidgets(label('providers, a server picked from favourites'), (
        tester,
      ) async {
        final picked = SelectedServer(40, pickedFrom: GroupKey.favourites);
        await frame(
          tester,
          'providers_picked',
          title: 'Choose a provider',
          controller: () => SelectedHomeController(picked),
          body: (_) => _providers(),
        );
      });

      // Design golden: SM22 goldens/server_favourites_list_picked_mobile
      testWidgets(label('favourites, a server picked from them'), (
        tester,
      ) async {
        final picked = SelectedServer(40, pickedFrom: GroupKey.favourites);
        await frame(
          tester,
          'list_picked',
          title: 'Favourites',
          controller: () => SelectedHomeController(picked),
          body: (_) => _favourites(),
        );
      });

      // Design golden: SS9 goldens/server_favourites_list_simple
      // Design golden: SM14 goldens/server_favourites_list_mobile
      testWidgets(label('favourites'), (tester) async {
        await frame(
          tester,
          'list',
          title: 'Favourites',
          body: (_) => _favourites(),
        );
      });

      // The phone opens the options by a long press, the desktop by a right
      // click; both leave the row where it stood.
      // Design golden: SS16 goldens/server_favourites_options_simple
      // Design golden: SM23 goldens/server_favourites_options_mobile
      testWidgets(label('options of an own server'), (tester) async {
        await frame(
          tester,
          'options',
          title: 'My own servers',
          favourites: false,
          body: (_) => _own(),
          act: () async {
            if (touch) {
              await tester.longPress(find.text('Office'));
            } else {
              await tester.tap(
                find.text('Office'),
                buttons: kSecondaryMouseButton,
              );
            }
            await tester.pump(const Duration(milliseconds: 400));
          },
        );
      });

      // A subscription's options after Details: Send to TV, then Delete. The
      // advanced table draws its group's menu itself (AP9, advanced home), so
      // this one test skips that shell while the others run on every shell.
      if (shell.value != ShellMode.desktopAdvanced) {
        // Design golden: AS11 goldens/server_favourites_providers_menu_simple
        // Design golden: AM13 goldens/server_favourites_providers_menu_mobile
        testWidgets(label('options of a subscription'), (tester) async {
          await frame(
            tester,
            'providers_menu',
            title: 'Choose a provider',
            moreProviders: true,
            controller:
                () => SelectedHomeController(
                  SelectedBalancer(ProviderGroupKey(_example.id)),
                ),
            subscriptions: {
              _example.id: meteredSubscription(
                _example.id,
                'Example VPN',
                3,
                supportUrl: 'https://glitch.example.com/support',
                webPageUrl: 'https://glitch.example.com/account',
              ),
            },
            body: (_) => _providers(),
            act: () async {
              await tester.tap(
                find.descendant(
                  of: find.ancestor(
                    of: find.text('Example VPN'),
                    matching: find.byType(ProviderChoiceRow),
                  ),
                  matching: find.byType(GlitchOptionsMenu),
                ),
              );
              await tester.pump(const Duration(milliseconds: 400));
            },
          );
        });
      }

      // The desktop's star and ⋮ show under the pointer; the phone has none.
      if (!touch) {
        testWidgets(label('a row under the pointer'), (tester) async {
          await frame(
            tester,
            'hover',
            title: 'My own servers',
            favourites: false,
            body: (_) => _own(),
            act: () async {
              await hoverOver(tester, find.text('Office'));
            },
          );
        });
      }

      testWidgets(label('ping of one server'), (tester) async {
        await frame(
          tester,
          'pinging',
          title: 'My own servers',
          favourites: false,
          // The ping's loader animates for as long as the frame is held.
          settles: false,
          controller: () => _PingingOne(11),
          body: (_) => _own(),
        );
      });

      // Design golden: SS12 goldens/server_favourites_unstarred_simple
      // Design golden: SM17 goldens/server_favourites_unstarred_mobile
      testWidgets(label('the last star removed'), (tester) async {
        final store = await storeWithGroups(names: ['Alpha', 'Beta']);
        await markFavourite(store.db, 'Beta');
        final live = LiveGroups(
          (tester) => ProviderScope.containerOf(
            tester.element(find.byType(ServerChoiceBody)),
          ),
        );
        addTearDown(live.stream.close);
        await frame(
          tester,
          'unstarred',
          title: 'Favourites',
          // The body shows a loader until the first push of the groups.
          settles: false,
          db: store.db,
          live: live,
          body: (_) => _favourites(),
          act: () async {
            await live.push(tester);
            await tester.pumpAndSettle();
            await tester.tap(favouriteStarIn(find.byType(ServerChoiceRow)));
            await pumpFrames(tester);
            await live.push(tester);
            // The pointer that pressed the star is still over the row.
            if (!touch) await hoverOver(tester, find.text('Beta'));
          },
        );
      });

      // Design golden: SS13 goldens/server_favourites_empty_simple
      // Design golden: SM18 goldens/server_favourites_empty_mobile
      testWidgets(label('after leaving Favourites'), (tester) async {
        await frame(
          tester,
          'empty',
          title: 'Choose a provider',
          favourites: false,
          body: (_) => _providers(),
        );
      });
    }
  }
}
