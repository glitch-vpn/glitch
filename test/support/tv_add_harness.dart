// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/features/home/application/config_file_picker.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_add_config.dart';

import 'fake_vpn_service.dart';
import 'home_harness.dart';
import 'pump_screen.dart';
import 'tv_harness.dart';

/// A made-up subscription address.
const tvAddedLink =
    'https://sub.example.net/api/v1/client/subscribe?token=ab12';

/// A made-up single server.
const tvAddedServer =
    'vless://11111111-2222-3333-4444-555555555555@a.example.net:443#Alpha';

const tvAddOpener = Key('tv add opener');

/// A home controller that records the blobs it is asked to store.
class RecordingAddController extends HomeController {
  static final stored = <String>[];

  @override
  HomeState build() => const HomeState();

  @override
  Future<AddConfigOutcome> addConfigs(String blob) async {
    stored.add(blob);
    return const AddConfigOutcome(
      added: 1,
      duplicates: 0,
      rejected: [],
      unstored: [],
    );
  }
}

/// Hands back the text a test names, or nothing, as the system's dialog does.
class FakeConfigFilePicker implements ConfigFilePicker {
  FakeConfigFilePicker(this.text);

  final String? text;

  @override
  Future<String?> pick() async => text;
}

/// The television's page that opens the add flow, at 960x540: a button stands
/// where the shelf's add tile does.
Future<void> pumpTvAdd(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  String? pickedFile,
}) async {
  RecordingAddController.stored.clear();
  await pumpHome(
    tester,
    root: Consumer(
      builder:
          (context, ref, _) => Scaffold(
            body: Center(
              child: TextButton(
                key: tvAddOpener,
                onPressed: () => pushTvAddConfig(context, ref),
                child: const Text('open'),
              ),
            ),
          ),
    ),
    mode: ShellMode.television,
    variant: variant,
    overrides: [
      ...homeOverrides(vpn: FakeVpnService()),
      homeControllerProvider.overrideWith(RecordingAddController.new),
      configFilePickerProvider.overrideWithValue(
        FakeConfigFilePicker(pickedFile),
      ),
    ],
  );
  await tester.tap(find.byKey(tvAddOpener));
  await pumpFrames(tester);
}

/// The flow reads text on a worker isolate, which the test clock never
/// completes: give the real clock a moment, then draw what it found.
Future<void> letLinkRead(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  await pumpFrames(tester);
}

/// TV18 to TV20: the D-pad down to Type a link, and OK.
Future<void> openTypeLink(WidgetTester tester) => pressKeys(tester, [
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.select,
]);

/// Enters [link] in TV20's field and lets the flow read it.
Future<void> enterLink(WidgetTester tester, String link) async {
  await tester.enterText(find.byType(EditableText), link);
  await letLinkRead(tester);
}

/// Done on the system keyboard.
Future<void> pressKeyboardDone(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await pumpFrames(tester);
}
