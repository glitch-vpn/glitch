// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/features/home/presentation/edit_config_panel.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/features/home/presentation/server_actions.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;
const _icons = AppIcons();

const _stored = '''
[Interface]
PrivateKey = FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0AAA=
Address = 10.8.0.2/32
[Peer]
PublicKey = FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0AAA=
Endpoint = 203.0.113.7:51820
AllowedIPs = 0.0.0.0/0
''';

const _moved = '''
[Interface]
PrivateKey = FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0AAA=
Address = 10.8.0.2/32
[Peer]
PublicKey = FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0AAA=
Endpoint = 203.0.113.8:51820
AllowedIPs = 0.0.0.0/0
''';

final _server = savedServer(7, 'Office').copyWith(rawLink: _stored);

class _RecordedReplace {
  Result<ReplaceServerConfigResult, RepositoryFailure> next = const Ok(
    ServerConfigUnreadable([]),
  );
  var calls = 0;
  String? text;
  int? serverId;

  /// Held open until the test completes it, so a close can land mid-write.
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
    record.text = text;
    record.serverId = serverId;
    await record.gate?.future;
    return record.next;
  }
}

/// The cursor of the config editor blinks for as long as it is focused, so a
/// settle would not return.
Future<void> _frames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

String _fieldText(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).controller.text;

GlitchButton _save(WidgetTester tester) => tester.widget<GlitchButton>(
  find.widgetWithText(GlitchButton, _labels.common.save),
);

Future<BuildContext> _open(
  WidgetTester tester, {
  required _RecordedReplace record,
  LiveConnection? live,
  FakeVpnService? vpn,
}) async {
  final host = await pumpPanelHost(
    tester,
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
      liveConnectionProvider.overrideWith((ref) => live),
      systemConsentsProvider.overrideWithValue(FakeSystemConsents()),
      systemPermissionReadsProvider.overrideWithValue(
        SystemPermissionReads(vpnConsent: () async => false),
      ),
    ],
  );
  unawaited(showEditConfig(host.context, _server));
  await _frames(tester);
  return host.context;
}

