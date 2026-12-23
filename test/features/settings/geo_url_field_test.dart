// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/data/data_providers.dart' show vpnServiceProvider;
import 'package:glitch/data/db/tables.dart' show GeoTagKind;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/settings/application/geo_settings_controller.dart';
import 'package:glitch/features/settings/presentation/geo_settings_section.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/pump_screen.dart';

const _geoipUrl = 'https://cdn.example.com/geoip.dat';
const _geositeUrl = 'https://cdn.example.com/geosite.dat';

GeoSourceView _view(String url, {bool inherited = false}) => GeoSourceView(
  url: url,
  inherited: inherited,
  fetchedAt: null,
  bytes: null,
  refusedTooLarge: false,
);

/// Records the addresses the cards write instead of opening the store.
/// [refreshes] records a geo-file refresh that got past the kill switch.
class _RecordingGeoSettings extends GeoSettingsController {
  _RecordingGeoSettings(this.written, this.refreshes);

  final List<(GeoTagKind, String)> written;
  final List<GeoTagKind>? refreshes;

  @override
  Future<Result<void, KillSwitchHolding>> refresh(GeoTagKind kind) async {
    if (ref.read(windowsKillSwitchHoldsProvider)) {
      return const Err(KillSwitchHolding());
    }
    refreshes?.add(kind);
    return const Ok(null);
  }

  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async => GeoSettingsState(
    geoip: _view(geoipUrl ?? _geoipUrl, inherited: geoipUrl == null),
    geosite: _view(geositeUrl ?? _geositeUrl, inherited: geositeUrl == null),
  );

  @override
  Future<Result<void, RepositoryFailure>> setUrl(
    GeoTagKind kind,
    String value,
  ) async {
    written.add((kind, value));
    return const Ok(null);
  }
}

final _geoipEditor = find.descendant(
  of: find.byType(GlitchField).first,
  matching: find.byType(TextField),
);

void main() {
  setUpAll(loadAppFonts);

  Future<List<(GeoTagKind, String)>> pump(
    WidgetTester tester, {
    String? geoipUrl = _geoipUrl,
    List<GeoTagKind>? refreshes,
    bool killSwitchHolds = false,
    bool sessionUp = false,
  }) async {
    final written = <(GeoTagKind, String)>[];
    await pumpScreen(
      tester,
      HeldRoutingListener(
        child: Align(
          alignment: Alignment.topCenter,
          child: GeoSettingsSection(
            groupId: 1,
            geoipUrl: geoipUrl,
            geositeUrl: _geositeUrl,
            editable: true,
          ),
        ),
      ),
      mode: killSwitchHolds ? ShellMode.desktopSimple : ShellMode.mobile,
      overrides: [
        geoSettingsControllerProvider.overrideWith2(
          (_) => _RecordingGeoSettings(written, refreshes),
        ),
        vpnServiceProvider.overrideWithValue(
          FakeVpnService()
            ..emit(sessionUp ? VpnStatus.connected : VpnStatus.disconnected),
        ),
        if (killSwitchHolds) ...[
          windowsKillSwitchProvider.overrideWithValue(
            const WindowsKillSwitchState(on: true, reported: true),
          ),
          connectionPhaseProvider.overrideWithValue(
            ConnectionPhase.disconnected,
          ),
        ],
      ],
      // Riverpod reschedules the async controller's rebuild on a ticker, and
      // the focused field's caret blinks for ever.
      tickersEnabled: true,
      settle: false,
    );
    await pumpFrames(tester);
    return written;
  }

  testWidgets(
    'a held kill switch warns without refreshing a geo file',
    (tester) async {
      final refreshes = <GeoTagKind>[];
      await pump(tester, refreshes: refreshes, killSwitchHolds: true);
      final context = tester.element(find.byType(GeoSettingsSection));
      await tester.tap(find.byIcon(context.tokens.icons.refresh).first);
      await pumpFrames(tester);

      expect(refreshes, isEmpty);
      expect(
        find.text(context.t.settings.killSwitch.connectFirst),
        findsOneWidget,
      );
      final toast = tester.widget<GlitchToast>(find.byType(GlitchToast));
      expect(toast.type, GlitchToastType.warning);
      expect(toast.actionLabel, isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.windows}),
  );

  // A golden cannot see a write. Enter leaves the field and leaving commits, so
  // a commit of its own on Enter wrote the address twice.
  testWidgets('Enter writes the edited address once', (tester) async {
    final written = await pump(tester);

    await tester.tap(find.byType(GlitchField).first);
    await pumpFrames(tester);
    await tester.enterText(_geoipEditor, 'https://new.example/a.dat');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);

    expect(written, [(GeoTagKind.ip, 'https://new.example/a.dat')]);
  });

  testWidgets('an address written while a session is up says it waits for the '
      'next connection', (tester) async {
    await pump(tester, sessionUp: true);

    await tester.tap(find.byType(GlitchField).first);
    await pumpFrames(tester);
    await tester.enterText(_geoipEditor, 'https://new.example/a.dat');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);

    final context = tester.element(find.byType(GeoSettingsSection));
    expect(
      find.text(context.t.settings.routing.appliesOnNextConnection),
      findsOneWidget,
    );
  });

  testWidgets('leaving the field writes the edited address once', (
    tester,
  ) async {
    final written = await pump(tester);

    await tester.tap(find.byType(GlitchField).first);
    await pumpFrames(tester);
    await tester.enterText(_geoipEditor, 'https://new.example/a.dat');
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);

    expect(written, [(GeoTagKind.ip, 'https://new.example/a.dat')]);
  });

  testWidgets('an untouched address writes nothing', (tester) async {
    final written = await pump(tester);

    await tester.tap(find.byType(GlitchField).first);
    await pumpFrames(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);

    expect(written, isEmpty);
  });

  // B-0027: an address nobody set is the built-in one. The field stays empty
  // and shows it as its placeholder, so it does not read as a value somebody
  // chose, and leaving it alone writes nothing.
  testWidgets('the built-in address is a placeholder, not a value', (
    tester,
  ) async {
    final written = await pump(tester, geoipUrl: null);

    expect(tester.widget<TextField>(_geoipEditor).controller!.text, isEmpty);
    expect(find.text(_geoipUrl), findsOneWidget);

    await tester.tap(find.byType(GlitchField).first);
    await pumpFrames(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);
    expect(written, isEmpty);

    await tester.tap(find.byType(GlitchField).first);
    await pumpFrames(tester);
    await tester.enterText(_geoipEditor, 'https://new.example/a.dat');
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);
    expect(written, [(GeoTagKind.ip, 'https://new.example/a.dat')]);
  });

  testWidgets('clearing an address of one\'s own writes the empty value', (
    tester,
  ) async {
    final written = await pump(tester);

    await tester.tap(find.byType(GlitchField).first);
    await pumpFrames(tester);
    await tester.enterText(_geoipEditor, '');
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);

    expect(written, [(GeoTagKind.ip, '')]);
  });
}
