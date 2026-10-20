// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/app/shell/connect_action_button.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch/gradient_ring.dart';
import 'package:glitch_vpn/core/ui/glitch_loader.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

/// The shell holds the mascot, which runs a ticker of its own: muting it would
/// leave every async provider on screen as loading, and leaving it live is what
/// puts `pumpAndSettle` out of reach.
Future<FakeVpnService> _pumpShell(
  WidgetTester tester, {
  FakeVpnService? vpn,
}) async {
  final db = AppDatabase.inMemory();
  addTearDown(db.close);
  final service = vpn ?? FakeVpnService();

  await pumpScreen(
    tester,
    const HomeShell(),
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      vpnServiceProvider.overrideWithValue(service),
      configGroupsProvider.overrideWith(
        (ref) => Stream.value([
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A')],
          ),
        ]),
      ),
      subscriptionsProvider.overrideWith(
        (ref) => Stream.value(const <int, SubscriptionWithProvider>{}),
      ),
    ],
    settle: false,
    tickersEnabled: true,
  );
  await pumpFrames(tester);
  return service;
}

ConnectActionButton _fab(WidgetTester tester) =>
    tester.widget<ConnectActionButton>(find.byType(ConnectActionButton));

Finder _inFab(Finder matching) =>
    find.descendant(of: find.byType(ConnectActionButton), matching: matching);

void main() {
  setUpAll(loadAppFonts);

  group('the shell button through a transition', () {
    /// The core answers `connect()` from `disconnecting` by tearing the tunnel
    /// down and bringing a new one up, so a tap on the stop glyph that reaches
    /// `connect()` leaves the user connected after pressing stop.
    testWidgets('takes no tap while the tunnel is coming down', (tester) async {
      final vpn = await _pumpShell(tester);

      vpn.emit(VpnStatus.disconnecting);
      await pumpFrames(tester);

      expect(_fab(tester).action, ConnectAction.disconnecting);
      expect(_fab(tester).onPressed, isNull);

      await tester.tap(find.byType(ConnectActionButton));
      await pumpFrames(tester);

      expect(vpn.connected, isNull);
    });

    /// The core returns without connecting and throws nothing, so the tap would
    /// report success while recording the newly picked server as live.
    testWidgets('takes no tap while the tunnel is coming up', (tester) async {
      final vpn = await _pumpShell(tester);

      vpn.emit(VpnStatus.connecting);
      await pumpFrames(tester);

      expect(_fab(tester).action, ConnectAction.connecting);
      expect(_fab(tester).onPressed, isNull);

      await tester.tap(find.byType(ConnectActionButton));
      await pumpFrames(tester);

      expect(vpn.connected, isNull);
      expect(vpn.disconnects, 0);
    });

    testWidgets('draws the ring and the loader in place of the glyph', (
      tester,
    ) async {
      final vpn = await _pumpShell(tester);
      final icons = tester.element(find.byType(HomeShell)).tokens.icons;

      vpn.emit(VpnStatus.connecting);
      await pumpFrames(tester);

      expect(_inFab(find.byType(GlitchLoader)), findsOneWidget);
      expect(
        tester.widget<GlitchLoader>(_inFab(find.byType(GlitchLoader))).bars,
        ConnectActionButton.loaderBars,
      );
      expect(
        tester.widget<GradientRing>(_inFab(find.byType(GradientRing))).active,
        isTrue,
      );
      expect(_inFab(find.byIcon(icons.connect)), findsNothing);
      expect(_inFab(find.byIcon(icons.disconnect)), findsNothing);
    });

    testWidgets('stops the tunnel it offers to stop', (tester) async {
      final vpn = await _pumpShell(tester);

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      expect(_fab(tester).action, ConnectAction.disconnect);

      await tester.tap(find.byType(ConnectActionButton));
      await pumpFrames(tester);

      expect(vpn.disconnects, 1);
      expect(vpn.connected, isNull);
    });
  });

  testWidgets('a core that will not load says so', (tester) async {
    await _pumpShell(tester, vpn: FakeVpnService()..unavailable = true);

    expect(find.text(_labels.connectFailure.coreUnavailable), findsOneWidget);
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.danger,
    );
  });

  testWidgets('a core that loads says nothing', (tester) async {
    await _pumpShell(tester);

    expect(find.byType(GlitchToast), findsNothing);
  });

  /// A connect whose geo files will not build still connects, so the failure
  /// never reaches the connect reporter; it rides its own signal, which the
  /// shell toasts from wherever the connect was pressed.
  testWidgets('a geo preparation failure surfaces as a warning', (
    tester,
  ) async {
    await _pumpShell(tester);
    expect(find.byType(GlitchToast), findsNothing);

    ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
      listen: false,
    ).read(geoPrepWarningProvider.notifier).raise();
    await pumpFrames(tester);

    expect(find.text(_labels.geo.prepFailed), findsOneWidget);
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.warning,
    );
  });
}
