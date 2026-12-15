// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/features/home/presentation/edit_config_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';

// K7's editor for an own server. The page behind a phone or desktop container
// is the shell, as the share goldens draw their container. The keys are made up.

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

const _bare = '203.0.113.7:51820';

const _several = '''
vless://00000000-0000-4000-8000-000000000001@a.example:443#One
vless://00000000-0000-4000-8000-000000000002@b.example:443#Two
vless://00000000-0000-4000-8000-000000000003@c.example:443#Three
''';

const _duplicate =
    'vless://00000000-0000-4000-8000-000000000004@d.example:443#Other';

final _labels = AppLocale.en.translations;
const _icons = AppIcons();

final _server = savedServer(7, 'Office').copyWith(rawLink: _stored);

class _RecordedReplace {
  Result<ReplaceServerConfigResult, RepositoryFailure> next = const Ok(
    ServerConfigUnreadable([]),
  );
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
  }) async => record.next;
}

Future<void> _still(WidgetTester tester) async {
  await precacheVisibleImages(tester, settle: false);
  await tester.pump(const Duration(milliseconds: 300));
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 100));
  await finishPendingPaints(tester);
}

Future<void> _picture(
  WidgetTester tester,
  String name,
  String shell,
  String variant,
) async {
  await _still(tester);
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/edit_config_${name}_${shell}_$variant.png'),
  );
}

Future<void> _show(
  WidgetTester tester, {
  required ShellMode mode,
  required ThemeVariant variant,
  required _RecordedReplace record,
  LiveConnection? live,
  bool back = false,
}) async {
  final host = await pumpPanelHost(
    tester,
    mode: mode,
    variant: variant,
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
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
      if (live != null) liveConnectionProvider.overrideWith((ref) => live),
    ],
  );
  if (back) {
    final session = EditConfigSession(_server);
    unawaited(
      showGlitchPanel<void>(
        host.context,
        mode: mode,
        rebuildOn: session,
        onGone: session.dispose,
        builder:
            (context) =>
                editConfigPanelContent(context, session, onBack: () {}),
      ),
    );
  } else {
    unawaited(showEditConfig(host.context, _server));
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Finder get _configField => find.byWidgetPredicate(
  (widget) =>
      widget is EditableText && widget.controller.text.contains('[Interface]'),
);

/// The server's line in the list. The same name also stands in the head when
/// that server is the choice, in the display face.
Finder _serverLine(String name) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      widget.data == name &&
      widget.style?.fontFamily == 'Fira Sans',
);

Future<void> _replaceField(WidgetTester tester, String text) async {
  await tester.enterText(_configField, text);
  await tester.pump();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text(_labels.common.save));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['de']);
  });

  for (final variant in goldenVariants.entries) {
    // Frame SM47 goldens/edit_config_opened_mobile
    testWidgets('opened mobile ${variant.key}', (tester) async {
      await _show(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
        record: _RecordedReplace(),
        back: true,
      );
      await _picture(tester, 'opened', 'mobile', variant.key);
    });

    // Frame SM48 goldens/edit_config_edited_mobile
    // Frame SS33 goldens/edit_config_edited_simple
    // Frame SP26 goldens/edit_config_edited_advanced
    for (final shell in goldenShells.entries) {
      testWidgets('edited ${shell.key} ${variant.key}', (tester) async {
        await _show(
          tester,
          mode: shell.value,
          variant: variant.value,
          record: _RecordedReplace(),
          back: shell.value != ShellMode.desktopAdvanced,
        );
        await _replaceField(tester, _moved);
        await _picture(tester, 'edited', shell.key, variant.key);
      });
    }

    // Frame SM49 goldens/edit_config_unreadable_mobile
    // Frame SS34 goldens/edit_config_unreadable_simple
    for (final shell
        in {
          'mobile': ShellMode.mobile,
          'simple': ShellMode.desktopSimple,
        }.entries) {
      testWidgets('unreadable ${shell.key} ${variant.key}', (tester) async {
        await _show(
          tester,
          mode: shell.value,
          variant: variant.value,
          record: _RecordedReplace(),
          back: true,
        );
        await _replaceField(tester, _bare);
        await _save(tester);
        await _picture(tester, 'unreadable', shell.key, variant.key);
      });
    }

    // Frame SM50 goldens/edit_config_several_mobile
    testWidgets('several mobile ${variant.key}', (tester) async {
      await _show(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
        record: _RecordedReplace()..next = const Ok(ServerConfigSeveral(3)),
        back: true,
      );
      await _replaceField(tester, _several);
      await _save(tester);
      await _picture(tester, 'several', 'mobile', variant.key);
    });

    // Frame SM51 goldens/edit_config_duplicate_mobile
    testWidgets('duplicate mobile ${variant.key}', (tester) async {
      await _show(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
        record: _RecordedReplace()..next = const Ok(ServerConfigDuplicate()),
        back: true,
      );
      await _replaceField(tester, _duplicate);
      await _save(tester);
      await _picture(tester, 'duplicate', 'mobile', variant.key);
    });

    // Frame SM52 goldens/edit_config_reconnect_mobile
    // Frame SS35 goldens/edit_config_reconnect_simple
    // Frame SP27 goldens/edit_config_reconnect_advanced
    for (final shell in goldenShells.entries) {
      testWidgets('reconnect ${shell.key} ${variant.key}', (tester) async {
        await _show(
          tester,
          mode: shell.value,
          variant: variant.value,
          record: _RecordedReplace()..next = Ok(ServerConfigReplaced(_server)),
          live: LiveSavedServer(provider: manualProvider, server: _server),
          back: shell.value != ShellMode.desktopAdvanced,
        );
        await _replaceField(tester, _moved);
        await _save(tester);
        await _picture(tester, 'reconnect', shell.key, variant.key);
      });
    }

    // Frame SM53 goldens/edit_config_discard_mobile
    testWidgets('discard mobile ${variant.key}', (tester) async {
      await _show(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
        record: _RecordedReplace(),
        back: true,
      );
      await _replaceField(tester, _moved);
      await tester.tap(find.byIcon(_icons.back));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _picture(tester, 'discard', 'mobile', variant.key);
    });

    // Frame TB34 goldens/edit_config_options_tablet
    testWidgets('options tablet ${variant.key}', (tester) async {
      final server = savedServer(
        3,
        'Proxy at work',
        countryCode: 'de',
        protocol: ServerProtocol.amneziaWg,
      ).copyWith(rawLink: _stored);
      await pumpTabletHome(
        tester,
        variant: variant.value,
        selection: SelectedServer(server.id),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: [server]),
        ],
      );
      await longPress(tester, _serverLine('Proxy at work'));
      await _picture(tester, 'options', 'tablet', variant.key);
    });

    // Frame TB35 goldens/edit_config_edited_tablet
    testWidgets('edited tablet ${variant.key}', (tester) async {
      final server = savedServer(
        3,
        'Proxy at work',
        countryCode: 'de',
        protocol: ServerProtocol.amneziaWg,
      ).copyWith(rawLink: _stored);
      await pumpTabletHome(
        tester,
        variant: variant.value,
        selection: SelectedServer(server.id),
        groups: [
          ProviderWithServers(provider: manualProvider, servers: [server]),
        ],
      );
      unawaited(
        showEditConfig(tester.element(_serverLine('Proxy at work')), server),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _replaceField(tester, _moved);
      await _picture(tester, 'edited', 'tablet', variant.key);
    });
  }
}
