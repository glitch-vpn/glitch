// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn/features/connection_info/application/logs_controller.dart';
import 'package:glitch_vpn/features/connection_info/presentation/info_toolbar.dart';
import 'package:glitch_vpn/features/connection_info/presentation/logs_view.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/pump_screen.dart';

VpnLog _line(int second, VpnLogLevel level, String component, String message) =>
    VpnLog(
      at: DateTime(2026, 11, 11, 12, 47, 4 + second, 349),
      level: level,
      component: component,
      message: message,
    );

final _debugLines = [
  _line(0, VpnLogLevel.info, 'proxy', 'XtlsPadding 59 1254 2'),
  _line(1, VpnLogLevel.debug, 'dns', 'cache hit for example.com A'),
  _line(2, VpnLogLevel.warn, 'Xray/Inbound', 'connection reset by peer'),
  _line(3, VpnLogLevel.error, 'mihomo', 'dial tcp 192.0.2.10:443: i/o timeout'),
  _line(
    4,
    VpnLogLevel.info,
    'proxy',
    'Xtls Unpadding new block, content 2848 padding 53 command 0, then a '
        'message long enough to be cut with an ellipsis on every shell',
  ),
  _line(5, VpnLogLevel.fatal, 'AWG', 'device closed'),
];

/// What the core would send at [level]: it filters, the screen does not.
List<VpnLog> _at(LogLevelChoice level) => switch (level) {
  LogLevelChoice.off => const [],
  LogLevelChoice.errors => [
    for (final line in _debugLines)
      if (line.level == VpnLogLevel.error || line.level == VpnLogLevel.fatal)
        line,
  ],
  LogLevelChoice.info => [
    for (final line in _debugLines)
      if (line.level != VpnLogLevel.debug) line,
  ],
  LogLevelChoice.debug => _debugLines,
};

Future<FakeVpnService> _service(LogLevelChoice level) async {
  final service = FakeVpnService();
  await service.setLogLevel(level);
  service.loggedLines.addAll(_at(level));
  return service;
}

const _shells = {
  'mobile': ShellMode.mobile,
  'advanced': ShellMode.desktopAdvanced,
};

/// A shell supplies the Material ancestor that gives text no underline.
Widget _frame(Widget child) =>
    framed(Material(type: MaterialType.transparency, child: child));

/// The advanced Info's Logs tab as the page builds it: the toolbar over the
/// table.
class _LogsTab extends StatelessWidget {
  const _LogsTab({this.selected});

  final VpnLog? selected;

  @override
  Widget build(BuildContext context) => InfoTabBody(
    toolbar: const LogsToolbar(),
    table: LogsView(selected: selected, onSelected: (_) {}),
  );
}

typedef _Act = Future<void> Function(WidgetTester tester);

Future<void> _pause(WidgetTester tester) async {
  ProviderScope.containerOf(
    tester.element(find.byType(LogsView)),
  ).read(logsControllerProvider.notifier).togglePause();
  await pumpFrames(tester);
}

Future<void> _search(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField), 'proxy');
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  final states = <String, ({LogLevelChoice level, _Act? act})>{
    'empty': (level: LogLevelChoice.off, act: null),
    'errors': (level: LogLevelChoice.errors, act: null),
    'info': (level: LogLevelChoice.info, act: null),
    'debug': (level: LogLevelChoice.debug, act: null),
    'paused': (level: LogLevelChoice.debug, act: _pause),
    'searching': (level: LogLevelChoice.debug, act: _search),
  };

  for (final shell in _shells.entries) {
    for (final state in states.entries) {
      for (final variant in goldenVariants.entries) {
        // Design golden: IM2 goldens/logs_info_mobile
        testWidgets('logs ${state.key} ${shell.key} ${variant.key}', (
          tester,
        ) async {
          final service = await _service(state.value.level);
          final phone = shell.value == ShellMode.mobile;
          await pumpScreen(
            tester,
            _frame(phone ? LogsScreen(onBack: () {}) : const _LogsTab()),
            mode: shell.value,
            // The advanced body: the window less the rail, under the strip and
            // the tabs.
            size: phone ? null : const Size(1124, 420),
            variant: variant.value,
            // Riverpod schedules the rebuild a toggle or a search asks for on a
            // ticker, which a muted pump never runs.
            tickersEnabled: state.value.act != null,
            overrides: [vpnServiceProvider.overrideWithValue(service)],
          );
          await state.value.act?.call(tester);

          await expectLater(
            find.byKey(frameKey),
            matchesGoldenFile(
              'goldens/logs_${state.key}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }

  for (final shell in _shells.entries) {
    testWidgets('logs selected row ${shell.key}', (tester) async {
      final service = await _service(LogLevelChoice.info);
      final phone = shell.value == ShellMode.mobile;
      final selected = service.loggedLines[2];
      await pumpScreen(
        tester,
        _frame(
          phone
              ? LogsScreen(
                onBack: () {},
                selected: selected,
                onSelected: (_) {},
              )
              : _LogsTab(selected: selected),
        ),
        mode: shell.value,
        size: phone ? null : const Size(1124, 420),
        overrides: [vpnServiceProvider.overrideWithValue(service)],
      );
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/logs_selected_${shell.key}_dark.png'),
      );
    });
  }
}
