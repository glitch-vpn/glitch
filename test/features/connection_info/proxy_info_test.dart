// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch/features/connection_info/presentation/connection_strip.dart';
import 'package:glitch/features/connection_info/presentation/connection_summary_card.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import '../../support/fixtures.dart' as fixtures;
import '../../support/pressable_height.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);
  final words = AppLocale.en.buildSync();
  const address = '127.0.0.1:10808';

  final connected = ConnectionInfo(
    phase: ConnectionPhase.connected,
    node: const LiveNode(
      name: 'Amsterdam 1',
      countryCode: 'nl',
      protocol: ServerProtocol.vless,
    ),
    stats: null,
    ipv4: const AddressReported('198.51.100.43'),
    ipv6: const AddressUnavailable(AddressPhrase.pending),
  );

  ConnectionInfo infoIn(ConnectionPhase phase) => ConnectionInfo(
    phase: phase,
    node: connected.node,
    stats: null,
    ipv4: const AddressUnavailable(AddressPhrase.absent),
    ipv6: const AddressUnavailable(AddressPhrase.absent),
  );

  testWidgets('the strip replaces the status with the address', (tester) async {
    await pumpScreen(
      tester,
      const ConnectionStrip(),
      mode: ShellMode.desktopAdvanced,
      size: const Size(1124, 40),
      overrides: [
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(connected),
        connectionPhaseProvider.overrideWithValue(connected.phase),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
      ],
    );

    expect(find.text(words.proxy.mode.proxy), findsOneWidget);
    expect(find.text(address), findsOneWidget);
    expect(find.text('198.51.100.43'), findsOneWidget);
    expect(find.text(words.connectionInfo.state.connected), findsNothing);
  });

  testWidgets('the narrow strip in proxy mode keeps the server and the mark '
      'whole, and cuts the transport', (tester) async {
    await pumpScreen(
      tester,
      const ConnectionStrip(),
      mode: ShellMode.desktopSimple,
      size: const Size(688, 72),
      locale: AppLocale.ru,
      overrides: [
        connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
          ConnectionInfo(
            phase: ConnectionPhase.connected,
            node: const LiveNode(
              name: 'Helsinki 2',
              countryCode: 'fi',
              protocol: ServerProtocol.vmess,
              rawLink:
                  'vmess://id@h:443?security=tls&type=httpupgrade&insecure=1',
              transport: 'httpupgrade',
            ),
            stats: VpnStats.now(1072693248, 1072693248, 86340000),
            ipv4: connected.ipv4,
            ipv6: connected.ipv6,
          ),
        ),
        connectionPhaseProvider.overrideWithValue(ConnectionPhase.connected),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
      ],
    );

    expect(tester.takeException(), isNull);
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('TLS без проверки'))
          .didExceedMaxLines,
      isFalse,
    );
    expect(tester.getSize(find.text('Helsinki 2')).width, greaterThan(40));
  });

  testWidgets('the strip keeps the short word for a system proxy', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ConnectionStrip(),
      mode: ShellMode.desktopAdvanced,
      size: const Size(1124, 40),
      overrides: [
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(connected),
        connectionPhaseProvider.overrideWithValue(connected.phase),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.systemProxy, port: 10808),
        ),
      ],
    );

    expect(find.text(words.proxy.mode.proxy), findsOneWidget);
    expect(find.text(words.proxy.mode.systemProxy), findsNothing);
    expect(find.text(address), findsOneWidget);
  });

  testWidgets(
    'the phone card names the mode and the address of a running proxy',
    (tester) async {
      await pumpScreen(
        tester,
        const ConnectionSummaryCard(),
        mode: ShellMode.mobile,
        overrides: [
          connectionInfoProvider(
            ConnectionSelection.none,
          ).overrideWithValue(connected),
          connectionPhaseProvider.overrideWithValue(connected.phase),
          runningProxyProvider.overrideWithValue(
            const SessionProxy(mode: ConnectionMode.systemProxy, port: 10808),
          ),
        ],
      );

      expect(find.text(words.proxy.mode.systemProxy), findsOneWidget);
      expect(find.text(words.deviceLink.address), findsOneWidget);
      expect(find.text(address), findsOneWidget);
      expect(find.text(words.connectionInfo.state.connected), findsNothing);
    },
  );

  testWidgets('the phone card says that the chosen proxy is not running', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ConnectionSummaryCard(),
      mode: ShellMode.mobile,
      settle: false,
      tickersEnabled: true,
      overrides: [
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(infoIn(ConnectionPhase.disconnected)),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            fixtures.preferences(connectionMode: ConnectionMode.proxy),
          ),
        ),
        connectionPhaseProvider.overrideWithValue(ConnectionPhase.disconnected),
        runningProxyProvider.overrideWithValue(null),
      ],
    );
    await pumpFrames(tester);

    expect(find.text(words.proxy.notRunning), findsOneWidget);
    expect(find.text(words.deviceLink.address), findsOneWidget);
    expect(find.text(address), findsNothing);
    expect(find.text('-'), findsWidgets);
  });

  testWidgets('the phone card has no address link for an unknown port', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ConnectionSummaryCard(),
      mode: ShellMode.mobile,
      overrides: [
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(connected),
        connectionPhaseProvider.overrideWithValue(connected.phase),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: null),
        ),
      ],
    );

    expect(find.text(words.proxy.mode.proxy), findsOneWidget);
    expect(find.text(words.connectionInfo.state.connected), findsNothing);
    expect(find.byType(ProxyAddressLink), findsNothing);
  });

  testWidgets('the strip says that the chosen proxy is not running', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ConnectionStrip(),
      mode: ShellMode.desktopAdvanced,
      size: const Size(1124, 48),
      // The stored mode arrives by a stream, which live tickers deliver.
      settle: false,
      tickersEnabled: true,
      overrides: [
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(infoIn(ConnectionPhase.disconnected)),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            fixtures.preferences(connectionMode: ConnectionMode.systemProxy),
          ),
        ),
        connectionPhaseProvider.overrideWithValue(ConnectionPhase.disconnected),
        runningProxyProvider.overrideWithValue(null),
      ],
    );
    await pumpFrames(tester);

    expect(find.text(words.proxy.systemNotRunning), findsOneWidget);
    expect(find.text(words.connectionInfo.state.disconnected), findsNothing);
  });

  testWidgets('the strip says Switching while the server changes', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ConnectionStrip(),
      mode: ShellMode.desktopAdvanced,
      size: const Size(1124, 48),
      overrides: [
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(infoIn(ConnectionPhase.switching)),
        connectionPhaseProvider.overrideWithValue(ConnectionPhase.switching),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
      ],
    );

    expect(find.text(words.home.status.switching), findsOneWidget);
    expect(find.text(address), findsNothing);
  });

  // Bounds a golden cannot see.
  testWidgets('the address on the phone card takes a press 48 high', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Align(
        alignment: Alignment.topCenter,
        child: ConnectionSummaryCard(),
      ),
      mode: ShellMode.mobile,
      overrides: [
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(connected),
        connectionPhaseProvider.overrideWithValue(connected.phase),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
      ],
    );

    expect(pressableHeight(tester, find.byType(ProxyAddressLink)), 48);
  });
}
