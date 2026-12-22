// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_qr_code.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/features/home/application/config_receiver.dart';
import 'package:glitch/features/home/presentation/permission_flow.dart';
import 'package:glitch/features/home/presentation/send_to_tv_step.dart';
import 'package:glitch/features/home/presentation/tv/tv_edit_config.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/fake_listening_link.dart';
import '../../../support/fake_system_consents.dart';
import '../../../support/fake_vpn_service.dart';
import '../../../support/fixtures.dart';
import '../../../support/home_harness.dart';
import '../../../support/pump_screen.dart';
import '../../../support/results.dart';
import '../../../support/tv_add_harness.dart';
import '../../../support/tv_harness.dart';

// TV162 to TV164: Edit config on an own server waits for a config from another
// device, confirms one server without its text, and a text that cannot replace
// the server opens a new code with the editor's line.

final _t = AppLocale.en.translations;

const _threeServers = '''
vless://11111111-2222-3333-4444-555555555555@de1.example.net:443?type=tcp#Frankfurt%201
vless://11111111-2222-3333-4444-555555555555@de2.example.net:443?type=xhttp#Frankfurt%202
trojan://example-trojan@nl.example.net:443?type=ws#Amsterdam
''';

final _replacement = tvReceivedAmneziaConfig.replaceAll(
  '198.51.100.24:51820',
  '203.0.113.42:51820',
);

final _server = savedServer(
  7,
  'Office',
).copyWith(host: '198.51.100.20', port: 51820);

class _RecordedReplace {
  Result<ReplaceServerConfigResult, RepositoryFailure> next = Ok(
    ServerConfigReplaced(_server),
  );
  var calls = 0;
  int? serverId;
  String? text;
  String? wireguardConfigName;

  /// Held open until the test completes it, so Back can land mid-write.
  Completer<void>? gate;
}

class _ScriptedConfigs extends ConfigRepository {
  _ScriptedConfigs(super.db, super.active, this.record);

  final _RecordedReplace record;

  @override
  Future<Result<ReplaceServerConfigResult, RepositoryFailure>>
  replaceServerConfig(
    int serverId,
    String text, {
    String? wireguardConfigName,
  }) async {
    record.calls += 1;
    record.serverId = serverId;
    record.text = text;
    record.wireguardConfigName = wireguardConfigName;
    await record.gate?.future;
    return record.next;
  }
}

class _Opener extends StatelessWidget {
  const _Opener();

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => pushTvEditConfig(context, _server),
    child: const Text('open edit'),
  );
}

String? _focusedButton() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<GlitchButton>()
        ?.label;

Future<FakeConfigReceiver> _open(
  WidgetTester tester, {
  required _RecordedReplace record,
  LiveConnection? live,
  FakeVpnService? vpn,
}) async {
  final receiver = FakeConfigReceiver();
  await pumpScreen(
    tester,
    const _Opener(),
    mode: ShellMode.television,
    overrides: [
      ...homeOverrides(
        vpn: vpn ?? FakeVpnService(),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: [_server]),
        ],
      ),
      configRepositoryProvider.overrideWith(
        (ref) => _ScriptedConfigs(
          ref.watch(appDatabaseProvider),
          ref.watch(carriedServersProvider),
          record,
        ),
      ),
      configReceiverOpenerProvider.overrideWithValue(receiver.opener),
      receivedConfigReaderProvider.overrideWithValue(readReceivedAtOnce),
      if (live != null) liveConnectionProvider.overrideWith((ref) => live),
      systemConsentsProvider.overrideWithValue(FakeSystemConsents()),
      systemPermissionReadsProvider.overrideWithValue(
        SystemPermissionReads(vpnConsent: () async => false),
      ),
    ],
  );
  await tester.tap(find.text('open edit'));
  await pumpFrames(tester);
  return receiver;
}

