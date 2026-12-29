// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/first_run/first_run_gate.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/data_providers.dart' show preferencesProvider;
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/config_receiver.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/first_run_host.dart';
import '../support/fixtures.dart';
import '../support/golden_frames.dart';
import '../support/no_servers_store.dart';
import '../support/pump_screen.dart';
import '../support/fake_listening_link.dart';
import '../support/subscription_details_fixture.dart';
import '../support/tv_add_harness.dart';
import '../support/tv_harness.dart';

// The first run as K44 draws it, in the two themes (the television in four):
// Add servers with nothing added and with Example VPN added, Home style, Settings
// mode, and the steps after a provider's import link on the phone (OM1 to OM5);
// the same steps on the desktop (OS1 to OS3) and the tablet (OB1, OB2); the
// television's one step (TV128), what follows its first add (TV176 to TV178)
// and a subscription with no servers (TV194). A golden cannot see a tap or the crossfade
// between steps, which the widget tests of the first run drive.

final _labels = AppLocale.en.translations;

/// Example VPN with the 19 servers the frames draw.
final _glitchVpn = [
  ProviderWithServers(
    provider: subscriptionProvider(1, 'Example VPN'),
    servers: [for (var id = 1; id <= 19; id++) savedServer(id, 'Server $id')],
  ),
];

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) => goldenFrames(
  file: 'first_run',
  name: name,
  label: label,
  pump: pump,
  variants: goldenVariants,
);

final _spellbox = [
  ProviderWithServers(
    provider: subscriptionProvider(2, 'Spellbox VPN'),
    servers: [
      for (final server in exampleServers()) server.copyWith(favourite: false),
    ],
  ),
];

final _ownServer = [
  ProviderWithServers(
    provider: manualProvider,
    servers: [tvReceivedFileServer.copyWith(lastPingMs: const Value(61))],
  ),
];

/// The television's first run over the app's shell, on groups a test adds to.
void _tvFrames(
  String name,
  String label,
  Future<void> Function(
    WidgetTester tester,
    StreamController<List<ProviderWithServers>> groups,
    FakeConfigReceiver receiver,
  )
  drive, {
  List<ProviderWithServers> groups = const [],

  /// The choice in force once a server is in, which the app settles on.
  ServerSelection? selection,

  /// The subscription with no servers and its reason.
  NoServersStore Function()? noServersStore,
}) => goldenFrames(
  file: 'first_run',
  name: name,
  label: label,
  settleDPad: true,
  pump: (tester, variant) async {
    RecordingAddController.stored.clear();
    RecordingAddController.firstFetch = Completer();
    final stream = StreamController<List<ProviderWithServers>>()..add(groups);
    addTearDown(() => unawaited(stream.close()));
    final receiver = FakeConfigReceiver(
      remaining: const Duration(seconds: 102),
      now: () => tvMoment,
    );
    await pumpFirstRun(
      tester,
      mode: ShellMode.television,
      variant: variant,
      groupsStream: stream.stream,
      subscriptions: {
        2: meteredSubscription(
          2,
          'Spellbox VPN',
          0,
          expiresAt: DateTime(2026, 9, 28),
          lastSuccessAt: tvMoment,
        ),
      },
      noServersStore: noServersStore?.call(),
      home: const HomeShell(animate: false),
      overrides: [
        clockProvider.overrideWithValue(() => tvMoment),
        configReceiverOpenerProvider.overrideWithValue(receiver.opener),
        receivedConfigReaderProvider.overrideWithValue(readReceivedAtOnce),
        homeControllerProvider.overrideWith(
          () => RecordingAddController(selection),
        ),
        detailsOverride(spellboxDetails(providerId: 7)),
      ],
    );
    await settleTv(tester);
    await drive(tester, stream, receiver);
    await finishPendingPaints(tester);
  },
);

