// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/db/tables.dart' show HomeStyle;
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/session_records.dart' show EngineRefusalKind;
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/connect_steps.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_device_network.dart';
import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';
import '../support/tv_harness.dart';

// K9, «The cause under the state», on every Home. Each image is named for its frame.

const _refusedServer = NoEngineCarriesGroup();
const _notStarted = TunnelSetupFailed();

class _Frame {
  const _Frame(
    this.label,
    this.mode, {
    this.failure,
    this.size,
    this.list = false,
    this.killSwitch = false,
    this.locale = AppLocale.en,
    this.textScale = 1,
  });

  final String label;
  final ShellMode mode;

  /// Null: the device has no network under a session.
  final ConnectFailure? failure;
  final Size? size;
  final bool list;
  final bool killSwitch;
  final AppLocale locale;
  final double textScale;
}

final _homes = <String, _Frame>{
  'sm92': const _Frame('phone, no network', ShellMode.mobile),
  'sm93': const _Frame(
    'phone, the server',
    ShellMode.mobile,
    failure: _refusedServer,
  ),
  'sm94': const _Frame(
    'phone, the permission',
    ShellMode.mobile,
    failure: VpnPermissionDenied(),
  ),
  'sm100': const _Frame(
    'phone 360, German',
    ShellMode.mobile,
    failure: _refusedServer,
    size: Size(360, 780),
    locale: AppLocale.de,
  ),
  'sm101': const _Frame(
    'phone 360, German, no network',
    ShellMode.mobile,
    size: Size(360, 780),
    locale: AppLocale.de,
  ),
  'sm102': const _Frame(
    'phone 320, text 2.0, German',
    ShellMode.mobile,
    failure: _refusedServer,
    size: Size(320, 640),
    locale: AppLocale.de,
    textScale: 2,
  ),
  'ss61': const _Frame('window, no network', ShellMode.desktopSimple),
  'ss62': const _Frame(
    'window, the server',
    ShellMode.desktopSimple,
    failure: _refusedServer,
  ),
  'ss66': _Frame(
    'window, a second copy',
    ShellMode.desktopSimple,
    failure: _secondCopy,
  ),
  'sp40': const _Frame('table, no network', ShellMode.desktopAdvanced),
  'sp41': const _Frame(
    'table, not started, the kill switch',
    ShellMode.desktopAdvanced,
    failure: _notStarted,
    killSwitch: true,
  ),
  'lm51': const _Frame('phone List, no network', ShellMode.mobile, list: true),
  'lm52': const _Frame(
    'phone List 360, German',
    ShellMode.mobile,
    failure: ProxyPortInUse(10808),
    list: true,
    size: Size(360, 780),
    locale: AppLocale.de,
  ),
  'lm53': const _Frame(
    'phone List 320, text 2.0, German',
    ShellMode.mobile,
    failure: ProxyPortInUse(10808),
    list: true,
    size: Size(320, 640),
    locale: AppLocale.de,
    textScale: 2,
  ),
  'ls26': const _Frame(
    'window List, the server',
    ShellMode.desktopSimple,
    failure: _refusedServer,
    list: true,
  ),
  'tb56': const _Frame('tablet, no network', ShellMode.tablet),
  'tv200': const _Frame('television, no network', ShellMode.television),
  'tv202': const _Frame(
    'television, not started',
    ShellMode.television,
    failure: _notStarted,
  ),
};

final _secondCopy = EngineRefused(
  kind: EngineRefusalKind.adapterHeld,
  detail: RecordRedactor(
    serverHosts: {},
    subscriptionHosts: {},
    proxyNames: {},
    poolProxyNames: {},
  ).text('Adapter held'),
);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  // Design golden: SM92 goldens/home_cause_sm92
  // Design golden: SM93 goldens/home_cause_sm93
  // Design golden: SM94 goldens/home_cause_sm94
  // Design golden: SM100 goldens/home_cause_sm100
  // Design golden: SM101 goldens/home_cause_sm101
  // Design golden: SM102 goldens/home_cause_sm102
  // Design golden: SS61 goldens/home_cause_ss61
  // Design golden: SS62 goldens/home_cause_ss62
  // Design golden: SS66 goldens/home_cause_ss66
  // Design golden: SP41 goldens/home_cause_sp41
  // Design golden: LM51 goldens/home_cause_lm51
  // Design golden: LM52 goldens/home_cause_lm52
  // Design golden: LM53 goldens/home_cause_lm53
  // Design golden: LS26 goldens/home_cause_ls26
  // Design golden: TV200 goldens/home_cause_tv200
  // Design golden: TV202 goldens/home_cause_tv202
  // Design golden: SP40 goldens/home_cause_sp40
  // Design golden: TB56 goldens/home_cause_tb56
  for (final MapEntry(key: name, value: frame) in _homes.entries) {
    goldenFrames(
      file: 'home_cause',
      variants: goldenVariants,
      name: name,
      label: 'Home, ${frame.label}',
      pump: (tester, variant) async {
        if (frame.textScale != 1) {
          tester.platformDispatcher.textScaleFactorTestValue = frame.textScale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        }
        final network = FakeDeviceNetwork();
        final vpn = await pumpHomeOver(
          tester,
          variant: variant,
          mode: frame.mode,
          size: frame.size,
          locale: frame.locale,
          selection: const SelectedServer(11),
          liveServerId: frame.failure == null ? 11 : null,
          network: network,
          root: switch (frame.mode) {
            ShellMode.television => null,
            ShellMode.tablet => tabletShell(),
            _ => const HomeShell(animate: false),
          },
          extraOverrides: [
            connectStepsProvider.overrideWithValue({
              ConnectStep.changePort: (_, _) {},
              ConnectStep.openInstalledCopy: (_, _) {},
            }),
            if (frame.list) homeStyleProvider.overrideWithValue(HomeStyle.list),
            if (frame.killSwitch)
              windowsKillSwitchHoldsProvider.overrideWithValue(true),
          ],
        );
        if (frame.failure case final failure?) {
          ProviderScope.containerOf(
            tester.element(find.byType(Overlay).first),
          ).read(standingConnectFailureProvider.notifier).tell(failure);
        } else {
          vpn.emit(VpnStatus.connected);
          await pumpFrames(tester);
          network.leave();
          vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: false));
        }
        await pumpFrames(tester);
        if (frame.failure == null) {
          final words = frame.locale.translations;
          expect(
            find.text(words.home.status.waitingForNetwork),
            findsOneWidget,
          );
          expect(find.text(words.common.noInternet), findsOneWidget);
        }
      },
    );
  }
}
