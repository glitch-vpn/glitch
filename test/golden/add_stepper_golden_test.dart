// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/connect_looks/mascot_look.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/core/ui/empty_state.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/qr_scan_flow.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fake_link_opener.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fixtures.dart';
import '../support/kill_switch_hold.dart';
import '../support/no_servers_store.dart';
import '../support/pump_screen.dart';
import '../support/small_phone.dart';
import '../support/subscription_details_fixture.dart';

const _subscriptionLink = 'https://spellbox.io/sub/8f3ac91e2b7dasdpja';
const _localLink = 'https://192.168.1.1/sub/8f3ac91e2b7dasdpja';
const _httpLink = 'http://spellbox.io/sub/8f3ac91e2b7dasdpja';

/// The AmneziaWG config of the design's step 2.1, every key made up.
final _pastedConfig = [
  '[Interface]',
  'PrivateKey = FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0AAA=',
  'Address = 10.8.0.2/32',
  'Jc = 4',
  'Jmin = 40',
  'Jmax = 70',
  'S1 = 52',
  'S2 = 16',
  'H1 = 1033759284',
  'H2 = 2047281937',
  'H3 = 3141592653',
  'H4 = 4123456789',
  '[Peer]',
  'PublicKey = FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0AAA=',
  'Endpoint = 203.0.113.7:51820',
  'AllowedIPs = 0.0.0.0/0, ::/0',
].join('\n');

/// An xray config of the design's sample: the array of outbounds folds.
final _pastedXray = [
  '{',
  '  "outbounds": [',
  '    {',
  '      "protocol": "vless",',
  '      "settings": {',
  '        "address": "203.0.113.7",',
  '        "port": 443,',
  '        "id": "00000000-0000-4000-8000-000000000000"',
  '      },',
  '      "streamSettings": { "network": "tcp", "security": "reality" }',
  '    }',
  '  ]',
  '}',
].join('\n');

/// A config of forty lines: more than a phone's sheet holds.
final _longConfig = [
  '[Interface]',
  'PrivateKey = FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0AAA=',
  'Address = 10.8.0.2/32',
  for (var peer = 1; peer <= 8; peer++) ...[
    '[Peer]',
    'PublicKey = FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0AA$peer=',
    'Endpoint = 203.0.113.$peer:51820',
    'AllowedIPs = 10.8.$peer.0/24',
  ],
].join('\n');

final _summary = AddedSubscription(
  providerId: 1,
  name: 'Spellbox VPN',
  serverCount: 15,
  trafficTotal: 100 * 1024 * 1024 * 1024,
  refillAt: DateTime(2026, 9, 12),
  expiresAt: DateTime(2026, 9, 28),
);

const _hostBodyKey = Key('add-stepper-host-body');

Future<AddConfigOutcome> _storeNothing(
  String blob, {
  String? wireguardConfigName,
}) async =>
    const AddConfigOutcome(added: 0, duplicates: 0, rejected: [], unstored: []);

/// The camera the phone's frames stand beside Paste with; the desktop has none.
FakeQrScanner? _scannerFor(BuildContext context) =>
    context.shellMode.hasCamera ? FakeQrScanner([const ScannerReady()]) : null;

Future<ImportedLink> _readLink(String text) async {
  final trimmed = text.trim();
  if (trimmed.startsWith('http')) return ImportedSubscription(trimmed);
  return ImportedConfigs(trimmed);
}

/// The empty home the container opens over (AS0, AM0): the dimmed mascot and
/// the one way to add.
class _EmptyHome extends StatelessWidget {
  const _EmptyHome({required this.mode});

  final ShellMode mode;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t;

    return Center(
      key: _hostBodyKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConnectButton(
            phase: ConnectionPhase.disconnected,
            look: const MascotLook(),
            slotWidth: MascotLook.defaultWidth,
            seed: 11,
            animate: false,
            dimmed: true,
          ),
          SizedBox(height: tokens.metrics.spacingLg),
          EmptyState(
            title: labels.home.empty.title,
            description: labels.home.empty.description,
            actionLabel: labels.home.empty.action,
            mode: mode,
            onAction: () {},
          ),
        ],
      ),
    );
  }
}

