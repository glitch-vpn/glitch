// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/device_link/link_envelope.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/vpn/traffic_block.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_motion.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/tv_screen.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/features/diagnostics/presentation/diagnostics_panel.dart';
import 'package:glitch/features/home/application/config_file_picker.dart';
import 'package:glitch/features/home/application/config_receiver.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/pasted_link_reader.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/home/presentation/edit_config_panel.dart';
import 'package:glitch/features/home/presentation/tv/tv_add_config.dart';
import 'package:glitch/features/home/presentation/tv/tv_edit_config.dart';
import 'package:glitch/features/hotspot/application/hotspot_screen_state.dart';
import 'package:glitch/features/hotspot/presentation/hotspot_network_panel.dart';
import 'package:glitch/features/settings/presentation/kill_switch_on_dialog.dart';
import 'package:glitch/features/settings/presentation/new_group_panel.dart';
import 'package:glitch/features/settings/presentation/ping_address_panel.dart';
import 'package:glitch/features/settings/presentation/proxy_panel.dart';
import 'package:glitch/features/settings/presentation/rule_form_sheet.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/diagnostics_run.dart';
import '../support/fake_diagnostics_run.dart';
import '../support/fake_link_opener.dart';
import '../support/fake_listening_link.dart';
import '../support/fake_receiving_link.dart';
import '../support/fake_windows_kill_switch.dart';
import '../support/fixtures.dart';
import '../support/os_link_app.dart';
import '../support/pump_screen.dart';
import '../support/send_to_tv_options.dart';
import '../support/tv_add_harness.dart';
import '../support/tv_harness.dart';

// A link pressed outside over something begun: what stands stays, and a toast
// asks whether to open the link in its place.

final _t = AppLocale.en.translations;
final _losesInput = _t.configImport.openLosesInput;
final _onlyAsks = _t.linkWarning.title;
final _dropsPrevious = _t.configImport.openDropsPrevious;
final _endsTvLink = _t.configImport.openEndsTvLink;
final _losesReport = _t.configImport.openLosesReport;
final _losesReceived = _t.configImport.openLosesReceived;
String _import(String url) => 'glitch://import/${base64Text(url)}';
final _first = _import('https://one.example.invalid/token');
final _second = _import('https://two.example.invalid/token');
final _servers = _import(
  'trojan://p@a.example.invalid:443#A\ntrojan://p@b.example.invalid:443#B',
);
final _routing =
    'glitch://routing/add/${base64Text('{"proxy":["example.org"]}')}';

typedef _Open = Future<Object?> Function(BuildContext context, WidgetRef ref);

Future<Finder> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(EditableText).first, text);
  await tester.pump();
  return find.text(text);
}

final _routedRule = routingRule(
  1,
  RuleKind.domain,
  'example.org',
  RuleOutcome.route,
  groupId: 1,
);

const _hotspot = HotspotScreenState(
  look: HotspotLook.withoutVpn,
  reason: null,
  name: 'Glitch',
  passphrase: 'made-up-phrase',
  band: HotspotBandChoice.auto,
  bands: [HotspotBandChoice.auto],
  blockWithoutVpn: false,
  blockHeldByKillSwitch: false,
  devices: [],
  canBlockMore: false,
);

const _awaitingKeep = WindowsKillSwitchState(
  service: WindowsServicePresence.running,
  on: true,
  awaitingKeep: 15,
  trial: 1,
  reported: true,
);

class _KeptKillSwitch extends FakeWindowsKillSwitch {
  _KeptKillSwitch()
    : super(
        const WindowsKillSwitchState(service: WindowsServicePresence.running),
      );

  @override
  Future<TrafficBlockAnswer> keep() async => TrafficBlockAnswer.applied;
}

