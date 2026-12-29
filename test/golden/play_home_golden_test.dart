// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/play_button.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/features/home/presentation/provider_words_card.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/focus_ring.dart';
import '../support/fixtures.dart';
import '../support/golden_frames.dart';
import '../support/play_home_harness.dart';
import '../support/pump_screen.dart';
import '../support/small_phone.dart';
import '../support/tv_harness.dart' show homeGroups;

// Flow L's pages as K42 draws them: the phone, the desktop's Standard window
// and the tablet held upright, in the two themes. A golden cannot see a tap or
// a scroll, which the widget tests of the page drive.

final _labels = AppLocale.en.translations;

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) => goldenFrames(
  file: 'play_home',
  name: name,
  label: label,
  pump: pump,
  variants: goldenVariants,
);

/// Android's bars with gesture navigation, as the frames of what stays draw them.
const _gestureBars = FakeViewPadding(top: 24, bottom: 24);
const _playPhone640 = Size(360, 640);

/// The long list between the system's bars, scrolled to Germany where
/// [scrolled].
Future<void> _pumpBetweenBars(
  WidgetTester tester,
  ThemeVariant variant,
  Size size, {
  bool scrolled = true,
}) async {
  useSystemBars(tester, _gestureBars);
  await pumpPlayHome(
    tester,
    variant: variant,
    size: size,
    connected: true,
    groups: homeGroups(long: true),
  );
  if (!scrolled) return;
  await tester.tap(find.text('Germany'));
  await pumpFrames(tester, frames: 12);
}

