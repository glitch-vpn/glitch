// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/permission_screen.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/permission_schedule.dart';
import 'package:glitch/core/ui/always_on_vpn_toast.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/features/home/presentation/permission_flow.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_system_kill_switch.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

class _SelectionWrite extends SettingsRepository {
  _SelectionWrite(super.db);

  Completer<void>? gate;
  var waiting = false;

  @override
  Future<Result<void, RepositoryFailure>> setSelection(
    ServerSelection? selection,
  ) async {
    if (gate case final write?) {
      waiting = true;
      await write.future;
    }
    return super.setSelection(selection);
  }
}

/// A home controller that records the connects asked of it and answers with
/// [result].
class _RecordingHome extends HomeController {
  _RecordingHome(this.result);

  static int connects = 0;
  static int replaces = 0;

  final Result<void, ConnectFailure> result;

  @override
  HomeState build() => const HomeState();

  @override
  Future<Result<void, ConnectFailure>> connect({
    VpnStartConsent? requestVpnConsent,
  }) async {
    if (!await _allowed(requestVpnConsent)) return const Err(StartCancelled());
    connects++;
    return result;
  }

  @override
  Future<Result<void, ConnectFailure>> reconnect({
    VpnStartConsent? requestVpnConsent,
  }) async {
    if (!await _allowed(requestVpnConsent)) return const Err(StartCancelled());
    replaces++;
    return result;
  }

  Future<bool> _allowed(VpnStartConsent? requestVpnConsent) async {
    final preferences = await ref.read(settingsRepositoryProvider).read();
    return preferences.sessionProxy != null ||
        requestVpnConsent == null ||
        await requestVpnConsent();
  }
}

class _Host {
  _Host(
    this.tester, {
    required this.consents,
    Result<void, ConnectFailure> result = const Ok(null),
    FakeSystemKillSwitch? killSwitch,
    this.consentRead,
    this.replace = false,
  }) : db = inMemoryStore(),
       _result = result,
       killSwitch = killSwitch ?? FakeSystemKillSwitch(null);

  final WidgetTester tester;
  final FakeSystemConsents consents;
  final FakeSystemKillSwitch killSwitch;
  final AppDatabase db;
  final Result<void, ConnectFailure> _result;

  /// When set, the consent provider answers this, null included.
  final Future<bool?> Function()? consentRead;
  final bool replace;
  Result<void, ConnectFailure>? lastResult;
  var returnedNull = false;
  late final ProviderContainer container;
  late WidgetRef ref;

  Future<void> pump({ShellMode mode = ShellMode.mobile}) async {
    _RecordingHome.connects = 0;
    _RecordingHome.replaces = 0;
    await pumpScreen(
      tester,
      Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          this.ref = ref;
          return Center(
            child: TextButton(
              onPressed: () async {
                final result = await connectThroughDisclosure(
                  context,
                  ref.container,
                  replace: replace,
                );
                returnedNull = result == null;
                lastResult = result;
              },
              child: const Text('connect'),
            ),
          );
        },
      ),
      mode: mode,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        systemConsentsProvider.overrideWithValue(consents),
        systemKillSwitchProvider.overrideWithValue(killSwitch),
        vpnConsentProvider.overrideWith((ref) async {
          final read = consentRead;
          if (read != null) return read();
          return consents.vpnPermissionGranted;
        }),
        homeControllerProvider.overrideWith(() => _RecordingHome(_result)),
      ],
      // The route's fade runs on live tickers, and the frames are bounded.
      settle: false,
      tickersEnabled: true,
    );
  }

  Future<void> connect() async {
    await tester.tap(find.text('connect'));
    await pumpFrames(tester);
  }

  Future<bool> consentGranted() async => consents.vpnPermissionGranted;

  Finder get disclosure => find.byType(PermissionScreen);
}