Future<void> _pumpEmptyHome(
  WidgetTester tester, {
  required ShellMode mode,
  required ThemeVariant variant,
  Size? size,
  AppLocale locale = AppLocale.en,
  NoServersStore? store,
  KillSwitchHold? hold,
  Widget? body,
  List<ProviderWithServers> groups = const [],
}) => pumpScreen(
  tester,
  GlitchShell(
    selected: ShellDestination.home,
    onSelected: (_) {},
    onToggleTheme: () {},
    onDragWindow: mode.isDesktopScope ? () {} : null,
    onMinimize: mode.isDesktopScope ? () {} : null,
    onClose: mode.isDesktopScope ? () {} : null,
    body: body ?? _EmptyHome(mode: mode),
  ),
  mode: mode,
  variant: variant,
  size: size,
  locale: locale,
  overrides: [
    ...?store?.overrides,
    ...?hold?.overrides,
    clockProvider.overrideWithValue(() => DateTime(2026, 8, 26, 13, 4)),
    detailsOverride(spellboxDetails(added: _summary)),
    configGroupsProvider.overrideWith((ref) => Stream.value(groups)),
  ],
  // The loader of the fetching step never settles; a frame is pumped by hand.
  settle: false,
);

/// Pumped by hand: the fetching step holds a loader that never settles.
Future<void> _pumpSteps(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _expect(WidgetTester tester, String name) async {
  // A frame is drawn at rest: no field holds the caret or the focus ring. The
  // container asks for focus a couple of frames after it opens, so it is
  // taken back only once that has happened.
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 400));
  // The body's fade follows its scroll metrics a frame later.
  await tester.pump();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/add_stepper_$name.png'),
  );
}

enum _Frame { step1, step22, step3, step4, closing }

/// Opens the stepper over the empty home and drives it to [frame].
Future<void> _drive(
  WidgetTester tester,
  _Frame frame, {
  bool formatsOpen = false,
  String link = _subscriptionLink,
}) async {
  final fetching = Completer<Result<FirstFetch, RepositoryFailure>>();
  final host = tester.element(find.byKey(_hostBodyKey));
  final flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) =>
            fail('no link is replaced'),
    addSubscription: (_, {onCreated, cancelled, letThrough}) {
      onCreated?.call(_summary.providerId);
      return fetching.future;
    },
    deleteSubscription: (_) async => const Ok(null),
    addConfigs: _storeNothing,
    readLink: _readLink,
    openSender: FakeLinkOpener.sending(const Err(LinkPeerNotReached())).opener,
    scanner: _scannerFor(host),
    scanHost: QrScanHost(),
  );

  unawaited(showAddConfigPanel(host, flow: flow));
  await _pumpSteps(tester);
  if (formatsOpen) {
    flow.toggleFormats();
    await _pumpSteps(tester);
  }
  if (frame == _Frame.step1) return;

  await tester.enterText(find.byType(TextField), link);
  await _pumpSteps(tester);
  if (frame == _Frame.step22) return;
  if (frame == _Frame.closing) {
    await tester.binding.handlePopRoute();
    await _pumpSteps(tester);
    return;
  }

  await tester.tap(find.text(AppLocale.en.translations.addConfig.submit));
  await _pumpSteps(tester);
  if (frame == _Frame.step3) return;

  fetching.complete(Ok(FirstFetchLanded(_summary)));
  await _pumpSteps(tester);
}

/// What the provider of the design's frames answered, one entry a reason.
const _noServers = {
  'offline': NoServers(NoServersReason.offline),
  'unreachable': NoServers(
    NoServersReason.unreachable,
    failure: FetchFailure(FetchFailureKind.timeout),
  ),
  'devices': NoServers(
    NoServersReason.deviceLimit,
    providerText:
        'Device limit reached: 3 of 3. Remove a device in the bot, then '
        'update the subscription.',
  ),
  'refused': NoServers(
    NoServersReason.refused,
    failure: FetchFailure(FetchFailureKind.rejected, status: 403),
  ),
  'unreadable': NoServers(
    NoServersReason.unreadable,
    unreadCount: 3,
    unreadKinds: ['ssr'],
  ),
};

