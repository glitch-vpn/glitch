// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/os_link_listener.dart';
import 'package:glitch/app/os_link_source.dart';
import 'package:glitch/app/receive_from_tv/receiving_link_opener.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_container_motion.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/data/net/device_link/link_client.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/features/home/application/config_sender.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';

import 'fake_link_opener.dart';
import 'fake_os_link_source.dart';
import 'fake_qr_scanner.dart';
import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'home_harness.dart';
import 'pump_screen.dart';

const toListenerLink = 'glitch://link/to-listener/192.168.1.24:41873/K7QM2X';
const fromListenerLink =
    'glitch://link/from-listener/192.168.1.24:41873/K7QM2X';

/// The home shell under an `OsLinkListener`, with the seams a link from
/// outside and a TV's link reach: the source it delivers through, the openers
/// of both directions and the camera.
class OsLinkApp {
  late FakeOsLinkSource source;
  late FakeLinkOpener<SendingLink> sending;
  late FakeLinkOpener<ReceivingLink> receiving;
  late FakeQrScanner scanner;
  late AppDatabase database;

  Future<void> pump(
    WidgetTester tester,
    ShellMode mode, {
    FakeLinkOpener<SendingLink>? sendWith,
    FakeLinkOpener<ReceivingLink>? receiveWith,
    List<Override> overrides = const [],
  }) async {
    source = FakeOsLinkSource();
    sending = sendWith ?? FakeLinkOpener.sending();
    receiving = receiveWith ?? FakeLinkOpener.receiving();
    scanner = FakeQrScanner([const ScannerReady()]);
    database = inMemoryStore();
    await pumpHome(
      tester,
      root: OsLinkListener(
        readLink: (raw) async => incomingLinkFrom(raw),
        child: const HomeShell(),
      ),
      mode: mode,
      overrides: [
        ...homeOverrides(
          db: database,
          vpn: FakeVpnService(),
          groups: [
            ProviderWithServers(
              provider: manualProvider,
              servers: [savedServer(1, 'A')],
            ),
          ],
        ),
        osLinkSourceProvider.overrideWithValue(source),
        configSenderOpenerProvider.overrideWithValue(sending.opener),
        receivingLinkOpenerProvider.overrideWithValue(receiving.opener),
        qrScannerProvider.overrideWithValue(scanner),
        ...overrides,
      ],
    );
  }

  /// Delivers [link] and lets the worker that reads it answer.
  Future<void> deliver(WidgetTester tester, String link) async {
    source.controller.add(link);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await pumpFrames(tester);
  }
}

/// The toast about a link left out, whatever it says is lost.
Finder get linkQuestion {
  final words = AppLocale.en.translations;
  return find.byWidgetPredicate(
    (widget) =>
        widget is GlitchToast &&
        [
          words.configImport.openLosesInput,
          words.configImport.openStopsDiagnostics,
          words.configImport.openDropsPrevious,
          words.configImport.openEndsTvLink,
          words.configImport.openLosesReport,
          words.configImport.openLosesReceived,
          words.linkWarning.title,
        ].contains(widget.message),
    skipOffstage: false,
  );
}

Finder get openLink => find.descendant(
  of: linkQuestion,
  matching: find.widgetWithText(
    GlitchButton,
    AppLocale.en.translations.linkWarning.open,
  ),
);

/// Presses Open once the toast takes a press.
Future<void> pressOpenLink(WidgetTester tester) async {
  await pumpPastLinkHold(tester);
  await tester.tap(openLink);
  await pumpFrames(tester);
}

/// A step opened or filled by a link takes no input until its transition has
/// ended and the guard after it has run out.
Future<void> pumpPastLinkHold(WidgetTester tester) async {
  await tester.pump(GlitchContainerMotion.sheetIn);
  await tester.pump(
    GlitchContainerMotion.externalInputGuard + const Duration(milliseconds: 1),
  );
}

/// Taps every [step] of fake time, from the call, until [taken] holds; the time
/// that passed, or null when [limit] ran out first.
Future<Duration?> tapUntilTaken(
  WidgetTester tester, {
  required Future<void> Function() tap,
  required Future<bool> Function() taken,
  Duration step = const Duration(milliseconds: 20),
  Duration limit = const Duration(seconds: 3),
}) async {
  var elapsed = Duration.zero;
  while (elapsed <= limit) {
    await tap();
    await tester.pump();
    if (await taken()) return elapsed;
    await tester.pump(step);
    elapsed += step;
  }
  return null;
}