Future<void> _send(
  WidgetTester tester,
  FakeConfigReceiver receiver,
  String text,
) async {
  receiver.latest.settle(Ok(receivedText(text)));
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Edit config in the menu opens the code for that server', (
    tester,
  ) async {
    await underAndroid(() async {
      final receiver = FakeConfigReceiver();
      await pumpTvOwnServers(
        tester,
        overrides: [
          configReceiverOpenerProvider.overrideWithValue(receiver.opener),
        ],
      );
      await focusOwnRow(tester, 2);
      await holdOk(tester);
      await releaseOk(tester);
      await chooseInMenu(tester, _t.serverSelection.serverMenu.editConfig);
      await pumpFrames(tester);

      expect(find.text(_t.editConfig.title), findsOneWidget);
      expect(find.text('Office'), findsWidgets);
      expect(find.text(_t.deviceLink.chooseSendToTv), findsOneWidget);
      expect(find.text(_t.deviceLink.sameNetwork), findsOneWidget);
      expect(find.byType(GlitchQrCode), findsOneWidget);
      expect(focusedSpot(), tvScreenBackLabel);
      expect(receiver.opened, hasLength(1));

      await pressBack(tester);

      expect(receiver.latest.closed, isTrue);
      expect(find.text(_t.editConfig.title), findsNothing);
      expect(focusedSpot(), ownRowSpot(2));
    });
  });

  testWidgets('a config of several servers stays on the code with the line', (
    tester,
  ) async {
    await underAndroid(() async {
      final record = _RecordedReplace();
      final receiver = await _open(tester, record: record);

      await _send(tester, receiver, _threeServers);

      expect(find.text(_t.editConfig.severalServers(n: 3)), findsOneWidget);
      expect(find.byType(GlitchQrCode), findsOneWidget);
      expect(find.text(_t.common.save), findsNothing);
      expect(focusedSpot(), tvScreenBackLabel);
      expect(receiver.opened, hasLength(2));
      expect(receiver.opened.first.closed, isTrue);
      expect(receiver.opened.last.code, 'P3R9TV');
      expect(record.calls, 0);
    });
  });

  testWidgets('a text that cannot be read stays on the code', (tester) async {
    await underAndroid(() async {
      final record = _RecordedReplace();
      final receiver = await _open(tester, record: record);

      await _send(tester, receiver, 'not a config');

      expect(find.text(_t.addConfig.unsupportedFormat), findsOneWidget);
      expect(find.byType(GlitchQrCode), findsOneWidget);
      expect(record.calls, 0);
    });
  });

  testWidgets('one server is confirmed under the user\'s name, without '
      'its text, and Save holds the ring', (tester) async {
    await underAndroid(() async {
      final record = _RecordedReplace();
      final receiver = await _open(tester, record: record);

      await _send(tester, receiver, _replacement);

      expect(find.text('Office'), findsOneWidget);
      expect(find.text('Home router'), findsNothing);
      expect(
        find.textContaining('203.0.113.42:51820', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('198.51.100.20:51820', findRichText: true),
        findsNothing,
      );
      expect(
        find.textContaining(tvReceivedPrivateKey, findRichText: true),
        findsNothing,
      );
      expect(
        find.textContaining(tvReceivedPresharedKey, findRichText: true),
        findsNothing,
      );
      expect(find.byType(EditableText), findsNothing);
      expect(focusedSpot(), _t.common.save);
      expect(record.calls, 0);

      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
      expect(focusedSpot(), tvScreenBackLabel);
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
      expect(focusedSpot(), _t.common.save);
      await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(focusedSpot(), _t.linkConfirm.section.server);
    });
  });

  testWidgets('Back from the confirmation asks, and Cancel leaves it open', (
    tester,
  ) async {
    await underAndroid(() async {
      final record = _RecordedReplace();
      final receiver = await _open(tester, record: record);
      await _send(tester, receiver, tvReceivedServer);

      await pressBack(tester);

      expect(find.text(_t.editConfig.discard.title), findsOneWidget);
      expect(_focusedButton(), _t.common.cancel);

      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await pumpFrames(tester, frames: 12);

      expect(find.text(_t.editConfig.discard.title), findsNothing);
      expect(find.text(_t.common.save), findsOneWidget);
      expect(record.calls, 0);
    });
  });

  testWidgets('Discard returns without replacing the server', (tester) async {
    await underAndroid(() async {
      final record = _RecordedReplace();
      final receiver = await _open(tester, record: record);
      await _send(tester, receiver, tvReceivedServer);
      await pressBack(tester);

      await pressKeys(tester, [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.select,
      ]);
      await pumpFrames(tester, frames: 12);

      expect(find.text(_t.editConfig.title), findsNothing);
      expect(find.text(_t.editConfig.discard.title), findsNothing);
      expect(record.calls, 0);
      expect(receiver.latest.closed, isTrue);
    });
  });

  testWidgets('Save replaces the server and passes the file the add path '
      'would store', (tester) async {
    await underAndroid(() async {
      final record = _RecordedReplace();
      final receiver = await _open(tester, record: record);
      final payload = valueOf(
        await serverSendChoice(tvReceivedFileServer).read(),
      );
      await _send(tester, receiver, payload);

      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await pumpFrames(tester);

      expect(record.calls, 1);
      expect(record.serverId, _server.id);
      expect(record.text, tvReceivedAmneziaConfig);
      expect(record.wireguardConfigName, 'Home router');
      expect(find.text(_t.editConfig.title), findsNothing);
      expect(
        find.text(_t.settings.routing.appliesOnNextConnection),
        findsNothing,
      );
    });
  });

  // The toast's action must still work after the editor route is disposed.
  testWidgets('editing a connected server focuses a working Reconnect', (
    tester,
  ) async {
    await underAndroid(() async {
      final record = _RecordedReplace();
      final receiver = await _open(
        tester,
        record: record,
        live: LiveSavedServer(provider: manualProvider, server: _server),
      );
      await _send(tester, receiver, tvReceivedServer);

      final editor = tester.element(find.text(_t.editConfig.title));
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await pumpFrames(tester);

      expect(editor.mounted, isFalse);
      expect(
        find.text(_t.settings.routing.appliesOnNextConnection),
        findsOneWidget,
      );
      expect(find.text(_t.settings.routing.reconnect), findsOneWidget);
      expect(focusedSpot(), 'toast action');

      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await pumpFrames(tester);
      expect(find.byType(VpnDisclosureScreen), findsOneWidget);
    });
  });

  testWidgets('a replaced server is measured again when its port moved', (
    tester,
  ) async {
    await underAndroid(() async {
      final vpn = FakeVpnService();
      const movedLink = 'vless://moved-port';
      final moved = _server.copyWith(port: 443, rawLink: movedLink);
      final record = _RecordedReplace()..next = Ok(ServerConfigReplaced(moved));
      final receiver = await _open(tester, record: record, vpn: vpn);
      await _send(tester, receiver, tvReceivedServer);

      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await pumpFrames(tester);

      expect(vpn.pingedLinks, [
        [movedLink],
      ]);

      vpn.pingedLinks.clear();
      record.next = Ok(ServerConfigReplaced(_server));
      final again = await _open(tester, record: record, vpn: vpn);
      await _send(tester, again, tvReceivedServer);
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await pumpFrames(tester);

      expect(vpn.pingedLinks, isEmpty);
    });
  });

  testWidgets('a duplicate returns to the code with its line', (tester) async {
    await underAndroid(() async {
      final record =
          _RecordedReplace()..next = const Ok(ServerConfigDuplicate());
      final receiver = await _open(tester, record: record);
      await _send(tester, receiver, tvReceivedServer);

      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await pumpFrames(tester);

      expect(find.text(_t.editConfig.duplicate), findsOneWidget);
      expect(find.byType(GlitchQrCode), findsOneWidget);
      expect(find.text(_t.common.save), findsNothing);
      expect(focusedSpot(), tvScreenBackLabel);
      expect(record.calls, 1);
      expect(record.text, tvReceivedServer);
      expect(record.wireguardConfigName, isNull);
      expect(receiver.opened, hasLength(2));
    });
  });

  testWidgets('Back while a save runs waits, and the outcome is shown', (
    tester,
  ) async {
    await underAndroid(() async {
      final gate = Completer<void>();
      final record =
          _RecordedReplace()
            ..gate = gate
            ..next = Ok(ServerConfigReplaced(_server));
      final receiver = await _open(
        tester,
        record: record,
        live: LiveSavedServer(provider: manualProvider, server: _server),
      );
      await _send(tester, receiver, tvReceivedServer);
      await pressKeys(tester, [LogicalKeyboardKey.select]);

      await pressBack(tester);

      expect(find.text(_t.editConfig.title), findsOneWidget);
      expect(find.text(_t.editConfig.discard.title), findsNothing);
      expect(find.text(_t.common.save), findsOneWidget);
      expect(record.calls, 1);

      gate.complete();
      await pumpFrames(tester);

      expect(find.text(_t.editConfig.title), findsNothing);
      expect(
        find.text(_t.settings.routing.appliesOnNextConnection),
        findsOneWidget,
      );
      expect(find.text(_t.settings.routing.reconnect), findsOneWidget);
    });
  });

  testWidgets('a repository failure is reported and the confirmation stays', (
    tester,
  ) async {
    await underAndroid(() async {
      final record = _RecordedReplace()..next = Err(ServerMissing(_server.id));
      final receiver = await _open(tester, record: record);
      await _send(tester, receiver, tvReceivedServer);

      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await pumpFrames(tester);

      expect(find.text(_t.providerGroup.serverMissing), findsOneWidget);
      expect(find.text(_t.common.save), findsOneWidget);
      expect(find.text(_t.addConfig.unsupportedFormat), findsNothing);
    });
  });
}