Future<void> _typeAndSave(WidgetTester tester) async {
  await tester.enterText(find.byType(EditableText), _moved);
  await tester.pump();
  await tester.tap(find.text(_labels.common.save));
  await _frames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Edit config stands after Rename, and only for an own server', (
    tester,
  ) async {
    final context = (await pumpPanelHost(tester)).context;
    final own = serverMenu(
      context,
      favourite: false,
      onToggleFavourite: () {},
      onCheckPing: () {},
      onRename: () {},
      onEditConfig: () {},
      onShare: () {},
      onSendToTv: () {},
      onDelete: () {},
    );
    final subscription = serverMenu(
      context,
      favourite: true,
      onToggleFavourite: () {},
      onCheckPing: () {},
    );

    expect(
      [for (final item in own) item.label],
      [
        _labels.serverSelection.serverMenu.addFavourite,
        _labels.serverSelection.serverMenu.checkPing,
        _labels.home.rename,
        _labels.serverSelection.serverMenu.editConfig,
        _labels.serverSelection.share,
        _labels.deviceLink.sendToTv,
        _labels.home.delete,
      ],
    );
    expect(
      [for (final item in subscription) item.label],
      [
        _labels.serverSelection.serverMenu.removeFavourite,
        _labels.serverSelection.serverMenu.checkPing,
      ],
    );
  });

  testWidgets('Save stays off until the text changes, and a refused save '
      'keeps the editor open', (tester) async {
    final record = _RecordedReplace();
    await _open(tester, record: record);

    expect(_fieldText(tester), _stored);
    expect(_save(tester).onPressed, isNull);

    await tester.enterText(find.byType(EditableText), _moved);
    await tester.pump();
    expect(_save(tester).onPressed, isNotNull);

    record.next = const Ok(ServerConfigUnreadable([]));
    await tester.tap(find.text(_labels.common.save));
    await _frames(tester);

    expect(find.text(_labels.addConfig.unsupportedFormat), findsOneWidget);
    expect(find.text(_labels.editConfig.title), findsOneWidget);
    expect(_save(tester).onPressed, isNotNull);
    expect(record.serverId, _server.id);
    expect(record.text, _moved);

    record.next = const Ok(ServerConfigSeveral(3));
    await tester.tap(find.text(_labels.common.save));
    await _frames(tester);
    expect(find.text(_labels.editConfig.severalServers(n: 3)), findsOneWidget);
    expect(find.text(_labels.addConfig.unsupportedFormat), findsNothing);

    await tester.enterText(find.byType(EditableText), '$_moved\n');
    await tester.pump();
    expect(find.text(_labels.editConfig.severalServers(n: 3)), findsNothing);

    record.next = const Ok(ServerConfigDuplicate());
    await tester.tap(find.text(_labels.common.save));
    await _frames(tester);
    expect(find.text(_labels.editConfig.duplicate), findsOneWidget);
  });

  // The toast's action must still work after the editor route is disposed.
  testWidgets('editing a connected server offers a working Reconnect', (
    tester,
  ) async {
    final record = _RecordedReplace()..next = Ok(ServerConfigReplaced(_server));
    await _open(tester, record: record);
    await _typeAndSave(tester);

    expect(find.text(_labels.editConfig.title), findsNothing);
    expect(
      find.text(_labels.settings.routing.appliesOnNextConnection),
      findsNothing,
    );

    await _open(
      tester,
      record: record,
      live: LiveSavedServer(provider: manualProvider, server: _server),
    );
    final editor = tester.element(find.text(_labels.editConfig.title));
    await _typeAndSave(tester);

    expect(editor.mounted, isFalse);
    expect(find.text(_labels.editConfig.title), findsNothing);
    expect(
      find.text(_labels.settings.routing.appliesOnNextConnection),
      findsOneWidget,
    );
    await tester.tap(find.text(_labels.settings.routing.reconnect));
    await pumpFrames(tester);
    expect(find.byType(VpnDisclosureScreen), findsOneWidget);
  });

  testWidgets('two edits of a connected server leave one notice', (
    tester,
  ) async {
    final record = _RecordedReplace()..next = Ok(ServerConfigReplaced(_server));
    final context = await _open(
      tester,
      record: record,
      live: LiveSavedServer(provider: manualProvider, server: _server),
    );
    await _typeAndSave(tester);
    if (!context.mounted) fail('the host is gone');
    unawaited(showEditConfig(context, _server));
    await _frames(tester);
    await _typeAndSave(tester);

    expect(record.calls, 2);
    expect(find.byType(GlitchToast), findsOneWidget);
    expect(find.byType(GlitchToastBehind), findsNothing);
  });

  testWidgets('a replaced server is measured again when its address moved', (
    tester,
  ) async {
    final vpn = FakeVpnService();
    final moved = _server.copyWith(
      host: '203.0.113.8',
      port: 51820,
      rawLink: _moved,
    );
    final record = _RecordedReplace()..next = Ok(ServerConfigReplaced(moved));
    await _open(tester, record: record, vpn: vpn);
    await _typeAndSave(tester);
    await tester.pump();

    expect(vpn.pingedLinks, [
      [_moved],
    ]);

    vpn.pingedLinks.clear();
    record.next = Ok(ServerConfigReplaced(_server.copyWith(rawLink: _moved)));
    await _open(tester, record: record, vpn: vpn);
    await _typeAndSave(tester);
    await tester.pump();
    await tester.pump();

    expect(vpn.pingedLinks, isEmpty);
  });

  testWidgets('a close while a save runs waits, and the outcome is shown', (
    tester,
  ) async {
    final gate = Completer<void>();
    final record =
        _RecordedReplace()
          ..gate = gate
          ..next = Ok(ServerConfigReplaced(_server));
    await _open(
      tester,
      record: record,
      live: LiveSavedServer(provider: manualProvider, server: _server),
    );
    await tester.enterText(find.byType(EditableText), _moved);
    await tester.pump();
    await tester.tap(find.text(_labels.common.save));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final editor = tester.element(find.text(_labels.editConfig.title));
    expect(ModalRoute.of(editor)?.isCurrent, isTrue);
    await Navigator.of(editor).maybePop();
    await tester.pump(const Duration(milliseconds: 300));

    expect(ModalRoute.of(editor)?.isCurrent, isTrue);
    expect(find.text(_labels.editConfig.discard.title), findsNothing);
    expect(record.calls, 1);

    gate.complete();
    await _frames(tester);

    expect(find.text(_labels.editConfig.title), findsNothing);
    expect(
      find.text(_labels.settings.routing.appliesOnNextConnection),
      findsOneWidget,
    );
    expect(find.text(_labels.settings.routing.reconnect), findsOneWidget);
  });

  testWidgets('a close while a failing save runs still reports it', (
    tester,
  ) async {
    final gate = Completer<void>();
    final record =
        _RecordedReplace()
          ..gate = gate
          ..next = Err(ServerMissing(_server.id));
    await _open(tester, record: record);
    await tester.enterText(find.byType(EditableText), _moved);
    await tester.pump();
    await tester.tap(find.text(_labels.common.save));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final editor = tester.element(find.text(_labels.editConfig.title));
    await Navigator.of(editor).maybePop();
    await tester.pump(const Duration(milliseconds: 300));

    expect(ModalRoute.of(editor)?.isCurrent, isTrue);
    expect(find.text(_labels.providerGroup.serverMissing), findsNothing);

    gate.complete();
    await _frames(tester);

    expect(find.text(_labels.providerGroup.serverMissing), findsOneWidget);
    expect(ModalRoute.of(editor)?.isCurrent, isTrue);
  });

  testWidgets('a repository failure is reported and the editor stays open', (
    tester,
  ) async {
    final record = _RecordedReplace()..next = Err(ServerMissing(_server.id));
    await _open(tester, record: record);
    await _typeAndSave(tester);

    expect(find.text(_labels.providerGroup.serverMissing), findsOneWidget);
    expect(find.text(_labels.editConfig.title), findsOneWidget);
    expect(find.text(_labels.addConfig.unsupportedFormat), findsNothing);
  });

  testWidgets('Paste replaces the text', (tester) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') {
        return <String, dynamic>{'text': _moved};
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await _open(tester, record: _RecordedReplace());
    await tester.tap(find.text(_labels.accessibility.paste));
    await _frames(tester);

    expect(_fieldText(tester), _moved);
    expect(_save(tester).onPressed, isNotNull);
  });

  testWidgets('closing with a change asks, and an unchanged editor closes', (
    tester,
  ) async {
    await _open(tester, record: _RecordedReplace());
    await Navigator.of(
      tester.element(find.text(_labels.editConfig.title)),
    ).maybePop();
    await _frames(tester);
    expect(find.text(_labels.editConfig.discard.title), findsNothing);
    expect(find.text(_labels.editConfig.title), findsNothing);

    await _open(tester, record: _RecordedReplace());
    await tester.enterText(find.byType(EditableText), _moved);
    await tester.pump();
    await Navigator.of(
      tester.element(find.text(_labels.editConfig.title)),
    ).maybePop();
    await _frames(tester);

    expect(find.text(_labels.editConfig.discard.title), findsOneWidget);
    expect(find.text(_labels.editConfig.discard.body), findsOneWidget);
    await tester.tap(find.text(_labels.common.cancel));
    await _frames(tester);
    expect(find.text(_labels.editConfig.title), findsOneWidget);

    await Navigator.of(
      tester.element(find.text(_labels.editConfig.title)),
    ).maybePop();
    await _frames(tester);
    await tester.tap(find.text(_labels.editConfig.discard.verb));
    await _frames(tester);
    expect(find.text(_labels.editConfig.title), findsNothing);
  });

  testWidgets('the picker opens the editor filled, and ← returns to the list', (
    tester,
  ) async {
    final server = savedServer(1, 'Own').copyWith(rawLink: _stored);
    await pumpHome(
      tester,
      root: const HomeScreen(),
      overrides: homeOverrides(
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: [server]),
        ],
      ),
    );
    await tester.tap(find.byType(SelectServerButton));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.serverSelection.myOwnServers));
    await pumpFrames(tester);
    await tester.longPress(find.text('Own'));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.serverSelection.serverMenu.editConfig));
    await pumpFrames(tester);

    expect(_fieldText(tester), _stored);
    expect(_save(tester).onPressed, isNull);

    await tester.tap(find.byIcon(_icons.back));
    await pumpFrames(tester);
    expect(find.text(_labels.editConfig.title), findsNothing);
    expect(find.text('Own'), findsOneWidget);

    await tester.longPress(find.text('Own'));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.serverSelection.serverMenu.editConfig));
    await pumpFrames(tester);
    await tester.enterText(find.byType(EditableText), _moved);
    await tester.pump();
    await tester.tap(find.byIcon(_icons.back));
    await pumpFrames(tester);

    expect(find.text(_labels.editConfig.discard.title), findsOneWidget);
    await tester.tap(find.text(_labels.common.cancel));
    await pumpFrames(tester);
    expect(find.text(_labels.editConfig.title), findsOneWidget);

    await tester.tap(find.byIcon(_icons.back));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.editConfig.discard.verb));
    await pumpFrames(tester);
    expect(find.text(_labels.editConfig.title), findsNothing);
    expect(find.text('Own'), findsOneWidget);
  });
}
