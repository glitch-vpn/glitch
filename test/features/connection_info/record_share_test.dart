// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_button_loader.dart';
import 'package:glitch/core/ui/glitch_record_preview.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/core/ui/text_sharer.dart';
import 'package:glitch/core/utils/off_ui_thread.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch/features/connection_info/application/record_share_file.dart';
import 'package:glitch/features/connection_info/presentation/connection_info_page.dart';
import 'package:glitch/core/utils/share_cache.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/launcher_identity.dart';
import '../../support/pump_screen.dart';

/// K31: Share in Logs and the Routing Inspector opens the preview of what
/// leaves, with «Hide app names» off every time.
void main() {
  setUpAll(loadAppFonts);

  late FakeVpnService vpn;
  late List<String> shared;
  late List<String> copied;
  late Directory cache;
  late List<XFile> handed;

  setUp(() {
    answerLauncherIdentity(disguised: false);
    vpn = FakeVpnService();
    shared = [];
    copied = [];
    handed = [];
    cache = Directory.systemTemp.createTempSync('record_share_test');
    captureClipboard((text) => copied.add(text!));
  });

  tearDown(() {
    if (cache.existsSync()) cache.deleteSync(recursive: true);
  });

  Future<void> pumpPage(WidgetTester tester, ShellMode mode) => pumpScreen(
    tester,
    const ConnectionInfoPage(),
    mode: mode,
    overrides: [
      ...inspectorOverrides(vpn),
      textSharerProvider.overrideWithValue((text) async => shared.add(text)),
      recordShareTargetProvider.overrideWithValue(
        RecordShareTarget(
          cacheDirectory: () async => cache,
          shareSheet: (params) async {
            handed.addAll(params.files ?? const []);
            return const ShareResult('', ShareResultStatus.success);
          },
          clock: () => DateTime.utc(2026, 12, 7, 17, 11),
          offUiThread:
              <T>(FutureOr<T> Function() computation) async =>
                  await computation(),
        ),
      ),
      connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
        const ConnectionInfo(
          phase: ConnectionPhase.disconnected,
          node: null,
          stats: null,
          ipv4: AddressUnavailable(AddressPhrase.pending),
          ipv6: AddressUnavailable(AddressPhrase.pending),
        ),
      ),
    ],
    settle: false,
    tickersEnabled: true,
  );

  String preview(WidgetTester tester) =>
      tester.widget<GlitchRecordPreview>(find.byType(GlitchRecordPreview)).text;

  bool hidden(WidgetTester tester) =>
      tester.widget<GlitchRowToggle>(find.byType(GlitchRowToggle)).value;

  Future<void> openFromLogs(WidgetTester tester, ShellMode mode) async {
    vpn.loggedLines.add(
      VpnLog(
        at: DateTime.utc(2026, 11, 11, 12, 47, 4),
        level: VpnLogLevel.info,
        component: 'mihomo',
        message:
            '[TCP] 192.0.2.44:51234(chrome.exe) --> a.example.com:443 '
            'match ProcessName(chrome.exe)',
      ),
    );
    await pumpPage(tester, mode);
    await pumpFrames(tester);
    if (!mode.isDesktopScope) {
      await tester.tap(find.text('Logs'));
      await pumpFrames(tester);
    }
    await tester.tap(findIconButton('Share'));
    await pumpFrames(tester);
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
    group('in Logs on $mode', () {
      testWidgets('opens with the names shown and the switch off', (
        tester,
      ) async {
        await openFromLogs(tester, mode);

        expect(find.text('Hide app names'), findsOneWidget);
        expect(hidden(tester), isFalse);
        expect(preview(tester), contains('(chrome.exe)'));
        expect(preview(tester), contains('ProcessName(chrome.exe)'));
        expect(preview(tester), isNot(contains('192.0.2.44')));
        expect(shared, isEmpty);
        expect(copied, isEmpty);
      });

      testWidgets('the switch masks the names in the preview as it flips', (
        tester,
      ) async {
        await openFromLogs(tester, mode);

        await tester.tap(find.text('Hide app names'));
        await pumpFrames(tester);

        expect(hidden(tester), isTrue);
        expect(preview(tester), contains('ProcessName(<app>)'));
        expect(preview(tester), isNot(contains('chrome')));

        await tester.tap(find.text('Hide app names'));
        await pumpFrames(tester);
        expect(preview(tester), contains('ProcessName(chrome.exe)'));
      });

      testWidgets('Copy copies exactly the preview', (tester) async {
        await openFromLogs(tester, mode);
        await tester.tap(find.text('Hide app names'));
        await pumpFrames(tester);

        await tester.tap(find.text('Copy'));
        await pumpFrames(tester);

        expect(copied, [preview(tester)]);
        expect(shared, isEmpty);
      });

      testWidgets(
        'Share writes the preview to a text file and hands that over',
        (tester) async {
          await openFromLogs(tester, mode);

          final share = tester.widget<GlitchButton>(
            find.widgetWithText(GlitchButton, 'Share'),
          );
          await tester.runAsync(() async {
            share.onPressed!();
            await Future<void>.delayed(const Duration(milliseconds: 300));
          });
          await pumpFrames(tester);

          expect(shared, isEmpty);
          expect(copied, isEmpty);
          final file = handed.single;
          expect(file.mimeType, textPlainMimeType);
          expect(p.basename(file.path), 'glitch-logs-20261207T171100Z.txt');
          expect(File(file.path).readAsStringSync(), preview(tester));
          expect(
            File(file.path).readAsStringSync(),
            contains('ProcessName(chrome.exe)'),
          );
        },
      );

      testWidgets('reopening starts off again', (tester) async {
        await openFromLogs(tester, mode);
        await tester.tap(find.text('Hide app names'));
        await pumpFrames(tester);
        expect(hidden(tester), isTrue);

        Navigator.of(tester.element(find.byType(GlitchRecordPreview))).pop();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await pumpFrames(tester);
        expect(find.byType(GlitchRecordPreview), findsNothing);

        await tester.tap(findIconButton('Share'));
        await pumpFrames(tester);

        expect(hidden(tester), isFalse);
        expect(preview(tester), contains('ProcessName(chrome.exe)'));
      });
    });
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
    testWidgets('with no records Copy and Share are disabled on $mode', (
      tester,
    ) async {
      await pumpPage(tester, mode);
      await pumpFrames(tester);
      if (!mode.isDesktopScope) {
        await tester.tap(find.text('Logs'));
        await pumpFrames(tester);
      }
      await tester.tap(findIconButton('Share'));
      await pumpFrames(tester);

      expect(preview(tester), isEmpty);
      for (final label in ['Copy', 'Share']) {
        final button = tester.widget<GlitchButton>(
          find.widgetWithText(GlitchButton, label),
        );
        expect(button.onPressed, isNull, reason: label);
      }
    });
  }

  test('the system sharer refuses an empty text instead of throwing', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(textSharerProvider)('');
  });

  testWidgets('the Routing Inspector shares its rows through the same sheet', (
    tester,
  ) async {
    await pumpPage(tester, ShellMode.desktopAdvanced);
    await pumpFrames(tester);
    await tester.tap(find.text('Routing Inspector'));
    await pumpFrames(tester);
    await startInspectorRecording(tester);
    vpn.emitConnection(
      connectionEvent(
        millisecond: 5,
        host: 'netflix.com',
        rule: 'ProcessName(chrome.exe)',
      ),
    );
    await pumpFrames(tester);

    await tester.tap(findIconButton('Share'));
    await pumpFrames(tester);
    expect(hidden(tester), isFalse);
    expect(preview(tester), contains('[ProcessName(chrome.exe)]'));
    expect(preview(tester), isNot(contains('10.0.14.23')));

    await tester.tap(find.text('Hide app names'));
    await pumpFrames(tester);
    expect(preview(tester), contains('[ProcessName(<app>)]'));
  });

  testWidgets(
    'Share builds its panel before lines arrive and computes hidden-apps only '
    'when the toggle is first turned',
    (tester) async {
      final gates = <Completer<void>>[];
      vpn.loggedLines.add(
        VpnLog(
          at: DateTime.utc(2026, 11, 11, 12, 47, 4),
          level: VpnLogLevel.info,
          component: 'mihomo',
          message:
              '[TCP] 192.0.2.44:51234(chrome.exe) --> a.example.com:443 '
              'match ProcessName(chrome.exe)',
        ),
      );

      await pumpScreen(
        tester,
        const ConnectionInfoPage(),
        mode: ShellMode.desktopAdvanced,
        overrides: [
          ...inspectorOverrides(vpn),
          offUiThreadProvider.overrideWithValue(<T>(
            FutureOr<T> Function() computation,
          ) async {
            final gate = Completer<void>();
            gates.add(gate);
            await gate.future;
            return await computation();
          }),
          connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
            const ConnectionInfo(
              phase: ConnectionPhase.disconnected,
              node: null,
              stats: null,
              ipv4: AddressUnavailable(AddressPhrase.pending),
              ipv6: AddressUnavailable(AddressPhrase.pending),
            ),
          ),
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      await tester.tap(findIconButton('Share'));
      await pumpFrames(tester);

      // Panel is already open in its loading state; only visible-apps started.
      expect(find.text('Hide app names'), findsOneWidget);
      expect(find.byType(GlitchButtonLoader), findsOneWidget);
      expect(find.byType(GlitchRecordPreview), findsNothing);
      expect(gates, hasLength(1));
      for (final label in ['Copy', 'Share']) {
        final button = tester.widget<GlitchButton>(
          find.widgetWithText(GlitchButton, label),
        );
        expect(
          button.onPressed,
          isNull,
          reason: '$label disabled while loading',
        );
      }

      // Complete visible-apps redaction.
      gates.first.complete();
      await pumpFrames(tester);

      expect(find.byType(GlitchButtonLoader), findsNothing);
      expect(preview(tester), contains('ProcessName(chrome.exe)'));
      expect(gates, hasLength(1), reason: 'hidden-apps not computed yet');

      // Flipping the toggle starts hidden-apps redaction on a worker.
      await tester.tap(find.text('Hide app names'));
      await pumpFrames(tester);

      expect(gates, hasLength(2));
      expect(find.byType(GlitchButtonLoader), findsOneWidget);
      expect(find.byType(GlitchRecordPreview), findsNothing);

      gates[1].complete();
      await pumpFrames(tester);

      expect(preview(tester), contains('ProcessName(<app>)'));
      expect(preview(tester), isNot(contains('chrome')));

      // Toggling back and forth reuses cached results without new workers.
      await tester.tap(find.text('Hide app names'));
      await pumpFrames(tester);
      expect(preview(tester), contains('ProcessName(chrome.exe)'));
      await tester.tap(find.text('Hide app names'));
      await pumpFrames(tester);
      expect(preview(tester), contains('ProcessName(<app>)'));
      expect(gates, hasLength(2));
    },
  );

  testWidgets(
    'Share stops loading and shows an error toast when the worker fails',
    (tester) async {
      vpn.loggedLines.add(
        VpnLog(
          at: DateTime.utc(2026, 11, 11, 12, 47, 4),
          level: VpnLogLevel.info,
          component: 'mihomo',
          message: 'line',
        ),
      );
      await pumpScreen(
        tester,
        const ConnectionInfoPage(),
        mode: ShellMode.desktopAdvanced,
        overrides: [
          ...inspectorOverrides(vpn),
          offUiThreadProvider.overrideWithValue(
            <T>(FutureOr<T> Function() computation) =>
                Future<T>.error(StateError('worker failed')),
          ),
          connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
            const ConnectionInfo(
              phase: ConnectionPhase.disconnected,
              node: null,
              stats: null,
              ipv4: AddressUnavailable(AddressPhrase.pending),
              ipv6: AddressUnavailable(AddressPhrase.pending),
            ),
          ),
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      await tester.tap(findIconButton('Share'));
      await pumpFrames(tester);

      expect(find.byType(GlitchButtonLoader), findsNothing);
      expect(find.text("Data can't be read"), findsOneWidget);
      for (final label in ['Copy', 'Share']) {
        final button = tester.widget<GlitchButton>(
          find.widgetWithText(GlitchButton, label),
        );
        expect(button.onPressed, isNull, reason: label);
      }
    },
  );
}
