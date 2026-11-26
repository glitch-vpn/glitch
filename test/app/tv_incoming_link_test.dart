// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_container_motion.dart';
import 'package:glitch_vpn/core/ui/tv_screen.dart';
import 'package:glitch_vpn/core/utils/picked_text_file.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/application/config_file_picker.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';
import 'package:glitch_vpn/features/home/application/pasted_link_reader.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_add_config.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/os_link_app.dart';
import '../support/pump_screen.dart';
import '../support/tv_add_harness.dart';
import '../support/tv_harness.dart';

// A config link from outside on the television opens TV21 and never the
// phone's panel; with TV18 to TV21 already open it leaves what is there.

final _labels = AppLocale.en.translations.addConfig;
const _vless =
    'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
    '?type=tcp&security=none#Amsterdam%201';
final _serverLink = 'glitchvpn://import/${base64Text(_vless)}';
const _typedServer =
    'vless://11111111-2222-3333-4444-555555555555@a.example.net:443#Mine';
const _typed = 'https://sub.example.net/api/v1/client/subscribe?token=ab12';

/// Where the flow is registered, read from the container taken while the
/// shell is built: it is not built while TV21 covers it.
OpenAddConfig _openAddConfig(WidgetTester tester) =>
    _container.read(openAddConfigProvider);

late ProviderContainer _container;

void _takeContainer(WidgetTester tester) {
  _container = ProviderScope.containerOf(
    tester.element(find.byType(HomeShell)),
  );
}

String? _focused() => FocusManager.instance.primaryFocus?.debugLabel;

void main() {
  setUpAll(loadAppFonts);

  final app = OsLinkApp();

  testWidgets('with no flow open opens TV21 on the link, holding Add until '
      'the guard has passed', (tester) async {
    await app.pump(tester, ShellMode.television);
    _takeContainer(tester);

    await app.deliver(tester, _serverLink);

    expect(find.byType(TvScreen), findsOneWidget);
    expect(_openAddConfig(tester).flow?.confirming, isNotNull);
    expect(find.text(_labels.submit), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await pumpFrames(tester);
    expect(_openAddConfig(tester).flow?.confirming, isNotNull);

    await tester.pump(
      GlitchContainerMotion.externalInputGuard + const Duration(seconds: 1),
    );
    await pumpFrames(tester);
    expect(_focused(), _labels.submit);
  });

  Future<void> openTvAddFlow(
    WidgetTester tester, {
    PickedTextFile picked = const NothingPicked(),
  }) async {
    await app.pump(
      tester,
      ShellMode.television,
      overrides: [
        configFilePickerProvider.overrideWithValue(
          FakeConfigFilePicker(picked),
        ),
        pastedLinkReaderProvider.overrideWithValue(readLinkAtOnce),
      ],
    );
    _takeContainer(tester);
    final shell = tester.element(find.byType(HomeShell));
    unawaited(pushTvAddConfig(shell, shell as WidgetRef));
    await pumpFrames(tester);
  }

  testWidgets('over TV18, with nothing typed, goes on to TV21 on the link', (
    tester,
  ) async {
    await openTvAddFlow(tester);
    final flow = _openAddConfig(tester).flow!;
    expect(find.text(_labels.tvTypeLink), findsOneWidget);

    await app.deliver(tester, _serverLink);

    expect(_openAddConfig(tester).flow, same(flow));
    expect(flow.confirming, isNotNull);
    expect(find.text(_labels.tvTypeLink), findsNothing);
    expect(find.text(_labels.submit), findsOneWidget);

    await tester.pump(
      GlitchContainerMotion.externalInputGuard + const Duration(seconds: 1),
    );
    await pumpFrames(tester);
    expect(_focused(), _labels.submit);
  });

  testWidgets('over TV21 on a typed subscription, a flow in use, leaves the '
      'text', (tester) async {
    await openTvAddFlow(tester);
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.select,
    ]);
    await tester.enterText(find.byType(EditableText).last, _typed);
    await pumpFrames(tester);
    await pressKeyboardDone(tester);
    final flow = _openAddConfig(tester).flow!;
    expect(flow.input.text, _typed);
    expect(flow.isInUse, isTrue);

    await app.deliver(tester, _serverLink);

    expect(_openAddConfig(tester).flow, same(flow));
    expect(flow.confirming, isNull);
    expect(flow.input.text, _typed);
  });

  Future<void> openTypingOverlay(WidgetTester tester) => pressKeys(tester, [
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.select,
  ]);

  int screens() => find.byType(TvScreen, skipOffstage: false).evaluate().length;

  testWidgets('over TV21 on a typed single server leaves the server', (
    tester,
  ) async {
    await openTvAddFlow(tester);
    await openTypingOverlay(tester);
    await tester.enterText(find.byType(EditableText).last, _typedServer);
    await pumpFrames(tester);
    await pressKeyboardDone(tester);
    final flow = _openAddConfig(tester).flow!;
    expect(flow.step, AddConfigStep.rawConfig);

    await app.deliver(tester, _serverLink);

    expect(flow.confirming, isNull);
    expect(flow.input.text, _typedServer);
    expect(screens(), 2);
  });

  testWidgets('during the typing overlay, leaves what is typed there', (
    tester,
  ) async {
    await openTvAddFlow(tester);
    await openTypingOverlay(tester);
    await tester.enterText(find.byType(EditableText).last, _typedServer);
    await pumpFrames(tester);
    final flow = _openAddConfig(tester).flow!;

    await app.deliver(tester, _serverLink);
    expect(flow.confirming, isNull);
    expect(flow.inputHeld, isFalse);

    await pressKeyboardDone(tester);
    await tester.pump(
      GlitchContainerMotion.externalInputGuard + const Duration(seconds: 1),
    );
    await pumpFrames(tester);

    expect(flow.confirming, isNull);
    expect(flow.input.text, _typedServer);
    expect(screens(), 2);
  });

  testWidgets('during the typing overlay, leaves no hold when it is closed '
      'and the next import shows the file', (tester) async {
    await openTvAddFlow(tester, picked: const PickedText(_typedServer));
    await openTypingOverlay(tester);
    final flow = _openAddConfig(tester).flow!;

    await app.deliver(tester, _serverLink);
    await tester.binding.handlePopRoute();
    await pumpFrames(tester);
    await tester.tap(find.text(AppLocale.en.translations.common.cancel));
    await pumpFrames(tester);

    expect(flow.confirming, isNull);
    expect(flow.inputHeld, isFalse);

    await pressKeys(tester, [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.select,
    ]);
    await tester.pump(const Duration(seconds: 1));
    await pumpFrames(tester);

    expect(flow.confirming, isNull);
    expect(flow.input.text, _typedServer);
    expect(screens(), 2);
  });

  testWidgets('during TV19 is left out', (tester) async {
    await openTvAddFlow(tester);
    await pressKeys(tester, [LogicalKeyboardKey.select]);
    final flow = _openAddConfig(tester).flow!;
    final shownBefore = screens();

    await app.deliver(tester, _serverLink);

    expect(flow.confirming, isNull);
    expect(flow.inputHeld, isFalse);
    expect(screens(), shownBefore);
  });
}