/// Step 3.1 over [noServers].
Future<void> _driveNoServers(
  WidgetTester tester, {
  required ShellMode mode,
  required ThemeVariant variant,
  required NoServers noServers,
  Size? size,
  AppLocale locale = AppLocale.en,
}) async {
  await _pumpEmptyHome(
    tester,
    mode: mode,
    variant: variant,
    size: size,
    locale: locale,
    // The empty home is not drawn for a phone this small.
    body: size == null ? null : const SizedBox.expand(key: _hostBodyKey),
    store: NoServersStore(
      subscriptionWithProvider(
        subscriptionHost: 'spellbox.io',
        webPageUrl: 'https://spellbox.io/account',
        supportUrl: 'https://t.me/spellbox_support',
        noServers: noServers,
      ),
    ),
  );
  final host = tester.element(find.byKey(_hostBodyKey));
  final flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) =>
            fail('no link is replaced'),
    addSubscription:
        (_, {onCreated, cancelled, letThrough}) async =>
            Ok(FirstFetchFailed(1, noServers)),
    deleteSubscription: (_) async => const Ok(null),
    addConfigs: _storeNothing,
    readLink: _readLink,
    scanner: _scannerFor(host),
    scanHost: QrScanHost(),
  );
  unawaited(showAddConfigPanel(host, flow: flow));
  await _pumpSteps(tester);
  await tester.enterText(find.byType(TextField), _subscriptionLink);
  await _pumpSteps(tester);
  unawaited(flow.submit());
  await _pumpSteps(tester);
  await _pumpSteps(tester);
}

/// The question over an Add of [link] that the kill switch holds. With [end]
/// it has been answered, and step 3.1 stands over the download that ended so;
/// where nothing can be let through ([supported] false) none is asked.
Future<void> _driveKillSwitch(
  WidgetTester tester, {
  required ShellMode mode,
  required ThemeVariant variant,
  required String link,
  required LetThroughEnd? end,
  bool supported = true,
}) async {
  await _pumpEmptyHome(
    tester,
    mode: mode,
    variant: variant,
    store: NoServersStore(),
    hold: KillSwitchHold(supported: supported),
    // Another provider's, so the question can name the way through the VPN.
    groups: [
      ProviderWithServers(
        provider: subscriptionProvider(2, 'Example VPN'),
        servers: [savedServer(1, 'Amsterdam 1', providerId: 2)],
      ),
    ],
  );
  // Home reads them, and this host is not it.
  ProviderScope.containerOf(
    tester.element(find.byKey(_hostBodyKey)),
  ).listen(serverGroupsProvider(), (_, _) {});
  final flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) =>
            fail('no link is replaced'),
    addSubscription: (_, {onCreated, cancelled, letThrough}) async {
      if (letThrough == null) return const Err(KillSwitchHolding());
      letThrough.end = end;
      return const Ok(
        FirstFetchFailed(1, NoServers(NoServersReason.unreachable)),
      );
    },
    deleteSubscription: (_) async => const Ok(null),
    addConfigs: _storeNothing,
    readLink: _readLink,
  );
  unawaited(
    showAddConfigPanel(tester.element(find.byKey(_hostBodyKey)), flow: flow),
  );
  await _pumpSteps(tester);
  await tester.enterText(find.byType(TextField), link);
  await _pumpSteps(tester);
  unawaited(flow.submit());
  await _pumpSteps(tester);
  if (end != null) {
    await tester.tap(
      find.descendant(
        of: find.byType(GlitchDialog),
        matching: find.text(AppLocale.en.translations.addConfig.submit),
      ),
    );
  }
  await _pumpSteps(tester);
  await _pumpSteps(tester);
}

/// Step 1 over [text], which it cannot take.
Future<void> _driveUnreadable(
  WidgetTester tester, {
  required ThemeVariant variant,
  required String text,
  required ImportedLink link,
}) async {
  await _pumpEmptyHome(tester, mode: ShellMode.mobile, variant: variant);
  final host = tester.element(find.byKey(_hostBodyKey));
  final flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) =>
            fail('no link is replaced'),
    addSubscription:
        (_, {onCreated, cancelled, letThrough}) =>
            fail('no subscription is added'),
    deleteSubscription: (_) async => const Ok(null),
    addConfigs: _storeNothing,
    readLink: (_) async => link,
    scanner: _scannerFor(host),
    scanHost: QrScanHost(),
  );
  unawaited(showAddConfigPanel(host, flow: flow));
  await _pumpSteps(tester);
  await tester.enterText(find.byType(TextField), text);
  await _pumpSteps(tester);
}

