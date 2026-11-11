// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/vpn/record_redaction.dart';
import 'package:glitch_vpn/features/connection_info/presentation/record_details.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';

const _serverHost = 'node1.vpn-example.net';

/// A service that knows one stored server, as the real one does once the store
/// has answered.
class _KnowingService extends FakeVpnService {
  @override
  RecordRedactor get recordRedactor => RecordRedactor(
    serverHosts: {_serverHost},
    subscriptionHosts: {},
    proxyNames: {},
    poolProxyNames: {},
  );
}

void main() {
  setUpAll(loadAppFonts);

  late _KnowingService vpn;
  late List<String?> copied;

  setUp(() {
    vpn = _KnowingService();
    copied = [];
    captureClipboard(copied.add);
  });

  Future<void> pumpColumn(WidgetTester tester, Widget column) => pumpScreen(
    tester,
    Row(children: [const Spacer(), column]),
    mode: ShellMode.desktopAdvanced,
    overrides: inspectorOverrides(vpn),
    settle: false,
    tickersEnabled: true,
  );

  testWidgets('Copy JSON copies the redactor\'s record, not the event', (
    tester,
  ) async {
    final event = connectionEvent(
      millisecond: 10,
      host: _serverHost,
      src: '10.0.14.23:50097',
      outbound: 'proxy',
      rule: 'Domain $_serverHost',
    );
    await pumpColumn(
      tester,
      ConnectionDetailsColumn(event: event, onClose: () {}),
    );
    await pumpFrames(tester);

    await tester.tap(find.text('Copy JSON'));
    await pumpFrames(tester);

    expect(copied, hasLength(1));
    expect(copied.single, copyJson(vpn.recordRedactor.connection(event)));
    expect(copied.single, isNot(contains(_serverHost)));
    expect(copied.single, isNot(contains('10.0.14.23')));
    expect(jsonDecode(copied.single!), isA<Map<String, Object?>>());
  });

  testWidgets('a log\'s Copy JSON redacts the message too', (tester) async {
    final log = VpnLog(
      at: DateTime(2026, 11, 11, 12, 47, 4),
      level: VpnLogLevel.warn,
      component: 'dns',
      message: 'dial $_serverHost:443 failed',
    );
    await pumpColumn(tester, LogDetailsColumn(log: log, onClose: () {}));
    await pumpFrames(tester);

    // The raw message is on screen: the screen draws the record as it is.
    expect(find.text(log.message), findsOneWidget);

    await tester.tap(find.text('Copy JSON'));
    await pumpFrames(tester);

    expect(copied.single, copyJson(vpn.recordRedactor.log(log)));
    expect(copied.single, isNot(contains(_serverHost)));
  });

  testWidgets('an engine that reports no rule says so on the Rule line', (
    tester,
  ) async {
    await pumpColumn(
      tester,
      ConnectionDetailsColumn(
        event: connectionEvent(millisecond: 10, engine: 'xray'),
        onClose: () {},
      ),
    );
    await pumpFrames(tester);

    expect(find.text('Not reported by Xray-Core'), findsOneWidget);
  });

  testWidgets('mihomo\'s rule is the Rule value', (tester) async {
    await pumpColumn(
      tester,
      ConnectionDetailsColumn(
        event: connectionEvent(millisecond: 10, rule: 'GeoSite telegram'),
        onClose: () {},
      ),
    );
    await pumpFrames(tester);

    expect(find.text('GeoSite telegram'), findsOneWidget);
    expect(find.textContaining('Not reported'), findsNothing);
  });
}
