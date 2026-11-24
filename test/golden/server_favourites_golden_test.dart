// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/choice_rows.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/server_selection_panel.dart';

import '../support/advanced_home_harness.dart' show storeWithGroups;
import '../support/fake_vpn_service.dart';
import '../support/favourites_harness.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// The phone's favourites as flow S draws them: the Favourites row (SM3, SM18),
// the opened list (SM14), a server's options by a long press (SM15), one
// server's ping (SM16) and the list after its last star was removed (SM17).
final _now = DateTime(2026, 8, 26, 13, 4);

SavedServer _server(
  int id,
  String name,
  String country,
  int? ping,
  int providerId, {
  bool favourite = false,
}) => savedServer(
  id,
  name,
  countryCode: country,
  providerId: providerId,
).copyWith(lastPingMs: Value(ping), favourite: favourite);

final _glitch = subscriptionProvider(2, 'Glitch VPN');

List<ProviderWithServers> _groups({required bool favourites}) => [
  ProviderWithServers(
    provider: manualProvider,
    servers: [
      _server(10, 'Home lab', 'nl', 24, 1, favourite: favourites),
      _server(11, 'Office', 'de', 112, 1),
    ],
  ),
  ProviderWithServers(
    provider: _glitch,
    servers: [
      _server(40, 'Amsterdam 1 Amsterdam 2', 'nl', 87, 2, favourite: favourites),
      _server(41, 'Sindre Germany', 'de', 320, 2),
      _server(42, 'Ragadas Helsinki 4', 'fi', 720, 2, favourite: favourites),
    ],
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
      final phone = !shell.value.isDesktop;

      Future<void> frame(
        WidgetTester tester,
        String name, {
        required Widget Function(BuildContext) body,
        required String title,
        bool favourites = true,
        bool settles = true,
        HomeController Function()? controller,
        Future<void> Function()? act,
        LiveGroups? live,
        AppDatabase? db,
      }) async {
        await pumpPanelHost(
          tester,
          mode: shell.value,
          variant: variant.value,
          overrides: [
            ...homeOverrides(
              vpn: FakeVpnService(),
              db: db,
              groups: _groups(favourites: favourites),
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
              (panelContext) => GlitchPanelContent(
                title: title,
                onBack: () {},
                body: body(panelContext),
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

      testWidgets(label('favourites, their Auto chosen'), (tester) async {
        await frame(
          tester,
          'list_auto',
          title: 'Favourites',
          controller:
              () => SelectedHomeController(
                const SelectedBalancer(GroupKey.favourites),
              ),
          body: (_) => _favourites(),
        );
      });

      // Flow S step 22: a server picked from the favourites keeps the Favourites
      // row and its own row there selected (SS15, SM21, SM22), and no row under
      // its provider.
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
      testWidgets(label('options of an own server'), (tester) async {
        await frame(
          tester,
          'options',
          title: 'My own servers',
          favourites: false,
          body: (_) => _own(),
          act: () async {
            if (phone) {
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

      // The desktop's star and ⋮ show under the pointer; the phone has none.
      if (!phone) {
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
            if (!phone) await hoverOver(tester, find.text('Beta'));
          },
        );
      });

      testWidgets(label('no favourites'), (tester) async {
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