/// The links of the design's frames AM10 / AS8 (a subscription) and AM16 /
/// AS14 (one server), with made-up addresses.
final _incomingSubscription =
    incomingLinkFrom(
          'glitch://import/https://spellbox.io/sub/8f3ac91e2b7dasdpja',
        )
        as IncomingImport;
final _incomingInsecure =
    incomingLinkFrom(
          'glitch://import/http://spellbox.io/sub/8f3ac91e2b7dasdpja',
        )
        as IncomingImport;
final _incomingLocal =
    incomingLinkFrom(
          'glitch://import/https://192.168.1.1/sub/8f3ac91e2b7dasdpja',
        )
        as IncomingImport;
final _incomingServer =
    incomingLinkFrom(
          'glitch://import/vless://00000000-0000-4000-8000-000000000000'
          '@ams1.spellbox.io:443?type=xhttp&security=reality'
          '&sni=www.microsoft.com&path=%2Fxhttp&fp=chrome&pbk=FAKEKEY'
          '#Amsterdam%201',
        )
        as IncomingImport;

final _incomingUnverified =
    incomingLinkFrom(
          'glitch://import/hysteria2://fake@203.0.113.60:8443'
          '?sni=www.example.com&insecure=1#Helsinki%202',
        )
        as IncomingImport;

