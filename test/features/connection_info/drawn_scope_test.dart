// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/features/connection_info/presentation/logs_view.dart';
import 'package:glitch/features/connection_info/presentation/recording_status.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';
import '../../support/tv_info_harness.dart';

/// A golden shows the rows, so it cannot see a new line rebuild the toolbar
/// or the television chrome.
void main() {
  setUpAll(loadAppFonts);

  VpnLog line(String message) => VpnLog(
    at: DateTime.utc(2026, 11, 11, 12, 47, 4),
    level: VpnLogLevel.info,
    component: 'proxy',
    message: message,
  );

  testWidgets('a new line does not rebuild the logs toolbar', (tester) async {
    final vpn = FakeVpnService()..loggedLines.add(line('already shown'));
    await pumpScreen(
      tester,
      const LogsToolbar(),
      mode: ShellMode.desktopAdvanced,
      size: const Size(1200, 800),
      overrides: inspectorOverrides(vpn),
    );
    final pause = tester.widget<GlitchButton>(
      find.byWidgetPredicate(
        (widget) => widget is GlitchButton && widget.semanticLabel == 'Pause',
      ),
    );
    vpn.emitLog(line('another line'));
    await tester.pump(Duration.zero);

    expect(
      identical(
        tester.widget<GlitchButton>(
          find.byWidgetPredicate(
            (widget) =>
                widget is GlitchButton && widget.semanticLabel == 'Pause',
          ),
        ),
        pause,
      ),
      isTrue,
    );
  });

  testWidgets('a new line does not rebuild the television level', (
    tester,
  ) async {
    await underAndroid(() async {
      final vpn = await pumpTvInfo(tester);
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      final level = tester.widget<Text>(find.text('Log level'));
      vpn.emitLog(line('another line'));
      await tester.pump(Duration.zero);
      expect(
        identical(tester.widget<Text>(find.text('Log level')), level),
        isTrue,
      );
    });
  });

  testWidgets('a new route does not rebuild the recording button', (
    tester,
  ) async {
    await underAndroid(() async {
      final vpn = await pumpTvInspector(tester);
      final button = tester.widget<RecordingButton>(
        find.byType(RecordingButton),
      );
      vpn.emitConnection(
        connectionEvent(millisecond: 1, host: 'later.example'),
      );
      await tester.pump(Duration.zero);
      expect(
        identical(
          tester.widget<RecordingButton>(find.byType(RecordingButton)),
          button,
        ),
        isTrue,
      );
    });
  });
}
