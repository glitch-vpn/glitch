// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/copy_button.dart';
import '../../support/home_harness.dart';
import '../../support/move_host.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

// The move confirmation in the three containers (AS18, AP13, AM21), its refusal
// of a local address (AS19, AP14, AM22) and what each way out does. Every
// address is made up.
final _labels = AppLocale.en.translations;
final _words = _labels.subscriptionMove;
const _target = 'https://sub.securenet.net/api/v1/token/c41d0e77b9';
const _localTarget = 'http://192.168.1.20/api/v1/token/c41d0e77b9';
const _storedMasked = 'https://sub.securenet.io/********';
const _targetMasked = 'https://sub.securenet.net/********';

void main() {
  setUpAll(loadAppFonts);

  late String? clipboard;

  setUp(() {
    clipboard = null;
    captureClipboard((text) => clipboard = text);
  });

  Future<({BuildContext context, WidgetRef ref})> open(
    WidgetTester tester, {
    required String target,
    ShellMode mode = ShellMode.mobile,
    String stored = moveStoredAddress,
    bool onUsersNetwork = false,
  }) async {
    final overrides = await moveOverrides(storedAddress: stored);
    final host = await pumpPanelHost(
      tester,
      overrides: overrides.overrides,
      mode: mode,
    );
    await openMove(
      tester,
      context: host.context,
      ref: host.ref,
      target: target,
      stored: stored,
      onUsersNetwork: onUsersNetwork,
    );
    return (context: host.context, ref: host.ref);
  }

  Future<String> storedAddress(WidgetRef ref) =>
      ref.read(subscriptionRepositoryProvider).subscriptionUrl(moveProviderId);

  for (final shell in goldenShells.entries) {
    group('on ${shell.key}', () {
      testWidgets('names the provider and both addresses, masked', (
        tester,
      ) async {
        await open(tester, target: _target, mode: shell.value);

        expect(find.text(_words.title), findsOneWidget);
        expect(find.text('SecureNet VPN'), findsOneWidget);
        expect(
          find.text(_labels.connectionInfo.provider.toUpperCase()),
          findsOne,
        );
        expect(find.text(_words.row.current), findsOneWidget);
        expect(find.text(_words.row.proposed), findsOneWidget);
        expect(find.text(_storedMasked), findsOneWidget);
        expect(find.text(_targetMasked), findsOneWidget);
        expect(find.text(_target), findsNothing);
        expect(find.text(_words.move), findsOneWidget);
        expect(find.text(_words.keep), findsOneWidget);
        expect(find.text(_labels.addConfig.insecureLink), findsNothing);
        expect(find.text(_words.refused), findsNothing);
      });

      testWidgets('a local address is refused, with Keep only', (tester) async {
        await open(tester, target: _localTarget, mode: shell.value);

        expect(find.text(_words.refused), findsOneWidget);
        expect(find.text(_words.move), findsNothing);
        expect(find.text(_words.keep), findsOneWidget);
        expect(find.text('http://192.168.1.20/********'), findsOneWidget);
      });
    });
  }

  testWidgets('a local address under a local one shows the warning and stays '
      'movable', (tester) async {
    await open(
      tester,
      target: 'https://192.168.1.21/sub',
      stored: 'https://192.168.1.20/sub',
      onUsersNetwork: true,
    );

    expect(find.text(_labels.addConfig.localLink), findsOneWidget);
    expect(find.text(_words.move), findsOneWidget);
  });

  testWidgets('Move stores the new address and fetches from it', (
    tester,
  ) async {
    final opened = await open(tester, target: _target);

    await tester.tap(find.text(_words.move));
    await tester.pumpAndSettle();

    expect(await storedAddress(opened.ref), _target);
    expect(CountingRefresh.refreshed, [moveProviderId]);
    expect(opened.ref.read(moveOffersProvider).next, isNull);
    expect(find.text(_words.title), findsNothing);
  });

  testWidgets('Keep leaves the address and the same target is not offered '
      'again', (tester) async {
    final opened = await open(tester, target: _target);

    await tester.tap(find.text(_words.keep));
    await tester.pumpAndSettle();

    final offers = opened.ref.read(moveOffersProvider);
    expect(await storedAddress(opened.ref), moveStoredAddress);
    expect(CountingRefresh.refreshed, isEmpty);
    considerMove(offers, _target);
    expect(offers.next, isNull);
    considerMove(offers, 'https://another.securenet.net/token');
    expect(offers.next, isNull);
  });

  testWidgets('Move applies only the address the user was shown', (
    tester,
  ) async {
    final opened = await open(tester, target: _target);
    considerMove(
      opened.ref.read(moveOffersProvider),
      'https://another.securenet.net/token',
    );

    await tester.tap(find.text(_words.move));
    await tester.pumpAndSettle();

    expect(await storedAddress(opened.ref), moveStoredAddress);
    expect(CountingRefresh.refreshed, isEmpty);
  });

  testWidgets('Esc keeps the current address on the desktop', (tester) async {
    final opened = await open(
      tester,
      target: _target,
      mode: ShellMode.desktopSimple,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text(_words.title), findsNothing);
    expect(await storedAddress(opened.ref), moveStoredAddress);
    expect(opened.ref.read(moveOffersProvider).next, isNull);
  });

  testWidgets('back keeps the current address on the phone', (tester) async {
    final opened = await open(tester, target: _target);

    await Navigator.of(opened.context).maybePop();
    await tester.pumpAndSettle();

    expect(find.text(_words.title), findsNothing);
    expect(await storedAddress(opened.ref), moveStoredAddress);
    expect(opened.ref.read(moveOffersProvider).next, isNull);
  });

  testWidgets('either address is shown and copied on request', (tester) async {
    await open(tester, target: _target);
    final accessibility = _labels.accessibility;

    await tester.tap(findIconButton(accessibility.showAddress).last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(_target), findsOneWidget);

    await tester.tap(findIconButton(accessibility.copy).last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(clipboard, _target);

    await tester.tap(findIconButton(accessibility.copy).first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(clipboard, moveStoredAddress);
  });
}