/// Opens the stepper over the empty home holding the servers a link from
/// outside carried: the field says how many, and each is named under it.
/// Opens the stepper over the empty home on a link from outside, and with
/// [accept] presses Add, which for a subscription goes on to step 3 (AM17,
/// AS15) with the masked address in the field.
Future<void> _driveIncoming(
  WidgetTester tester,
  IncomingImport link, {
  bool accept = false,
}) async {
  final fetching = Completer<Result<FirstFetch, RepositoryFailure>>();
  final host = tester.element(find.byKey(_hostBodyKey));
  final flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) =>
            fail('no link is replaced'),
    addSubscription: (_, {onCreated, cancelled, letThrough}) {
      onCreated?.call(_summary.providerId);
      return fetching.future;
    },
    deleteSubscription: (_) async => const Ok(null),
    addConfigs: _storeNothing,
    readLink: _readLink,
    incoming: link,
    scanner: _scannerFor(host),
    scanHost: QrScanHost(),
  );

  unawaited(showAddConfigPanel(host, flow: flow));
  await _pumpSteps(tester);
  if (!accept) return;

  await tester.tap(find.text(AppLocale.en.translations.addConfig.submit));
  await _pumpSteps(tester);
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell
        in const {
          'simple': ShellMode.desktopSimple,
          'mobile': ShellMode.mobile,
        }.entries) {
      final prefix = shell.key == 'simple' ? 'as' : 'am';

      group('${shell.key} ${variant.key}', () {
        Future<void> pump(WidgetTester tester) =>
            _pumpEmptyHome(tester, mode: shell.value, variant: variant.value);

        // Design golden: AS0 goldens/add_stepper_as0
        // Design golden: AM0 goldens/add_stepper_am0
        testWidgets('${prefix.toUpperCase()}0 the empty home', (tester) async {
          await pump(tester);
          await _expect(tester, '${prefix}0_${variant.key}');
        });

        // Design golden: AS1 goldens/add_stepper_as1
        // Design golden: AM1 goldens/add_stepper_am1
        testWidgets('${prefix.toUpperCase()}1 empty', (tester) async {
          await pump(tester);
          await _drive(
            tester,
            _Frame.step1,
            formatsOpen: shell.value.isDesktopScope,
          );
          await _expect(tester, '${prefix}1_${variant.key}');
        });

        // Design golden: AS3 goldens/add_stepper_as3
        // Design golden: AM3 goldens/add_stepper_am3
        testWidgets('${prefix.toUpperCase()}3 a subscription link', (
          tester,
        ) async {
          await pump(tester);
          await _drive(tester, _Frame.step22);
          await _expect(tester, '${prefix}3_${variant.key}');
        });

        // Design golden: AS4 goldens/add_stepper_as4
        // Design golden: AM4 goldens/add_stepper_am4
        testWidgets('${prefix.toUpperCase()}4 an http link', (tester) async {
          await pump(tester);
          await _drive(tester, _Frame.step22, link: _httpLink);
          await _expect(tester, '${prefix}4_${variant.key}');
        });

        testWidgets('${prefix.toUpperCase()}4 a link to a local address', (
          tester,
        ) async {
          await pump(tester);
          await _drive(tester, _Frame.step22, link: _localLink);
          await _expect(tester, '${prefix}4_local_${variant.key}');
        });

        // Design golden: AS5 goldens/add_stepper_as5
        // Design golden: AM5 goldens/add_stepper_am5
        testWidgets('${prefix.toUpperCase()}5 fetching', (tester) async {
          await pump(tester);
          await _drive(tester, _Frame.step3);
          await _expect(tester, '${prefix}5_${variant.key}');
        });

        // Design golden: AS6 goldens/add_stepper_as6
        // Design golden: AM6 goldens/add_stepper_am6
        testWidgets('${prefix.toUpperCase()}6 added', (tester) async {
          await pump(tester);
          await _drive(tester, _Frame.step4);
          await _expect(tester, '${prefix}6_${variant.key}');
        });

        final confirmId = shell.key == 'simple' ? 'as8' : 'am10';
        final serverId = shell.key == 'simple' ? 'as14' : 'am16';
        final linkedFetchId = shell.key == 'simple' ? 'as15' : 'am17';

        // Design golden: AS8 goldens/add_stepper_as8
        // Design golden: AM10 goldens/add_stepper_am10
        testWidgets('${confirmId.toUpperCase()} a subscription link from '
            'outside', (tester) async {
          await pump(tester);
          await _driveIncoming(tester, _incomingSubscription);
          await _expect(tester, '${confirmId}_${variant.key}');
        });

        // Design golden: AS14 goldens/add_stepper_as14
        // Design golden: AM16 goldens/add_stepper_am16
        testWidgets('${serverId.toUpperCase()} a server link from outside', (
          tester,
        ) async {
          await pump(tester);
          await _driveIncoming(tester, _incomingServer);
          await _expect(tester, '${serverId}_${variant.key}');
        });

        final unverifiedId = shell.key == 'simple' ? 'as27' : 'am36';

        // Design golden: AS27 goldens/add_stepper_as27
        // Design golden: AM36 goldens/add_stepper_am36
        testWidgets('${unverifiedId.toUpperCase()} a server whose '
            'certificate is not checked', (tester) async {
          await pump(tester);
          await _driveIncoming(tester, _incomingUnverified);
          await _expect(tester, '${unverifiedId}_${variant.key}');
        });

        final warnedId = shell.key == 'simple' ? 'as17' : 'am20';

        // Design golden: AS17 goldens/add_stepper_as17
        // Design golden: AM20 goldens/add_stepper_am20
        testWidgets('${warnedId.toUpperCase()} an http subscription link '
            'from outside', (tester) async {
          await pump(tester);
          await _driveIncoming(tester, _incomingInsecure);
          await _expect(tester, '${warnedId}_${variant.key}');
        });

        testWidgets('${warnedId.toUpperCase()} an https subscription link '
            'to a local address from outside', (tester) async {
          await pump(tester);
          await _driveIncoming(tester, _incomingLocal);
          await _expect(tester, '${warnedId}_local_${variant.key}');
        });

        // Design golden: AS15 goldens/add_stepper_as15
        // Design golden: AM17 goldens/add_stepper_am17
        testWidgets('${linkedFetchId.toUpperCase()} the first fetch of a '
            'link from outside', (tester) async {
          await pump(tester);
          await _driveIncoming(tester, _incomingSubscription, accept: true);
          await _expect(tester, '${linkedFetchId}_${variant.key}');
        });

        // Design golden: AS7 goldens/add_stepper_as7
        // Design golden: AM7 goldens/add_stepper_am7
        testWidgets('${prefix.toUpperCase()}7 closing over a link', (
          tester,
        ) async {
          await pump(tester);
          await _drive(tester, _Frame.closing);
          await _expect(tester, '${prefix}7_${variant.key}');
        });
      });
    }
  }

  // Design golden: AP12 goldens/add_stepper_ap12
  testWidgets('AP12 an http subscription link from outside', (tester) async {
    await _pumpEmptyHome(
      tester,
      mode: ShellMode.desktopAdvanced,
      variant: ThemeVariant.dark,
    );
    await _driveIncoming(tester, _incomingInsecure);
    await _expect(tester, 'ap12_dark');
  });

  // Step 3.1: why a subscription brought no servers, and the step from there.
  // Design golden: AM37 goldens/add_stepper_am37
  // Design golden: AM38 goldens/add_stepper_am38
  // Design golden: AM39 goldens/add_stepper_am39
  // Design golden: AM40 goldens/add_stepper_am40
  // Design golden: AM41 goldens/add_stepper_am41
  // Design golden: AS28 goldens/add_stepper_as28
  // Design golden: AS30 goldens/add_stepper_as30
  for (final variant in goldenVariants.entries) {
    for (final (id, mode, reason) in const [
      ('am37', ShellMode.mobile, 'offline'),
      ('am38', ShellMode.mobile, 'unreachable'),
      ('am39', ShellMode.mobile, 'devices'),
      ('am40', ShellMode.mobile, 'refused'),
      ('am41', ShellMode.mobile, 'unreadable'),
      ('as28', ShellMode.desktopSimple, 'unreachable'),
      ('as30', ShellMode.desktopSimple, 'devices'),
    ]) {
      testWidgets('${id.toUpperCase()} no servers: $reason, ${variant.key}', (
        tester,
      ) async {
        await _driveNoServers(
          tester,
          mode: mode,
          variant: variant.value,
          noServers: _noServers[reason]!,
        );
        await _expect(tester, '${id}_${variant.key}');
      });
    }

    // The kill switch and one download past it: the question, an http link, the
    // two ways a download let through can end, one that cannot be let through,
    // and a service that does not start.
    // Design golden: AS37 goldens/add_stepper_as37
    // Design golden: AS38 goldens/add_stepper_as38
    // Design golden: AS33 goldens/add_stepper_as33
    // Design golden: AS34 goldens/add_stepper_as34
    // Design golden: AS35 goldens/add_stepper_as35
    // Design golden: AS36 goldens/add_stepper_as36
    for (final (id, link, end) in [
      ('as37', _subscriptionLink, null),
      ('as38', _httpLink, null),
      ('as33', _subscriptionLink, const NotLetThrough()),
      ('as34', _subscriptionLink, const BrokenOff()),
      ('as35', _subscriptionLink, null),
      ('as36', _subscriptionLink, const NoServiceAnswer()),
    ]) {
      testWidgets(
        '${id.toUpperCase()} the kill switch, ${variant.key}',
        (tester) async {
          await _driveKillSwitch(
            tester,
            mode: ShellMode.desktopSimple,
            variant: variant.value,
            link: link,
            end: end,
            supported: id != 'as35',
          );
          await _expect(tester, '${id}_${variant.key}');
        },
        variant: const TargetPlatformVariant({TargetPlatform.windows}),
      );
    }

    // Design golden: AM42 goldens/add_stepper_am42
    testWidgets('AM42 a Happ link, ${variant.key}', (tester) async {
      await _driveUnreadable(
        tester,
        variant: variant.value,
        text: 'happ://crypt4/kQ7xV2mZr9LbT0uYpW3sEo8aJcNdHf',
        link: const ImportedEncrypted('Happ'),
      );
      await _expect(tester, 'am42_${variant.key}');
    });

    // Design golden: AM43 goldens/add_stepper_am43
    testWidgets('AM43 two links, ${variant.key}', (tester) async {
      const links = [_subscriptionLink, 'https://mugvpn.example/s/4b1c7e90'];
      await _driveUnreadable(
        tester,
        variant: variant.value,
        text: links.join('\n'),
        link: const ImportedSeveral(links),
      );
      await _expect(tester, 'am43_${variant.key}');
    });
  }

  // Design golden: AM44 goldens/add_stepper_am44
  testWidgets('AM44 no servers on a small phone with large text', (
    tester,
  ) async {
    useSmallPhone(tester);
    await _driveNoServers(
      tester,
      mode: ShellMode.mobile,
      variant: ThemeVariant.dark,
      noServers: _noServers['unreachable']!,
      size: smallPhoneSize,
      locale: AppLocale.de,
    );
    await _expect(tester, 'am44_dark');
  });

  // Design golden: AP17 goldens/add_stepper_ap17
  testWidgets('AP17 the address does not answer', (tester) async {
    await _driveNoServers(
      tester,
      mode: ShellMode.desktopAdvanced,
      variant: ThemeVariant.dark,
      noServers: _noServers['unreachable']!,
    );
    await _expect(tester, 'ap17_dark');
  });

  // Step 2.1: an AmneziaWG config pasted. The editor numbers its lines and
  // colours the INI; the field grows to hold it whole.
  for (final variant in goldenVariants.entries) {
    for (final shell in goldenShells.entries) {
      final id = switch (shell.value) {
        ShellMode.mobile => 'am2',
        ShellMode.desktopSimple => 'as2',
        ShellMode.desktopAdvanced => 'ap2',
        ShellMode.tablet ||
        ShellMode.television => throw UnsupportedError('no TV or tablet frame'),
      };
      // Design golden: AS2 goldens/add_stepper_as2
      // Design golden: AM2 goldens/add_stepper_am2
      // Design golden: AP2 goldens/add_stepper_ap2
      testWidgets('${id.toUpperCase()} a pasted config, ${variant.key}', (
        tester,
      ) async {
        await _pumpEmptyHome(tester, mode: shell.value, variant: variant.value);
        await _drive(tester, _Frame.step22, link: _pastedConfig);
        await _expect(tester, '${id}_${variant.key}');
      });
    }
  }

  // A config longer than the sheet holds: the field stops growing where the
  // container is at its maximum and scrolls inside, and with the keyboard up
  // the sheet is lower, so it stops sooner.
  testWidgets('AM2 a long config fills the sheet', (tester) async {
    await _pumpEmptyHome(
      tester,
      mode: ShellMode.mobile,
      variant: ThemeVariant.dark,
    );
    await _drive(tester, _Frame.step22, link: _longConfig);
    await _expect(tester, 'am2_long_dark');
  });

  testWidgets('AM2 a long config with the keyboard up', (tester) async {
    await _pumpEmptyHome(
      tester,
      mode: ShellMode.mobile,
      variant: ThemeVariant.dark,
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    addTearDown(tester.view.resetViewInsets);
    await _drive(tester, _Frame.step22, link: _longConfig);
    await _expect(tester, 'am2_long_keyboard_dark');
  });

  testWidgets('AS2 a long config fills the drawer', (tester) async {
    await _pumpEmptyHome(
      tester,
      mode: ShellMode.desktopSimple,
      variant: ThemeVariant.dark,
    );
    await _drive(tester, _Frame.step22, link: _longConfig);
    await _expect(tester, 'as2_long_dark');
  });

  // A JSON config with its array of outbounds folded: the numbers skip the
  // hidden lines and the folded line ends in … and its closing bracket.
  for (final variant in goldenVariants.entries) {
    for (final shell
        in const {
          'am2': ShellMode.mobile,
          'as2': ShellMode.desktopSimple,
        }.entries) {
      testWidgets(
        '${shell.key.toUpperCase()} a folded xray config, ${variant.key}',
        (tester) async {
          await _pumpEmptyHome(
            tester,
            mode: shell.value,
            variant: variant.value,
          );
          await _drive(tester, _Frame.step22, link: _pastedXray);
          await tester.tap(find.byIcon(GlitchIcons.keyboardArrowDown).at(1));
          await _pumpSteps(tester);
          await _expect(tester, '${shell.key}_folded_${variant.key}');
        },
      );
    }
  }
}