void main() {
  setUpAll(loadAppFonts);

  final app = OsLinkApp();

  Future<void> openStepper(WidgetTester tester, {String? typed}) async {
    await tester.tap(find.byIcon(GlitchIcons.add).first);
    await pumpFrames(tester);
    if (typed == null) return;
    await tester.enterText(find.byType(TextField), typed);
    await pumpFrames(tester);
  }

  for (final (kind, link) in [
    ('a subscription', _second),
    ('several servers', _servers),
    ('a routing profile', _routing),
    ('a link to a TV', toListenerLink),
    ('a link from a TV', fromListenerLink),
  ]) {
    testWidgets('$kind over another link waiting for Add says so', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      await app.deliver(tester, _first);
      expect(linkQuestion, findsNothing);

      await app.deliver(tester, link);
      expect(find.text(_dropsPrevious), findsOneWidget);
      expect(find.text('https://one.example.invalid/********'), findsOneWidget);
    });
  }

  for (final (kind, link) in [
    ('a subscription', _second),
    ('several servers', _servers),
    ('a routing profile', _routing),
    ('a link from a TV', fromListenerLink),
  ]) {
    testWidgets('$kind over typed text says so and leaves the text', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      await openStepper(tester, typed: 'typed by hand');

      await app.deliver(tester, link);
      expect(linkQuestion, findsOneWidget);
      expect(find.text('typed by hand'), findsOneWidget);
    });
  }

  for (final (step, open) in [
    ('Send to TV', toListenerLink),
    ('Receive from TV', fromListenerLink),
  ]) {
    testWidgets('over a filled $step every link says so', (tester) async {
      await app.pump(tester, ShellMode.mobile);
      await app.deliver(tester, open);
      await pumpPastLinkHold(tester);
      expect(linkQuestion, findsNothing);

      await app.deliver(tester, _first);
      expect(linkQuestion, findsOneWidget);
      expect(find.text(_t.deviceLink.connect), findsOneWidget);
    });
  }

  testWidgets('a link over a first fetch says that the previous one is not '
      'added', (tester) async {
    RecordingAddController.firstFetch = Completer();
    await app.pump(
      tester,
      ShellMode.mobile,
      overrides: [
        homeControllerProvider.overrideWith(RecordingAddController.new),
        pastedLinkReaderProvider.overrideWithValue(readLinkAtOnce),
      ],
    );
    await openStepper(tester, typed: 'https://one.example.invalid/token');
    await tester.tap(find.text(_t.addConfig.submit));
    await pumpFrames(tester);
    expect(openAddConfigOf(tester).flow?.step, AddConfigStep.fetching);

    await app.deliver(tester, _second);
    expect(find.text(_dropsPrevious), findsOneWidget);
  });

  for (final (step, open) in [
    ('Send to TV', toListenerLink),
    ('Receive from TV', fromListenerLink),
  ]) {
    testWidgets('a link over a connected $step says that the connection ends', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      await app.deliver(tester, open);
      await pumpPastLinkHold(tester);
      await tester.tap(find.text(_t.deviceLink.connect));
      await pumpFrames(tester);
      expect(find.text(_t.deviceLink.connect), findsNothing);

      await app.deliver(tester, _first);
      expect(find.text(_endsTvLink), findsOneWidget);
    });
  }

  for (final (kind, document, words) in [
    (
      'a report',
      () => FakeReceivingLink.of(
        LinkDocumentKind.report,
        sampleReport(sampleRun(count: 2)).bytes,
      ),
      _losesReport,
    ),
    (
      'logs',
      () => FakeReceivingLink.text(LinkDocumentKind.logs, 'a line'),
      _onlyAsks,
    ),
  ]) {
    testWidgets('a link over $kind from a TV says what is so', (tester) async {
      await app.pump(
        tester,
        ShellMode.mobile,
        receiveWith: FakeLinkOpener.receiving(Ok(document())),
      );
      await app.deliver(tester, fromListenerLink);
      await pumpPastLinkHold(tester);
      await tester.tap(find.text(_t.deviceLink.connect));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await pumpFrames(tester);
      expect(find.text(_t.deviceLink.receiveFromTv), findsNothing);

      await app.deliver(tester, _first);
      expect(find.text(words), findsOneWidget);
    });
  }

  for (final (kind, link, step) in [
    ('a subscription', _second, AddConfigStep.linkConfirm),
    ('several servers', _servers, AddConfigStep.rawConfig),
  ]) {
    testWidgets('$kind takes the place of an untouched Send to TV', (
      tester,
    ) async {
      await app.pump(
        tester,
        ShellMode.mobile,
        overrides: [pastedLinkReaderProvider.overrideWithValue(readLinkAtOnce)],
      );
      await openStepper(tester);
      openAddConfigOf(tester).flow!.openSendToTv();
      await pumpFrames(tester);
      expect(openAddConfigOf(tester).flow?.step, AddConfigStep.sendToTv);

      await app.deliver(tester, link);
      expect(linkQuestion, findsNothing);
      expect(openAddConfigOf(tester).flow?.step, step);
      await pumpPastLinkHold(tester);
    });
  }

  group("the Kill switch's keep", () {
    final keep = _t.settings.killSwitch.keep;
    late _KeptKillSwitch killSwitch;

    Future<void> openDialog(WidgetTester tester) async {
      killSwitch = _KeptKillSwitch();
      await app.pump(
        tester,
        ShellMode.desktopSimple,
        overrides: [windowsKillSwitchProvider.overrideWith(() => killSwitch)],
      );
      unawaited(showKillSwitchOnDialog(tester.element(find.byType(HomeShell))));
      await pumpFrames(tester);
    }

    testWidgets('holds the last link until it is answered', (tester) async {
      await openDialog(tester);
      killSwitch.report(_awaitingKeep);
      await pumpFrames(tester);

      await app.deliver(tester, _first);
      await app.deliver(tester, _second);
      expect(find.text(keep.title), findsOneWidget);
      expect(linkQuestion, findsNothing);

      await tester.tap(find.text(keep.keep));
      await pumpFrames(tester);
      expect(find.text(keep.title), findsNothing);
      expect(killSwitch.turnedOff, isFalse);
      expect(find.text('https://two.example.invalid/********'), findsOneWidget);
      await pumpPastLinkHold(tester);
    });

    testWidgets('stays under Open of a toast that came before it', (
      tester,
    ) async {
      await openDialog(tester);
      await app.deliver(tester, _first);
      expect(linkQuestion, findsOneWidget);
      killSwitch.report(_awaitingKeep);
      await pumpFrames(tester);

      await pressOpenLink(tester);
      expect(find.text(keep.title), findsOneWidget);
      expect(killSwitch.turnedOff, isFalse);

      await tester.tap(find.text(keep.keep));
      await pumpFrames(tester);
      expect(killSwitch.turnedOff, isFalse);
      expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);
      await pumpPastLinkHold(tester);
    });
  });

  testWidgets('the television says so too', (tester) async {
    await underAndroid(() async {
      await app.pump(tester, ShellMode.television);
      await app.deliver(tester, _first);
      await app.deliver(tester, _second);
      expect(linkQuestion, findsOneWidget);
    });
  });

  testWidgets('a flood of links raises one toast', (tester) async {
    await app.pump(tester, ShellMode.mobile);
    await app.deliver(tester, _first);
    for (var press = 0; press < 20; press++) {
      app.source.controller.add(_second);
    }
    await app.deliver(tester, _routing);

    expect(linkQuestion, findsOneWidget);
  });

  testWidgets('the link on its confirmation, pressed again, says nothing', (
    tester,
  ) async {
    await app.pump(tester, ShellMode.mobile);
    await app.deliver(tester, _first);
    await app.deliver(tester, _first);
    expect(linkQuestion, findsNothing);
  });

  testWidgets('a routing link and a subscription at once: one opens, the other '
      'says that it did not', (tester) async {
    await app.pump(tester, ShellMode.mobile);
    app.source.controller.add(_routing);
    await app.deliver(tester, _first);

    expect(linkQuestion, findsOneWidget);
    final confirmed =
        openAddConfigOf(tester).flow?.step == AddConfigStep.linkConfirm;
    final imported = find.text(_t.routingImport.title).evaluate().isNotEmpty;
    expect(confirmed != imported, isTrue);
  });

  group('a link over', () {
    // What the person has begun, each with what must still stand after.
    final begun =
        <String, (_Open, Future<Finder> Function(WidgetTester), String)>{
          'a new rule': (
            (context, ref) => showRuleForm(context, groupId: 1),
            (tester) => _type(tester, 'example.org'),
            _losesInput,
          ),
          "an existing rule's chain": (
            (context, ref) => showRuleForm(
              context,
              groupId: 1,
              rule: _routedRule,
              target: const RouteTarget.server(serverId: 1, name: 'A'),
            ),
            (tester) async {
              final labels = _t.settings.routing.route;
              await tester.tap(find.text('A').last);
              await pumpFrames(tester);
              await tester.tap(find.text(labels.chain));
              await pumpFrames(tester);
              return find.text(labels.exitNote);
            },
            _losesInput,
          ),
          'a new group': (
            showNewGroup,
            (tester) => _type(tester, 'Work'),
            _losesInput,
          ),
          'a ping address typed': (
            (context, ref) => showPingAddressPanel(
              context,
              ref,
              stored: 'https://a.example.org/204',
            ),
            (tester) => _type(tester, 'https://b.example.org/204'),
            _losesInput,
          ),
          'a ping address picked': (
            (context, ref) => showPingAddressPanel(context, ref, stored: null),
            (tester) async {
              await tester.tap(find.text(_t.settings.pingAddress.custom));
              await pumpFrames(tester);
              return find.byType(EditableText);
            },
            _losesInput,
          ),
          "the hotspot's settings": (
            (context, ref) =>
                showHotspotNetworkPanel(context, ref, state: _hotspot),
            (tester) => _type(tester, 'Cabin'),
            _losesInput,
          ),
          'the port of the proxy': (
            (context, ref) => showProxyPanel(context),
            (tester) => _type(tester, '10'),
            _losesInput,
          ),
          'an import of a routing profile': (
            (context, ref) => ref.read(routingLinkHandlerProvider).open!(
              '{"proxy":["example.org"]}',
            ),
            (tester) async {
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 300)),
              );
              await pumpFrames(tester);
              return find.text(_t.routingImport.title);
            },
            _dropsPrevious,
          ),
          'a question': (
            (context, ref) => showGlitchDialog(
              context,
              title: 'Delete?',
              cancel: 'Cancel',
              verb: 'Delete',
              mode: ShellMode.mobile,
            ),
            (tester) async => find.text('Delete?'),
            _onlyAsks,
          ),
        };

    for (final MapEntry(key: name, value: (open, begin, words))
        in begun.entries) {
      testWidgets('$name leaves it, and Open gives it up', (tester) async {
        await app.pump(tester, ShellMode.mobile);
        final shell = tester.element(find.byType(HomeShell));
        unawaited(open(shell, shell as WidgetRef));
        await pumpFrames(tester);
        final kept = await begin(tester);
        expect(kept, findsOneWidget);

        for (final link in [_routing, fromListenerLink, _first]) {
          await app.deliver(tester, link);
          expect(kept, findsOneWidget);
          expect(find.text(words), findsOneWidget);
          expect(find.text(_t.editConfig.discard.title), findsNothing);
          expect(openAddConfigOf(tester).flow, isNull);
        }

        await pressOpenLink(tester);
        await pumpFrames(tester);
        expect(kept, findsNothing);
        expect(linkQuestion, findsNothing);
        expect(find.text(_t.editConfig.discard.title), findsNothing);
        expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);
      });
    }

    testWidgets('a rule leaves it when the toast goes, and forgets the link', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      unawaited(
        showRuleForm(tester.element(find.byType(HomeShell)), groupId: 1),
      );
      await pumpFrames(tester);
      await _type(tester, 'example.org');
      await app.deliver(tester, _first);
      expect(linkQuestion, findsOneWidget);

      await tester.pump(GlitchToast.actionDuration);
      await pumpFrames(tester);
      expect(linkQuestion, findsNothing);
      expect(find.text('example.org'), findsOneWidget);
      expect(openAddConfigOf(tester).flow, isNull);
    });

    testWidgets('a rule closed by hand opens the next one at once, and the '
        'question of the first goes', (tester) async {
      await app.pump(tester, ShellMode.mobile);
      unawaited(
        showRuleForm(tester.element(find.byType(HomeShell)), groupId: 1),
      );
      await pumpFrames(tester);
      await _type(tester, 'example.org');
      await app.deliver(tester, _first);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);

      await app.deliver(tester, _second);
      expect(find.text('https://two.example.invalid/********'), findsOneWidget);
      expect(linkQuestion, findsNothing);
    });

    testWidgets('a rule and then over a diagnostics keeps to one question', (
      tester,
    ) async {
      await app.pump(
        tester,
        ShellMode.mobile,
        overrides: [
          fakeDiagnosticsStarter(
            initial: (servers) => sampleRun(count: servers.length, checked: 0),
            onStarted: (_) {},
          ),
        ],
      );
      final shell = tester.element(find.byType(HomeShell));
      unawaited(showRuleForm(shell, groupId: 1));
      await pumpFrames(tester);
      await _type(tester, 'example.org');
      await app.deliver(tester, _first);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
      unawaited(showDiagnosticsPanel(shell));
      await pumpFrames(tester);
      await tester.tap(find.widgetWithText(GlitchButton, _t.diagnostics.run));
      await pumpFrames(tester);

      await app.deliver(tester, _second);
      expect(linkQuestion, findsOneWidget);
      expect(find.text(_t.configImport.openStopsDiagnostics), findsOneWidget);
    });

    testWidgets('a rule takes no press on Open meant for what stood there', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      unawaited(
        showRuleForm(tester.element(find.byType(HomeShell)), groupId: 1),
      );
      await pumpFrames(tester);
      await _type(tester, 'example.org');
      app.source.controller.add(_first);
      for (var frame = 0; frame < 50 && openLink.evaluate().isEmpty; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      await tester.tap(openLink);
      await tester.pump();
      expect(linkQuestion, findsOneWidget);
      expect(find.text('example.org'), findsOneWidget);
    });

    testWidgets('a rule keeps Open under a finger when another comes', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      unawaited(
        showRuleForm(tester.element(find.byType(HomeShell)), groupId: 1),
      );
      await pumpFrames(tester);
      await _type(tester, 'example.org');
      await app.deliver(tester, _first);
      await pumpPastLinkHold(tester);

      final press = await tester.startGesture(tester.getCenter(openLink));
      await tester.pump();
      await app.deliver(tester, _second);
      expect(linkQuestion, findsOneWidget);
      await press.up();
      await pumpFrames(tester);
      await pumpFrames(tester);
      expect(find.text('https://two.example.invalid/********'), findsOneWidget);
    });

    testWidgets('a running diagnostics leaves it running and says so', (
      tester,
    ) async {
      late FakeDiagnosticsRun run;
      await app.pump(
        tester,
        ShellMode.mobile,
        overrides: [
          fakeDiagnosticsStarter(
            initial: (servers) => sampleRun(count: servers.length, checked: 0),
            onStarted: (started) => run = started,
          ),
        ],
      );
      unawaited(showDiagnosticsPanel(tester.element(find.byType(HomeShell))));
      await pumpFrames(tester);
      await tester.tap(find.widgetWithText(GlitchButton, _t.diagnostics.run));
      await pumpFrames(tester);

      await app.deliver(tester, _first);
      expect(run.stops, 0);
      expect(
        find.widgetWithText(GlitchButton, _t.diagnostics.stop),
        findsOneWidget,
      );
      expect(find.text(_t.configImport.openStopsDiagnostics), findsOneWidget);

      await pressOpenLink(tester);
      expect(run.stops, 1);
      expect(find.text(_t.diagnostics.title), findsNothing);
      expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);
    });

    testWidgets('an unsaved diagnostics report says that it is lost', (
      tester,
    ) async {
      late FakeDiagnosticsRun run;
      await app.pump(
        tester,
        ShellMode.mobile,
        overrides: [
          fakeDiagnosticsStarter(
            initial: (servers) => sampleRun(count: servers.length),
            onStarted: (started) => run = started,
          ),
        ],
      );
      unawaited(showDiagnosticsPanel(tester.element(find.byType(HomeShell))));
      await pumpFrames(tester);
      await tester.tap(find.widgetWithText(GlitchButton, _t.diagnostics.run));
      await pumpFrames(tester);
      await tester.runAsync(() async {
        await run.end();
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await pumpFrames(tester);

      await app.deliver(tester, _first);
      expect(find.text(_losesReport), findsOneWidget);
    });

    testWidgets('a question over an edit leaves both, and Open gives both up', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      final shell = tester.element(find.byType(HomeShell));
      unawaited(showEditConfig(shell, savedServer(1, 'A')));
      await pumpFrames(tester);
      await tester.enterText(find.byType(EditableText).last, 'unfinished');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
      final question = find.text(_t.editConfig.discard.title);
      expect(question, findsOneWidget);

      await app.deliver(tester, _first);
      expect(question, findsOneWidget);
      expect(find.text(_losesInput), findsOneWidget);

      await pressOpenLink(tester);
      expect(question, findsNothing);
      expect(find.text('unfinished'), findsNothing);
      expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);
    });

    final untouched = <String, _Open>{
      'rule form': (context, ref) => showRuleForm(context, groupId: 1),
      'group panel': showNewGroup,
      'ping address':
          (context, ref) => showPingAddressPanel(
            context,
            ref,
            stored: 'https://a.example.org/204',
          ),
      "hotspot's settings":
          (context, ref) =>
              showHotspotNetworkPanel(context, ref, state: _hotspot),
    };
    for (final MapEntry(key: name, value: open) in untouched.entries) {
      testWidgets('an untouched $name takes its place', (tester) async {
        await app.pump(tester, ShellMode.mobile);
        final shell = tester.element(find.byType(HomeShell));
        unawaited(open(shell, shell as WidgetRef));
        await pumpFrames(tester);

        await app.deliver(tester, _first);
        expect(linkQuestion, findsNothing);
        expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);
      });
    }

    testWidgets("a television's config waiting for Save leaves it", (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = FakeConfigReceiver();
        await app.pump(
          tester,
          ShellMode.television,
          overrides: [
            configReceiverOpenerProvider.overrideWithValue(receiver.opener),
            receivedConfigReaderProvider.overrideWithValue(readReceivedAtOnce),
          ],
        );
        unawaited(
          pushTvEditConfig(
            tester.element(find.byType(HomeShell)),
            savedServer(1, 'A'),
          ),
        );
        await pumpFrames(tester);
        receiver.latest.settle(Ok(receivedText(tvReceivedServer)));
        await pumpFrames(tester);
        final save = find.text(_t.common.save);
        expect(save, findsOneWidget);

        await app.deliver(tester, _first);
        expect(save, findsOneWidget);
        expect(find.text(_losesReceived), findsOneWidget);

        await pumpPastLinkHold(tester);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        await pumpFrames(tester);
        expect(save, findsNothing);
        expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);
        await pumpPastLinkHold(tester);
      });
    });

    testWidgets("a television's received config waiting for Add leaves it", (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = FakeConfigReceiver();
        await app.pump(
          tester,
          ShellMode.television,
          overrides: [
            configReceiverOpenerProvider.overrideWithValue(receiver.opener),
            receivedConfigReaderProvider.overrideWithValue(readReceivedAtOnce),
            configFilePickerProvider.overrideWithValue(
              FakeConfigFilePicker(const NothingPicked()),
            ),
          ],
        );
        final shell = tester.element(find.byType(HomeShell));
        unawaited(pushTvAddConfig(shell, shell as WidgetRef));
        await pumpFrames(tester);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        await pumpFrames(tester);
        receiver.latest.settle(Ok(receivedText(tvReceivedServer)));
        await pumpFrames(tester);
        expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);

        await app.deliver(tester, _first);
        expect(find.text(_losesReceived), findsOneWidget);
        await pumpPastLinkHold(tester);
      });
    });

    testWidgets("a television's open screen returns to it once done", (
      tester,
    ) async {
      await underAndroid(() async {
        await app.pump(tester, ShellMode.television);
        unawaited(
          pushTvScreen<void>(
            tester.element(find.byType(HomeShell)),
            (_) => const Text('a page'),
          ),
        );
        await pumpFrames(tester);

        await app.deliver(tester, _first);
        expect(find.text('a page'), findsNothing);
        await pressBack(tester);
        expect(openAddConfigOf(tester).flow, isNull);
        expect(find.text('a page'), findsOneWidget);
      });
    });
  });

  testWidgets('an import opened by a link takes no press meant for what was '
      'there', (tester) async {
    await app.pump(tester, ShellMode.mobile);
    app.source.controller.add(_routing);
    final name = find.byType(TextField);
    for (var frame = 0; frame < 200 && name.evaluate().isEmpty; frame++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    // The sheet stands, and the guard has not passed.
    await tester.pump(GlitchContainerMotion.sheetIn);
    await tester.pump(GlitchContainerMotion.sheetIn);
    expect(name.hitTestable(), findsNothing);

    await pumpPastLinkHold(tester);
    await pumpPastLinkHold(tester);
    expect(name.hitTestable(), findsOneWidget);
  });
}