/// The step after Add servers: Next on the page that holds Example VPN.
Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.text(_labels.common.next));
  await pumpFrames(tester);
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    // The flags of TV177's countries decode off the frame.
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  // Design golden: OM27 goldens/first_run_om27
  // Design golden: OM28 goldens/first_run_om28
  // Design golden: OM29 goldens/first_run_om29
  // Design golden: OS5 goldens/first_run_os5
  // Design golden: OS6 goldens/first_run_os6
  // Design golden: OS7 goldens/first_run_os7
  for (final (name, mode, lost, confirm) in [
    ('om27', ShellMode.mobile, false, false),
    ('om28', ShellMode.mobile, true, false),
    ('om29', ShellMode.mobile, true, true),
    ('os5', ShellMode.desktopSimple, false, false),
    ('os6', ShellMode.desktopSimple, true, false),
    ('os7', ShellMode.desktopSimple, true, true),
  ]) {
    _frames(name, 'opening saved data', (tester, variant) async {
      final failure = StoreKeyUnavailable(
        reset: lost ? () async => true : null,
        windowsPassword: lost && mode.isDesktopScope,
      );
      await pumpScreen(
        tester,
        underStatusBar(const FirstRunGate(child: SizedBox.shrink())),
        mode: mode,
        variant: variant,
        overrides: [
          preferencesProvider.overrideWith((ref) => Stream.error(failure)),
        ],
        // The failed read and the dialog both need frames.
        tickersEnabled: true,
        settle: false,
      );
      await pumpFrames(tester);
      if (confirm) {
        await tester.tap(find.text(_labels.storeFailure.startOver));
        await pumpFrames(tester);
      }
    });
  }

  // Design golden: OM1 goldens/first_run_om1
  _frames('om1', 'phone, Add servers', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant);
  });

  // Design golden: OM2 goldens/first_run_om2
  _frames('om2', 'phone, Example VPN added', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant, groups: _glitchVpn);
  });

  // Design golden: OM3 goldens/first_run_om3
  _frames('om3', 'phone, Home style', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant, groups: _glitchVpn);
    await _next(tester);
  });

  // Design golden: OM4 goldens/first_run_om4
  _frames('om4', 'phone, Settings mode', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant, groups: _glitchVpn);
    await _next(tester);
    await _next(tester);
  });

  // Design golden: OM5 goldens/first_run_om5
  _frames('om5', 'phone, after an import link', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant, importLaunch: true);
  });

  // Design golden: OS1 goldens/first_run_os1
  _frames('os1', 'desktop, Add servers', (tester, variant) async {
    await pumpFirstRun(tester, mode: ShellMode.desktopSimple, variant: variant);
  });

  // Design golden: OS2 goldens/first_run_os2
  _frames('os2', 'desktop, Home style', (tester, variant) async {
    await pumpFirstRun(
      tester,
      mode: ShellMode.desktopSimple,
      variant: variant,
      groups: _glitchVpn,
    );
    await _next(tester);
    await hoverOver(
      tester,
      find.text(_labels.settings.homeStyle.list),
      settle: false, // the mascot never stops
    );
  });

  // Design golden: OS3 goldens/first_run_os3
  _frames('os3', 'desktop, Settings mode', (tester, variant) async {
    await pumpFirstRun(
      tester,
      mode: ShellMode.desktopSimple,
      variant: variant,
      groups: _glitchVpn,
    );
    await _next(tester);
    await _next(tester);
  });

  // Design golden: OB1 goldens/first_run_ob1
  _frames('ob1', 'tablet, Add servers', (tester, variant) async {
    await pumpFirstRun(tester, mode: ShellMode.tablet, variant: variant);
  });

  // Design golden: OB2 goldens/first_run_ob2
  _frames('ob2', 'tablet, Home style', (tester, variant) async {
    await pumpFirstRun(
      tester,
      mode: ShellMode.tablet,
      variant: variant,
      groups: _glitchVpn,
      homeStyle: HomeStyle.list,
    );
    await _next(tester);
  });

  // Design golden: TV128 goldens/first_run_tv128
  goldenFrames(
    file: 'first_run',
    name: 'tv128',
    label: 'television, Add servers',
    settleDPad: true,
    pump: (tester, variant) async {
      await pumpFirstRun(
        tester,
        mode: ShellMode.television,
        variant: variant,
        overrides: [
          configReceiverOpenerProvider.overrideWithValue(
            FakeConfigReceiver(remaining: const Duration(seconds: 102)).opener,
          ),
        ],
      );
      // The step stands once the groups load, a frame late: the wordmark's loop
      // is given that frame back.
      await pumpFrames(tester, frames: 9);
    },
  );

  // TV176: a subscription from the phone, the band back to Add servers.
  // Design golden: TV176 goldens/first_run_tv176
  _tvFrames('tv176', 'television, a subscription received', (
    tester,
    groups,
    receiver,
  ) async {
    await sendFromPhone(tester, receiver, tvAddedLink);
  });

  // TV177: Home on the new subscription after Done, the D-pad on Connect.
  // Design golden: TV177 goldens/first_run_tv177
  _tvFrames(
    'tv177',
    'television, Home on the first subscription',
    (tester, groups, receiver) async {},
    groups: _spellbox,
    selection: const SelectedAllProviders(),
  );

  // TV178: Home after an own server, with its toast.
  // Design golden: TV178 goldens/first_run_tv178
  _tvFrames(
    'tv178',
    'television, Home with an own server',
    (tester, groups, receiver) async {
      await sendFromPhone(tester, receiver, tvReceivedAmneziaConfig);
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      groups.add(_ownServer);
      await settleTv(tester);
    },
    selection: const SelectedAllProviders(),
  );

  // TV194: a subscription with no servers over the step, and why.
  // Design golden: TV194 goldens/first_run_tv194
  _tvFrames(
    'tv194',
    'television, a subscription with no servers',
    (tester, groups, receiver) async {},
    groups: [
      ProviderWithServers(
        provider: subscriptionProvider(7, 'spellbox.io'),
        servers: const [],
      ),
    ],
    noServersStore:
        () => NoServersStore(
          subscriptionWithProvider(
            providerId: 7,
            providerName: 'spellbox.io',
            noServers: const NoServers(
              NoServersReason.unreachable,
              failure: FetchFailure(FetchFailureKind.timeout),
            ),
          ),
        ),
  );
}
