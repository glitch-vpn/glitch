// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/connect_looks/mascot_look.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/core/ui/empty_state.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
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
import '../support/pump_screen.dart';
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
}) => pumpScreen(
  tester,
  GlitchShell(
    selected: ShellDestination.home,
    onSelected: (_) {},
    onToggleTheme: () {},
    onDragWindow: mode.isDesktopScope ? () {} : null,
    onMinimize: mode.isDesktopScope ? () {} : null,
    onClose: mode.isDesktopScope ? () {} : null,
    body: _EmptyHome(mode: mode),
  ),
  mode: mode,
  variant: variant,
  overrides: [
    detailsOverride(spellboxDetails()),
    configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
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

enum _Frame { step1, step22, step3, step31, step4, closing, closingFailed }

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
    addSubscription: (_, {onCreated, cancelled}) => fetching.future,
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

  if (frame == _Frame.step31 || frame == _Frame.closingFailed) {
    fetching.complete(
      const Ok(
        FirstFetchFailed(
          1,
          NoServers(
            NoServersReason.providerDown,
            failure: FetchFailure(
              FetchFailureKind.serverUnavailable,
              status: 503,
            ),
          ),
        ),
      ),
    );
    await _pumpSteps(tester);
    if (frame == _Frame.closingFailed) {
      await tester.binding.handlePopRoute();
      await _pumpSteps(tester);
    }
    return;
  }

  fetching.complete(Ok(FirstFetchLanded(_summary)));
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
    addSubscription: (_, {onCreated, cancelled}) => fetching.future,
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
      final failedId = shell.key == 'simple' ? 'as13' : 'am15';
      final closingFailedId = shell.key == 'simple' ? 'as16' : 'am18';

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

        // Design golden: AS13 goldens/add_stepper_as13
        // Design golden: AM15 goldens/add_stepper_am15
        testWidgets('${failedId.toUpperCase()} the first fetch failed', (
          tester,
        ) async {
          await pump(tester);
          await _drive(tester, _Frame.step31);
          await _expect(tester, '${failedId}_${variant.key}');
        });

        testWidgets(
          // Design golden: AS16 goldens/add_stepper_as16
          // Design golden: AM18 goldens/add_stepper_am18
          '${closingFailedId.toUpperCase()} closing the failed fetch',
          (tester) async {
            await pump(tester);
            await _drive(tester, _Frame.closingFailed);
            await _expect(tester, '${closingFailedId}_${variant.key}');
          },
        );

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

  // Design golden: AP11 goldens/add_stepper_ap11
  testWidgets('AP11 the first fetch failed', (tester) async {
    await _pumpEmptyHome(
      tester,
      mode: ShellMode.desktopAdvanced,
      variant: ThemeVariant.dark,
    );
    await _drive(tester, _Frame.step31);
    await _expect(tester, 'ap11_dark');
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
