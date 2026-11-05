// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/data/db/tables.dart' show GeoTagKind;
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';
import 'package:glitch_vpn/features/settings/presentation/geo_settings_section.dart';

import '../../support/pump_screen.dart';

const _geoipUrl = 'https://cdn.example.com/geoip.dat';
const _geositeUrl = 'https://cdn.example.com/geosite.dat';

GeoSourceView _view(String url, {bool builtIn = false}) => GeoSourceView(
  url: url,
  builtIn: builtIn,
  fetchedAt: null,
  bytes: null,
  refusedTooLarge: false,
  download: null,
);

/// Records the addresses the cards write instead of opening the store.
class _RecordingGeoSettings extends GeoSettingsController {
  _RecordingGeoSettings(this.written);

  final List<(GeoTagKind, String)> written;

  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async => GeoSettingsState(
    geoip: _view(geoipUrl ?? _geoipUrl, builtIn: geoipUrl == null),
    geosite: _view(geositeUrl ?? _geositeUrl, builtIn: geositeUrl == null),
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
  }) async {
    final written = <(GeoTagKind, String)>[];
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: GeoSettingsSection(
          groupId: 1,
          geoipUrl: geoipUrl,
          geositeUrl: _geositeUrl,
          editable: true,
        ),
      ),
      overrides: [
        geoSettingsControllerProvider.overrideWith2(
          (_) => _RecordingGeoSettings(written),
        ),
      ],
      // Riverpod reschedules the async controller's rebuild on a ticker, and
      // the focused field's caret blinks for ever.
      tickersEnabled: true,
      settle: false,
    );
    await pumpFrames(tester);
    return written;
  }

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