Future<void> _tapLabel(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(GlitchButton), matching: find.text(label)),
  );
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a server pick keeps its proxy mode while the choice is saved', (
    tester,
  ) async {
    final db = inMemoryStore();
    final settings = _SelectionWrite(db);
    final vpn = FakeVpnService()..reportsSteps = true;
    final consents = FakeSystemConsents(
      vpnConsentAnswer: VpnConsentAnswer.refused,
    );
    final seed = ProviderContainer(overrides: homeOverrides(vpn: vpn, db: db));
    final servers =
        (await tester.runAsync(() async {
          await seed
              .read(configRepositoryProvider)
              .addConfigs(
                'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
              );
          final servers = await db.select(db.servers).get();
          await seed.read(activeConnectionProvider).restored;
          seed.dispose();
          await settings.setConnectionMode(ConnectionMode.proxy);
          await settings.setSelection(SelectedServer(servers.first.id));
          return servers;
        }))!;
    late ProviderContainer container;
    await pumpHome(
      tester,
      overrides: [
        ...homeOverrides(vpn: vpn, db: db),
        settingsRepositoryProvider.overrideWithValue(settings),
        systemConsentsProvider.overrideWithValue(consents),
        vpnConsentProvider.overrideWith(
          (_) async => consents.vpnPermissionGranted,
        ),
        routingReconnectProvider.overrideWith(reconnectHome),
      ],
      root: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return Column(
            children: [
              for (final server in servers)
                ServerChoiceTile(
                  server: server,
                  groupKey: ProviderGroupKey(server.providerId),
                  own: true,
                  onPicked: () {},
                ),
              TextButton(
                onPressed:
                    () => Navigator.of(context).push<void>(
                      PageRouteBuilder<void>(
                        transitionDuration: Duration.zero,
                        reverseTransitionDuration: Duration.zero,
                        pageBuilder:
                            (_, _, _) => Consumer(
                              builder:
                                  (context, ref, _) => Scaffold(
                                    body: Center(
                                      child: TextButton(
                                        onPressed: () {
                                          announceRoutingChange(context, ref);
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text('change routing'),
                                      ),
                                    ),
                                  ),
                            ),
                      ),
                    ),
                child: const Text('open routing'),
              ),
            ],
          );
        },
      ),
    );
    final home = container.read(homeControllerProvider.notifier);
    unawaited(home.connect());
    await pumpFrames(tester);
    expect(vpn.connected?.single.name, 'A');
    expect(vpn.preferences?.connectionMode, ConnectionMode.proxy);

    final write = settings.gate = Completer<void>();
    await tester.tap(find.text('B'));
    await pumpFrames(tester);
    expect(settings.waiting, isTrue);
    expect(vpn.connected?.single.name, 'A');
    await tester.runAsync(() => settings.setConnectionMode(ConnectionMode.vpn));
    write.complete();
    await pumpFrames(tester);

    expect(vpn.connected?.single.name, 'B');
    expect(vpn.preferences?.connectionMode, ConnectionMode.proxy);
    expect(consents.vpnConsentsRequested, 0);

    await tester.tap(find.text('A'));
    await pumpFrames(tester);
    expect(find.byType(PermissionScreen), findsOneWidget);
    await _tapLabel(tester, _labels.common.kContinue);
    expect(consents.vpnConsentsRequested, 1);
    expect(vpn.connected?.single.name, 'B');
    expect(
      container.read(homeControllerProvider).selectedServerId,
      servers.last.id,
    );
    expect(vpn.replacements, hasLength(1));

    await tester.tap(find.text('open routing'));
    await pumpFrames(tester);
    final routingContext = tester.element(find.text('change routing'));
    await tester.tap(find.text('change routing'));
    await pumpFrames(tester);
    expect(routingContext.mounted, isFalse);
    await tester.tap(find.text(_labels.settings.routing.reconnect));
    await pumpFrames(tester);
    expect(find.byType(PermissionScreen), findsOneWidget);
    await _tapLabel(tester, _labels.common.kContinue);

    expect(consents.vpnConsentsRequested, 2);
    expect(vpn.preferences?.connectionMode, ConnectionMode.proxy);
    expect(vpn.replacements, hasLength(1));
    expect(vpn.disconnects, 0);
  });

  group('the VPN disclosure before the first connect', () {
    testWidgets('replacing a proxy with a VPN asks for consent first', (
      tester,
    ) async {
      final consents = FakeSystemConsents();
      final host = _Host(tester, consents: consents, replace: true);
      await host.pump();

      await host.connect();
      expect(host.disclosure, findsOneWidget);
      expect(_RecordingHome.replaces, 0);

      await _tapLabel(tester, _labels.common.kContinue);
      expect(consents.vpnConsentsRequested, 1);
      expect(_RecordingHome.replaces, 1);
      expect(_RecordingHome.connects, 0);
    });

    testWidgets('a proxy bypasses the disclosure and consent read', (
      tester,
    ) async {
      final consents = FakeSystemConsents();
      final host = _Host(
        tester,
        consents: consents,
        consentRead: () async => throw StateError('VPN consent was read'),
      );
      await host.pump();
      await tester.runAsync(
        () => host.container
            .read(settingsRepositoryProvider)
            .setConnectionMode(ConnectionMode.proxy),
      );

      await host.connect();

      expect(host.disclosure, findsNothing);
      expect(consents.vpnConsentsRequested, 0);
      expect(_RecordingHome.connects, 1);
    });

    testWidgets('stands before the system consent and connects on Continue', (
      tester,
    ) async {
      final host = _Host(tester, consents: FakeSystemConsents());
      await host.pump();

      await host.connect();

      expect(host.disclosure, findsOneWidget);
      expect(find.text(_labels.onboarding.vpnDisclosure.title), findsWidgets);
      expect(_RecordingHome.connects, 0);

      await _tapLabel(tester, _labels.common.kContinue);

      expect(host.disclosure, findsNothing);
      expect(_RecordingHome.connects, 1);
      expect(host.lastResult, isA<Ok<void, ConnectFailure>>());
      expect(await host.consentGranted(), isTrue);
    });

    testWidgets('is not shown again once the consent was granted', (
      tester,
    ) async {
      final host = _Host(tester, consents: FakeSystemConsents());
      await host.pump();
      await host.connect();
      await _tapLabel(tester, _labels.common.kContinue);

      await host.connect();

      expect(host.disclosure, findsNothing);
      expect(_RecordingHome.connects, 2);
    });

    testWidgets('Not now leaves without connecting', (tester) async {
      final host = _Host(tester, consents: FakeSystemConsents());
      await host.pump();
      await host.connect();

      await _tapLabel(tester, _labels.common.notNow);

      expect(host.disclosure, findsNothing);
      expect(_RecordingHome.connects, 0);
      expect(host.returnedNull, isTrue);
      expect(await host.consentGranted(), isFalse);
    });

    testWidgets('Back leaves without connecting', (tester) async {
      final host = _Host(tester, consents: FakeSystemConsents());
      await host.pump();
      await host.connect();

      await tester.binding.handlePopRoute();
      await pumpFrames(tester);

      expect(host.disclosure, findsNothing);
      expect(_RecordingHome.connects, 0);
      expect(host.returnedNull, isTrue);
      expect(await host.consentGranted(), isFalse);
    });

    testWidgets(
      'a declined system dialog ends there and shows it again next time',
      (tester) async {
        final consents = FakeSystemConsents(
          vpnConsentAnswer: VpnConsentAnswer.refused,
        );
        final host = _Host(tester, consents: consents);
        await host.pump();
        await host.connect();
        await _tapLabel(tester, _labels.common.kContinue);

        expect(consents.vpnConsentsRequested, 1);
        expect(_RecordingHome.connects, 0);
        expect(await host.consentGranted(), isFalse);
        expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsNothing);

        await host.connect();
        expect(host.disclosure, findsOneWidget);
      },
    );

    testWidgets('a refusal shows nothing', (tester) async {
      final consents = FakeSystemConsents(
        vpnConsentAnswer: VpnConsentAnswer.refused,
      );
      final host = _Host(tester, consents: consents);
      await host.pump();
      await host.connect();
      await _tapLabel(tester, _labels.common.kContinue);

      expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsNothing);
      expect(host.killSwitch.settingsOpened, 0);
      expect(_RecordingHome.connects, 0);
      expect(await host.consentGranted(), isFalse);
    });

    testWidgets(
      'a consent closed at once shows VPN settings and does not connect',
      (tester) async {
        final consents = FakeSystemConsents(
          vpnConsentAnswer: VpnConsentAnswer.closedAtOnce,
        );
        final host = _Host(tester, consents: consents);
        await host.pump();
        await host.connect();
        await _tapLabel(tester, _labels.common.kContinue);

        expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsOneWidget);
        expect(_RecordingHome.connects, 0);
        expect(await host.consentGranted(), isFalse);
        expect(host.returnedNull, isTrue);

        await tester.tap(find.text(_labels.vpnConsent.vpnSettings));
        await pumpFrames(tester);
        expect(host.killSwitch.settingsOpened, 1);
      },
    );

    testWidgets('the always-on toast is what a reported reason shows', (
      tester,
    ) async {
      final host = _Host(tester, consents: FakeSystemConsents());
      await host.pump();

      showAlwaysOnElsewhere(tester.element(find.text('connect')));
      await pumpFrames(tester);

      expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsOneWidget);
      await tester.tap(find.text(_labels.vpnConsent.vpnSettings));
      await pumpFrames(tester);
      expect(host.killSwitch.settingsOpened, 1);
    });

    testWidgets('a television has no VPN settings page to offer', (
      tester,
    ) async {
      final consents = FakeSystemConsents(
        vpnConsentAnswer: VpnConsentAnswer.closedAtOnce,
      );
      final host = _Host(tester, consents: consents);
      await host.pump(mode: ShellMode.television);
      await host.connect();
      await _tapLabel(tester, _labels.common.kContinue);

      expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsNothing);
      expect(host.killSwitch.settingsOpened, 0);
      expect(_RecordingHome.connects, 0);
      expect(await host.consentGranted(), isFalse);
    });

    testWidgets(
      'a connect the plugin closes at once shows VPN settings and does not connect',
      (tester) async {
        final consents = FakeSystemConsents()..vpnPermissionGranted = true;
        final host = _Host(
          tester,
          consents: consents,
          result: const Err(ConsentClosedAtOnce()),
        );
        await host.pump();
        await host.connect();

        expect(host.disclosure, findsNothing);
        expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsOneWidget);
        expect(host.returnedNull, isTrue);
        expect(_RecordingHome.connects, 1);
        expect(await host.consentGranted(), isTrue);
      },
    );

    testWidgets(
      'a revoke shows the disclosure again and a refusal is not denied',
      (tester) async {
        final consents = FakeSystemConsents();
        final host = _Host(
          tester,
          consents: consents,
          result: const Err(VpnPermissionDenied()),
        );
        await host.pump();
        await host.connect();
        await _tapLabel(tester, _labels.common.kContinue);

        expect(host.disclosure, findsNothing);
        expect(_RecordingHome.connects, 1);
        expect(await host.consentGranted(), isTrue);

        consents.vpnPermissionGranted = false;
        consents.vpnConsentAnswer = VpnConsentAnswer.refused;
        host.container.invalidate(vpnConsentProvider);
        await host.connect();

        expect(host.disclosure, findsOneWidget);
        expect(_RecordingHome.connects, 1);

        await _tapLabel(tester, _labels.common.kContinue);

        expect(consents.vpnConsentsRequested, 2);
        expect(host.returnedNull, isTrue);
        expect(host.lastResult, isNull);
        expect(
          find.text(_labels.connectFailure.permissionDenied),
          findsNothing,
        );
      },
    );

    testWidgets('a consent read that did not answer shows the disclosure', (
      tester,
    ) async {
      final consents = FakeSystemConsents()..vpnPermissionGranted = true;
      final host = _Host(
        tester,
        consents: consents,
        consentRead: () async => null,
      );
      await host.pump();
      await host.connect();

      expect(host.disclosure, findsOneWidget);
      expect(_RecordingHome.connects, 0);
    });

    testWidgets(
      'a connect refused while the consent is held is returned and shows nothing',
      (tester) async {
        final consents = FakeSystemConsents()..vpnPermissionGranted = true;
        final host = _Host(
          tester,
          consents: consents,
          result: const Err(VpnPermissionDenied()),
        );
        await host.pump();
        await host.connect();

        expect(host.disclosure, findsNothing);
        expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsNothing);
        expect(host.lastResult, isA<Err<void, ConnectFailure>>());
        expect(_RecordingHome.connects, 1);
      },
    );

    testWidgets('a connect that fails after the dialog keeps the grant', (
      tester,
    ) async {
      final host = _Host(
        tester,
        consents: FakeSystemConsents(),
        result: const Err(TunnelSetupFailed()),
      );
      await host.pump();
      await host.connect();
      await _tapLabel(tester, _labels.common.kContinue);

      expect(host.lastResult, isA<Err<void, ConnectFailure>>());
      expect(await host.consentGranted(), isTrue);

      await host.connect();
      expect(host.disclosure, findsNothing);
    });

    test('is due only where Android asks and none was given', () {
      expect(vpnDisclosureDue(asksConsent: true, granted: false), isTrue);
      expect(vpnDisclosureDue(asksConsent: true, granted: true), isFalse);
      expect(vpnDisclosureDue(asksConsent: false, granted: false), isFalse);
    });

    testWidgets('a platform with no consent connects at once', (tester) async {
      final host = _Host(
        tester,
        consents: FakeSystemConsents(asksVpnConsent: false),
      );
      await host.pump();

      await host.connect();

      expect(host.disclosure, findsNothing);
      expect(_RecordingHome.connects, 1);
      expect(await host.consentGranted(), isFalse);
    });
  });

  group('the notifications rationale schedule', () {
    NotificationRationale due({
      int shownCount = 0,
      bool declined = false,
      bool askedInThisProcess = false,
      bool permissionIsAsked = true,
      bool allowed = false,
      bool television = false,
    }) => notificationRationaleDue(
      shownCount: shownCount,
      declined: declined,
      askedInThisProcess: askedInThisProcess,
      permissionIsAsked: permissionIsAsked,
      allowed: allowed,
      television: television,
    );

    test(
      'the first Connected asks, a later session asks once more, then never',
      () {
        expect(due(), NotificationRationale.first);
        expect(due(shownCount: 1), NotificationRationale.again);
        expect(due(shownCount: 2), NotificationRationale.none);
      },
    );

    test('the same session never asks twice', () {
      expect(due(askedInThisProcess: true), NotificationRationale.none);
      expect(
        due(shownCount: 1, askedInThisProcess: true),
        NotificationRationale.none,
      );
    });

    test('nothing is asked where it is not needed or was refused for good', () {
      expect(due(declined: true, shownCount: 1), NotificationRationale.none);
      expect(due(allowed: true), NotificationRationale.none);
      expect(due(permissionIsAsked: false), NotificationRationale.none);
      expect(due(television: true), NotificationRationale.none);
    });
  });

  group('the notifications rationale', () {
    Future<(_Host, FakeSystemConsents)> pumpConnected(
      WidgetTester tester,
    ) async {
      final consents = FakeSystemConsents();
      final host = _Host(tester, consents: consents);
      await host.pump();
      return (host, consents);
    }

    Future<void> offer(WidgetTester tester, _Host host) async {
      // The offer is what the shell starts at the first Connected.
      unawaited(
        offerNotificationRationale(
          tester.element(find.text('connect')),
          host.ref,
        ),
      );
      await pumpFrames(tester);
    }

    testWidgets('the first one raises Android’s prompt on Continue', (
      tester,
    ) async {
      final (host, consents) = await pumpConnected(tester);

      await offer(tester, host);
      expect(find.text(_labels.onboarding.notifications.title), findsWidgets);
      expect(find.text(_labels.common.notNow), findsOneWidget);

      await _tapLabel(tester, _labels.common.kContinue);

      expect(consents.promptsRaised, 1);
      final preferences =
          (await tester.runAsync(
            () => host.container.read(settingsRepositoryProvider).read(),
          ))!;
      expect(preferences.notificationRationaleShownCount, 1);
      expect(preferences.notificationRationaleDeclined, isFalse);
    });

    testWidgets('Not now counts the ask and raises no prompt', (tester) async {
      final (host, consents) = await pumpConnected(tester);

      await offer(tester, host);
      await _tapLabel(tester, _labels.common.notNow);

      expect(consents.promptsRaised, 0);
      final preferences =
          (await tester.runAsync(
            () => host.container.read(settingsRepositoryProvider).read(),
          ))!;
      expect(preferences.notificationRationaleShownCount, 1);
      expect(preferences.notificationRationaleDeclined, isFalse);
    });

    testWidgets('the same process does not ask twice', (tester) async {
      final (host, consents) = await pumpConnected(tester);

      await offer(tester, host);
      await _tapLabel(tester, _labels.common.notNow);
      await offer(tester, host);

      expect(find.byType(PermissionScreen), findsNothing);
      expect(consents.promptsRaised, 0);
    });

    testWidgets('the second ask ends in Don’t ask again, and then never', (
      tester,
    ) async {
      final (host, consents) = await pumpConnected(tester);
      await tester.runAsync(
        () =>
            host.container
                .read(settingsRepositoryProvider)
                .countNotificationRationaleShown(),
      );

      await offer(tester, host);
      expect(
        find.text(_labels.onboarding.notifications.dontAskAgain),
        findsOneWidget,
      );
      await _tapLabel(tester, _labels.onboarding.notifications.dontAskAgain);

      final preferences =
          (await tester.runAsync(
            () => host.container.read(settingsRepositoryProvider).read(),
          ))!;
      expect(preferences.notificationRationaleDeclined, isTrue);
      expect(preferences.notificationRationaleShownCount, 2);
      expect(consents.promptsRaised, 0);
    });

    testWidgets('a permission already given asks nothing', (tester) async {
      final consents = FakeSystemConsents(allowed: true);
      final host = _Host(tester, consents: consents);
      await host.pump();

      await offer(tester, host);

      expect(find.byType(PermissionScreen), findsNothing);
    });
  });
}