/// A tap on the head's name, which carries the arrow after it.
Future<void> _openProviderSheet(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(ProviderPaneHead),
      matching: find.textContaining('Example VPN'),
    ),
  );
}

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(EditableText).last, query);
  await pumpFrames(tester);
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb', 'pl', 'se', 'fr']);
  });

  // Design golden: LM1 goldens/play_home_lm1
  _frames('lm1', 'not connected', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant);
  });

  // Advanced uses the servers table. The tablet shares Home with Play.
  for (final mode in [
    for (final shell in goldenShells.entries.where(
      (shell) => shell.value != ShellMode.desktopAdvanced,
    ))
      shell.value,
    ShellMode.tablet,
  ]) {
    _frames('refused_${mode.name}', 'the provider’s refusal', (
      tester,
      variant,
    ) async {
      await pumpPlayHome(
        tester,
        mode: mode,
        variant: variant,
        subscriptions: {
          2: subscriptionWithProvider(
            providerId: 2,
            state: SubscriptionState.rejected,
            refusalText: 'Renew at https://pay.example/plan',
          ),
        },
      );
      expect(
        mode == ShellMode.mobile
            ? find.byType(RefusalCard)
            : find.text('Renew at https://pay.example/plan'),
        findsOneWidget,
      );
    });
  }

  // Design golden: LM2 goldens/play_home_lm2
  _frames('lm2', 'connecting', (tester, variant) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      phase: ConnectionPhase.connecting,
    );
  });

  // Design golden: LM3 goldens/play_home_lm3
  _frames('lm3', 'connected', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, connected: true);
  });

  // Design golden: LM4 goldens/play_home_lm4
  _frames('lm4', 'error', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, phase: ConnectionPhase.error);
  });

  // Design golden: LM5 goldens/play_home_lm5
  _frames('lm5', 'before the first status', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, collecting: true);
  });

  // Design golden: LM6 goldens/play_home_lm6
  _frames('lm6', 'no servers', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, groups: const []);
  });

  // Design golden: LM7 goldens/play_home_lm7
  _frames('lm7', 'scrolled to Germany', (tester, variant) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      groups: homeGroups(long: true),
    );
    await tester.tap(find.text('Germany'));
    await pumpFrames(tester, frames: 12);
  });

  // Design golden: LM8 goldens/play_home_lm8
  _frames('lm8', 'a long press on Amsterdam 2', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant);
    await longPress(tester, find.text('Amsterdam 2'));
    expect(find.text(_labels.serverSelection.serverMenu.checkPing), findsOne);
  });

  // Design golden: LM9 goldens/play_home_lm9
  _frames('lm9', 'narrow screen', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, size: playPhoneNarrow);
  });

  // Design golden: LM11 goldens/play_home_lm11
  _frames('lm11', 'Reduce motion, connecting', (tester, variant) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      reduceMotion: true,
      phase: ConnectionPhase.connecting,
    );
  });

  // Design golden: LM14 goldens/play_home_lm14
  _frames('lm14', 'the provider head and its search', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, size: playPhone360);
  });

  // Design golden: LM15 goldens/play_home_lm15
  _frames('lm15', 'Choose a provider', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, size: playPhone360);
    await _openProviderSheet(tester);
    await pumpFrames(tester, frames: 14);
    expect(find.text(_labels.serverSelection.chooseProvider), findsOne);
  });

  // Design golden: LM20 goldens/play_home_lm20
  _frames('lm20', 'search inside the provider', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, size: playPhone360);
    await _search(tester, 'Amst');
  });

  // Design golden: LM21 goldens/play_home_lm21
  _frames('lm21', 'nothing found', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, size: playPhone360);
    await _search(tester, 'Tokyo');
  });

  // Design golden: LM22 goldens/play_home_lm22
  _frames('lm22', 'search across every server', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, size: playPhone360);
    await _openProviderSheet(tester);
    await pumpFrames(tester, frames: 14);
    await _search(tester, 'in');
  });

  // Design golden: LM23 goldens/play_home_lm23
  _frames('lm23', 'disconnecting', (tester, variant) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      phase: ConnectionPhase.disconnecting,
    );
  });

  // Design golden: LM24 goldens/play_home_lm24
  _frames('lm24', 'reconnecting', (tester, variant) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      connected: true,
      linkLost: true,
    );
  });

  // Design golden: LM25 goldens/play_home_lm25
  _frames('lm25', 'narrow screen, connected', (tester, variant) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      size: playPhoneNarrow,
      connected: true,
    );
  });

  // Design golden: LM54 goldens/play_home_lm54
  _frames('lm54', 'scrolled, room for four servers', (tester, variant) async {
    await _pumpBetweenBars(tester, variant, playPhone360);
  });

  // Design golden: LM55 goldens/play_home_lm55
  _frames('lm55', 'a short phone at rest', (tester, variant) async {
    await _pumpBetweenBars(tester, variant, _playPhone640, scrolled: false);
  });

  // Design golden: LM56 goldens/play_home_lm56
  _frames('lm56', 'scrolled, room for three servers', (tester, variant) async {
    await _pumpBetweenBars(tester, variant, _playPhone640);
  });

  // Design golden: LM59 goldens/play_home_lm59
  _frames('lm59', 'scrolled at text size 1.5', (tester, variant) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpBetweenBars(tester, variant, playPhone360);
  });

  // Design golden: LM60 goldens/play_home_lm60
  _frames('lm60', 'a search with the keyboard up', (tester, variant) async {
    useSystemBars(tester, _gestureBars);
    await pumpPlayHome(tester, variant: variant, size: _playPhone640);
    await _search(tester, 'Amst');
    await raiseKeyboard(tester);
  });

  // Design golden: LS1 goldens/play_home_ls1
  _frames('ls1', 'desktop, not connected', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, mode: ShellMode.desktopSimple);
  });

  // Design golden: LS2 goldens/play_home_ls2
  _frames('ls2', 'desktop, connected, the cursor over a row', (
    tester,
    variant,
  ) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      mode: ShellMode.desktopSimple,
      connected: true,
    );
    await hoverOver(tester, settle: false, find.text('Amsterdam 3'));
  });

  // Design golden: LS4 goldens/play_home_ls4
  _frames('ls4', 'desktop, the cursor over a provider', (
    tester,
    variant,
  ) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      mode: ShellMode.desktopSimple,
      connected: true,
    );
    await hoverOver(tester, settle: false, find.text('SecureNet VPN'));
  });

  // Design golden: LS8 goldens/play_home_ls8
  _frames('ls8', 'desktop, search across every server', (
    tester,
    variant,
  ) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      mode: ShellMode.desktopSimple,
      groups: homeGroups(many: true),
    );
    await _search(tester, 'vpn');
    await hoverOver(tester, settle: false, find.text('Mug VPN 2'));
  });

  // Design golden: LS9 goldens/play_home_ls9
  _frames('ls9', 'desktop, nothing found', (tester, variant) async {
    await pumpPlayHome(tester, variant: variant, mode: ShellMode.desktopSimple);
    await _search(tester, 'Tokyo');
  });

  // Design golden: LS10 goldens/play_home_ls10
  _frames('ls10', 'desktop, connecting', (tester, variant) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      mode: ShellMode.desktopSimple,
      phase: ConnectionPhase.connecting,
    );
  });

  // Design golden: LS11 goldens/play_home_ls11
  _frames('ls11', 'desktop, error, the keyboard on Play', (
    tester,
    variant,
  ) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      mode: ShellMode.desktopSimple,
      phase: ConnectionPhase.error,
    );
    final ring = focusRing(within: find.byType(PlayButton), variant: variant);
    for (var tab = 0; tab < 20 && ring.evaluate().isEmpty; tab++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await pumpFrames(tester, frames: 2);
    }
    expect(ring, findsOne);
  });

  // Design golden: LS17 goldens/play_home_ls17
  _frames('ls17', 'desktop, the kill switch holds', (tester, variant) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      mode: ShellMode.desktopSimple,
      extraOverrides: [windowsKillSwitchHoldsProvider.overrideWithValue(true)],
    );
  });

  // Design golden: LS18 goldens/play_home_ls18
  _frames('ls18', 'desktop, error, the kill switch holds', (
    tester,
    variant,
  ) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      mode: ShellMode.desktopSimple,
      phase: ConnectionPhase.error,
      extraOverrides: [windowsKillSwitchHoldsProvider.overrideWithValue(true)],
    );
  });

  // Design golden: LS19 goldens/play_home_ls19
  _frames('ls19', 'desktop, no servers, the kill switch holds', (
    tester,
    variant,
  ) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      mode: ShellMode.desktopSimple,
      groups: const [],
      extraOverrides: [windowsKillSwitchHoldsProvider.overrideWithValue(true)],
    );
  });

  // Design golden: LB1 goldens/play_home_lb1
  _frames('lb1', 'tablet in portrait', (tester, variant) async {
    await pumpPlayHome(
      tester,
      variant: variant,
      size: playTabletPortrait,
      connected: true,
    );
  });
}
