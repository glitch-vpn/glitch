// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/data/ping_runs.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/ping_all_button.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/golden_frames.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';
import '../support/tv_harness.dart';

// Ping all while it runs (K8). The arc is held still, which is what Reduce
// motion draws, so the picture does not depend on the lap. SM10 is two of
// five on the user's own servers. The tablet and the television are Example
// VPN, with Amsterdam 3, Rotterdam 1 and Frankfurt 1 still waiting.

const _example = ProviderGroupKey(2);
const _ownKey = ProviderGroupKey(1);

final _ownServers = [
  for (final (id, name, country, ping) in [
    (1, 'Amsterdam 1', 'nl', 87),
    (2, 'Frankfurt 1', 'de', 120),
    (3, 'Helsinki 1', 'fi', 200),
    (4, 'London 1', 'gb', 40),
    (5, 'Rotterdam 1', 'nl', 90),
  ])
    savedServer(
      id,
      name,
      countryCode: country,
      providerId: manualProvider.id,
    ).copyWith(lastPingMs: Value(ping)),
];

/// A home whose [group] already has a run open, on [selection].
class _OpenPing extends HomeController {
  _OpenPing({required this.selection, required this.group});

  final ServerSelection selection;
  final GroupKey group;

  @override
  HomeState build() => HomeState(selection: selection, pinging: {group});
}

/// The run's share and the servers that still show a loader.
class _Share extends PingRuns {
  _Share({required this.group, required this.measured, required this.waiting});

  final GroupKey group;
  final int measured;
  final Set<int> waiting;

  @override
  PingRunsView build() => PingRunsView(
    waiting: waiting,
    progress: {group: PingProgress(measured, waiting.length + measured)},
  );
}

List<Override> _running({
  required ServerSelection selection,
  required GroupKey group,
  required int measured,
  required Set<int> waiting,
  List<Override> base = const [],
}) => [
  ...base,
  homeControllerProvider.overrideWith(
    () => _OpenPing(selection: selection, group: group),
  ),
  pingRunsProvider.overrideWith(
    () => _Share(group: group, measured: measured, waiting: waiting),
  ),
];

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  // Design golden: SM10 goldens/ping_all_running_sm10
  goldenFrames(
    file: 'ping_all_running',
    name: 'sm10',
    label: 'own servers, Ping all running',
    variants: goldenVariants,
    pump: (tester, variant) async {
      await pumpPanelHost(
        tester,
        variant: variant,
        reduceMotion: true,
        overrides: _running(
          selection: const SelectedBalancer(_ownKey),
          group: _ownKey,
          measured: 2,
          waiting: const {3, 4, 5},
          base: homeOverrides(
            vpn: FakeVpnService(),
            groups: [
              ProviderWithServers(
                provider: manualProvider,
                servers: _ownServers,
              ),
            ],
          ),
        ),
      );
      await showPanelOverHost(
        tester,
        settle: false,
        builder:
            (context) => GlitchPanelContent.slivers(
              title: context.t.serverSelection.myOwnServers,
              onBack: () {},
              slivers: [
                ServerChoiceBody(
                  group: _ownKey,
                  now: DateTime.utc(2026, 8, 26),
                  onShare: (_) {},
                  onSendToTv: (_) {},
                  onPicked: () {},
                ),
              ],
            ),
      );
      await precacheVisibleImages(tester, settle: false);
      await tester.pump(const Duration(milliseconds: 300));
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 100));
      await finishPendingPaints(tester);
    },
  );

  // Design golden: TB7 goldens/ping_all_running_tb7
  goldenFrames(
    file: 'ping_all_running',
    name: 'tb7',
    label: 'tablet, Ping all running',
    variants: goldenVariants,
    pump: (tester, variant) async {
      await pumpTabletHome(
        tester,
        variant: variant,
        connected: true,
        liveServerId: 11,
        reduceMotion: true,
        selection: null,
        extraOverrides: _running(
          selection: const SelectedBalancer(_example),
          group: _example,
          measured: 6,
          waiting: const {13, 14, 15},
        ),
      );
      await precacheVisibleImages(tester, settle: false);
    },
  );

  // Design golden: TV15 goldens/ping_all_running_tv15
  goldenFrames(
    file: 'ping_all_running',
    name: 'tv15',
    label: 'television, Ping all running',
    pump: (tester, variant) async {
      await pumpHomeOver(
        tester,
        variant: variant,
        connected: true,
        liveServerId: 11,
        reduceMotion: true,
        selection: null,
        extraOverrides: _running(
          selection: const SelectedBalancer(_example),
          group: _example,
          measured: 6,
          waiting: const {13, 14, 15},
        ),
      );
      final button = tester.widget<GlitchButton>(
        find.descendant(
          of: find.byType(PingAllButton),
          matching: find.byType(GlitchButton),
        ),
      );
      button.focusNode?.requestFocus();
      await tester.pump();
      await precacheVisibleImages(tester, settle: false);
    },
  );
}
