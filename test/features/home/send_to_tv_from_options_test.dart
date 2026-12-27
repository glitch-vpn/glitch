// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/core/utils/isolated_name.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/net/device_link/link_client.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/config_sender.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/features/home/presentation/send_to_tv_from_options.dart';
import 'package:glitch/features/home/presentation/send_to_tv_step.dart';
import 'package:glitch/features/home/presentation/server_actions.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_link_opener.dart';
import '../../support/fake_peer_name.dart';
import '../../support/fake_qr_scanner.dart';
import '../../support/fake_sending_link.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/send_to_tv_options.dart';

final _labels = AppLocale.en.translations;
const _icons = AppIcons();
const _subscriptionAddress = 'https://spellbox.io/sub/8f3ac91e2b7d';

final _ownServer = savedServer(5, 'Home router');
final _groups = [
  ProviderWithServers(provider: manualProvider, servers: [_ownServer]),
  ProviderWithServers(
    provider: subscriptionProvider(2, 'Spellbox VPN'),
    servers: [
      savedServer(6, 'A', providerId: 2),
      savedServer(7, 'B', providerId: 2),
    ],
  ),
];

void main() {
  setUpAll(loadAppFonts);

  group('the menus', () {
    Future<BuildContext> host(WidgetTester tester) async =>
        (await pumpPanelHost(tester)).context;

    List<String> labels(List<GlitchMenuItem> items) => [
      for (final item in items) item.label,
    ];

    testWidgets('a subscription offers Send to TV after Details', (
      tester,
    ) async {
      final context = await host(tester);
      final menu = providerMenu(
        context,
        provider: subscriptionProvider(2, 'Spellbox VPN'),
        subscription: null,
        onDetails: () {},
        onSendToTv: () {},
        onDelete: () {},
      );

      expect(labels(menu), [
        _labels.serverSelection.details,
        _labels.deviceLink.sendToTv,
        _labels.home.delete,
      ]);
    });

    testWidgets('the group of own configs has no address to send', (
      tester,
    ) async {
      final context = await host(tester);
      final menu = providerMenu(
        context,
        provider: manualProvider,
        subscription: null,
        onRename: () {},
        onSendToTv: () {},
      );

      expect(labels(menu), [_labels.home.rename]);
    });

    testWidgets('a menu with no way to send leaves the item out', (
      tester,
    ) async {
      final context = await host(tester);
      final menu = providerMenu(
        context,
        provider: subscriptionProvider(2, 'Spellbox VPN'),
        subscription: null,
        onDetails: () {},
      );

      expect(labels(menu), [_labels.serverSelection.details]);
    });

    testWidgets('an own server offers Send to TV between Share and Delete', (
      tester,
    ) async {
      final context = await host(tester);
      final menu = serverMenu(
        context,
        favourite: false,
        onToggleFavourite: () {},
        onCheckPing: () {},
        onRename: () {},
        onShare: () {},
        onSendToTv: () {},
        onDelete: () {},
      );

      expect(labels(menu), [
        _labels.serverSelection.serverMenu.addFavourite,
        _labels.serverSelection.serverMenu.checkPing,
        _labels.home.rename,
        _labels.serverSelection.share,
        _labels.deviceLink.sendToTv,
        _labels.home.delete,
      ]);
    });

    testWidgets('a provider\'s server has none of the own-server items', (
      tester,
    ) async {
      final context = await host(tester);
      final menu = serverMenu(
        context,
        favourite: false,
        onToggleFavourite: () {},
        onCheckPing: () {},
      );

      expect(labels(menu), [
        _labels.serverSelection.serverMenu.addFavourite,
        _labels.serverSelection.serverMenu.checkPing,
      ]);
    });
  });

  group('the step opened from the options', () {
    late FakeSendingLink tv;
    late FakeQrScanner scanner;
    late FakeLinkOpener<SendingLink> sender;

    setUp(() {
      tv = FakeSendingLink();
      scanner = FakeQrScanner([const ScannerReady()]);
      sender = FakeLinkOpener.sending(Ok(tv));
    });

    Future<void> openPicker(
      WidgetTester tester, {
      Stream<List<ProviderWithServers>>? live,
    }) async {
      final db = inMemoryStore();
      await seedSubscription(
        db,
        id: 2,
        name: 'Spellbox VPN',
        url: _subscriptionAddress,
      );
      await pumpHome(
        tester,
        root: const HomeScreen(),
        overrides: [
          ...homeOverrides(
            vpn: FakeVpnService(),
            db: db,
            groups: _groups,
            groupsStream: live,
          ),
          subscriptionRepositoryProvider.overrideWithValue(
            SubscriptionRepository(db),
          ),
          configSenderOpenerProvider.overrideWithValue(sender.opener),
          qrScannerProvider.overrideWithValue(scanner),
        ],
      );
      await tester.tap(find.byType(SelectServerButton));
      await pumpFrames(tester);
    }

    Future<void> openFromOwnServer(
      WidgetTester tester, {
      Stream<List<ProviderWithServers>>? live,
    }) async {
      await openPicker(tester, live: live);
      await openSendToTvFromOwnServerOptions(
        tester,
        serverName: 'Home router',
        pickerOpen: true,
      );
    }

    Future<void> openFromSubscription(WidgetTester tester) async {
      await openPicker(tester);
      await tester.tap(find.byType(GlitchOptionsMenu).last);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.deviceLink.sendToTv));
      await pumpFrames(tester);
    }

    Future<void> connect(WidgetTester tester) async {
      await tester.enterText(
        find.byType(TextField).at(0),
        '192.168.1.24:41873',
      );
      await tester.enterText(find.byType(TextField).at(1), 'K7Q-M2X');
      await tester.pump();
      await tester.tap(find.text(_labels.deviceLink.connect));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    bool enabled(WidgetTester tester, String label) =>
        tester
            .widget<GlitchButton>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(GlitchButton),
              ),
            )
            .onPressed !=
        null;

    testWidgets('opens on the form with the config at the top and no list', (
      tester,
    ) async {
      await openFromOwnServer(tester);

      expect(find.text('Home router'), findsOneWidget);
      expect(find.text(_labels.deviceLink.address), findsOneWidget);
      expect(find.text(_labels.deviceLink.code), findsOneWidget);
      expect(find.text(_labels.scanner.title), findsOneWidget);
      expect(find.text('Spellbox VPN'), findsNothing);
      expect(find.byType(RadioChoiceRow), findsNothing);
    });

    testWidgets('a subscription is shown with its server count', (
      tester,
    ) async {
      await openFromSubscription(tester);

      expect(find.text('Spellbox VPN'), findsOneWidget);
      expect(find.text(_labels.serverSelection.serverCount(n: 2)), findsOne);
      expect(find.byType(RadioChoiceRow), findsNothing);
    });

    testWidgets('Connect lands on the TV with Send enabled and the config '
        'still at the top', (tester) async {
      await openFromOwnServer(tester);
      await connect(tester);

      expect(
        find.text(_labels.deviceLink.to(name: isolatedName(defaultPeerName))),
        findsOne,
      );
      expect(find.text('192.168.1.24'), findsOneWidget);
      expect(find.text('Home router'), findsOneWidget);
      expect(find.byType(RadioChoiceRow), findsNothing);
      expect(enabled(tester, _labels.deviceLink.send), isTrue);
    });

    testWidgets('Send gives the own server\'s link', (tester) async {
      await openFromOwnServer(tester);
      await connect(tester);
      await tester.tap(find.text(_labels.deviceLink.send));
      await pumpFrames(tester);

      expect(tv.received.single, startsWith('vless://'));
      expect(tv.received.single, contains('Home%20router'));
      expect(find.text(_labels.deviceLink.pressAddOnTv), findsOneWidget);
    });

    testWidgets('Send gives the subscription\'s address', (tester) async {
      await openFromSubscription(tester);
      await connect(tester);
      await tester.tap(find.text(_labels.deviceLink.send));
      await pumpFrames(tester);

      expect(tv.received, [_subscriptionAddress]);
    });

    testWidgets('← returns to the list and closes the link', (tester) async {
      await openFromOwnServer(tester);
      await connect(tester);

      await tester.tap(find.byIcon(_icons.back));
      await pumpFrames(tester);

      expect(tv.closed, isTrue);
      expect(find.text(_labels.deviceLink.address), findsNothing);
      expect(find.text('Home router'), findsOneWidget);
    });

    testWidgets('back from the scanner and from the step leaves the list '
        'where it was', (tester) async {
      final store = Stream.value([
        ProviderWithServers(
          provider: manualProvider,
          servers: [
            for (var id = 10; id < 50; id++) savedServer(id, 'Own $id'),
          ],
        ),
      ]);
      await openPicker(tester, live: store);
      await tester.tap(find.text(_labels.serverSelection.myOwnServers));
      await pumpFrames(tester);
      await tester.drag(find.text('Own 13'), const Offset(0, -700));
      await tester.pumpAndSettle();
      final row = find.textContaining('Own ').hitTestable().at(3);
      final name = tester.widget<Text>(row).data!;
      expect(name, isNot('Own 13'));
      final before = tester.getTopLeft(find.text(name));
      await tester.longPress(find.text(name));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.deviceLink.sendToTv));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.scanner.title));
      await pumpFrames(tester);

      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
      expect(find.text(_labels.deviceLink.address), findsOneWidget);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);

      expect(tester.getTopLeft(find.text(name)), before);
    });

    testWidgets('a config the store answers without leaves nothing chosen and '
        'Send disabled', (tester) async {
      final store = StreamController<List<ProviderWithServers>>()..add(_groups);
      addTearDown(store.close);
      await openFromOwnServer(tester, live: store.stream);
      await connect(tester);
      expect(enabled(tester, _labels.deviceLink.send), isTrue);

      store.add([_groups[1]]);
      await pumpFrames(tester);

      expect(enabled(tester, _labels.deviceLink.send), isFalse);
    });

    testWidgets('closing the picker closes the link before the exit has '
        'ended, and the fading step does not swap back to the list', (
      tester,
    ) async {
      await openFromOwnServer(tester);
      await connect(tester);
      expect(tv.closed, isFalse);

      await tester.tapAt(const Offset(8, 60));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tv.closed, isTrue);
      expect(find.text(_labels.deviceLink.send), findsOneWidget);
      expect(find.text(_labels.serverSelection.chooseProvider), findsNothing);

      await tester.pumpAndSettle();
      expect(find.text(_labels.deviceLink.send), findsNothing);
    });
  });

  testWidgets('the advanced table opens it in a drawer without ←', (
    tester,
  ) async {
    final tv = FakeSendingLink();
    final host = await pumpPanelHost(
      tester,
      mode: ShellMode.desktopAdvanced,
      overrides: [
        appDatabaseProvider.overrideWithValue(inMemoryStore()),
        configGroupsProvider.overrideWith((ref) => Stream.value(_groups)),
        configSenderOpenerProvider.overrideWithValue(
          FakeLinkOpener.sending(Ok(tv)).opener,
        ),
      ],
    );
    unawaited(showSendToTv(host.context, serverSendChoice(_ownServer)));
    await tester.pumpAndSettle();

    expect(find.text('Home router'), findsOneWidget);
    expect(find.text(_labels.deviceLink.sendToTv), findsOneWidget);
    expect(find.byIcon(_icons.back), findsNothing);
    expect(find.text(_labels.scanner.title), findsNothing);
    expect(find.byType(RadioChoiceRow), findsNothing);
  });

  testWidgets('a store that has not answered yet does not take the config '
      'away', (tester) async {
    final unanswered = StreamController<List<ProviderWithServers>>();
    addTearDown(unanswered.close);
    final host = await pumpPanelHost(
      tester,
      overrides: [
        appDatabaseProvider.overrideWithValue(inMemoryStore()),
        configGroupsProvider.overrideWith((ref) => unanswered.stream),
        configSenderOpenerProvider.overrideWithValue(
          FakeLinkOpener.sending().opener,
        ),
        qrScannerProvider.overrideWithValue(
          FakeQrScanner([const ScannerReady()]),
        ),
      ],
    );
    final options = newSendToTvFromOptions(
      host.context,
      serverSendChoice(_ownServer),
    );
    addTearDown(options.dispose);
    unawaited(
      showGlitchPanel<void>(
        host.context,
        mode: ShellMode.mobile,
        rebuildOn: options,
        builder:
            (panelContext) => sendToTvFromOptionsContent(
              panelContext,
              options,
              onClose: () {},
            ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(options.flow.choice, isNotNull);
  });
}
