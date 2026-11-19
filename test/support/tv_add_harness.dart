// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/utils/picked_text_file.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/application/config_file_picker.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/application/pasted_link_reader.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_add_config.dart';

import 'fake_vpn_service.dart';
import 'home_harness.dart';
import 'pump_screen.dart';
import 'subscription_details_fixture.dart';
import 'tv_harness.dart';

/// A made-up subscription address.
const tvAddedLink =
    'https://sub.example.net/api/v1/client/subscribe?token=ab12';

/// A made-up single server.
const tvAddedServer =
    'vless://11111111-2222-3333-4444-555555555555@a.example.net:443#Alpha';

const tvAddOpener = Key('tv add opener');

/// A home controller that records the blobs it is asked to store, and holds a
/// subscription's first fetch until a test completes [firstFetch].
class RecordingAddController extends HomeController {
  static final stored = <String>[];
  static var firstFetch = Completer<Result<FirstFetch, RepositoryFailure>>();

  @override
  Future<Result<FirstFetch, RepositoryFailure>> addSubscription(
    String url, {
    void Function(int providerId)? onCreated,
    bool Function()? cancelled,
  }) {
    onCreated?.call(7);
    return firstFetch.future;
  }

  @override
  Future<Result<void, RepositoryFailure>> deleteProvider(
    int providerId,
  ) async => const Ok(null);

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

/// Hands back the file a test names, as the system's dialog does.
class FakeConfigFilePicker implements ConfigFilePicker {
  FakeConfigFilePicker(this.picked, {this.available = true});

  final PickedTextFile picked;
  final bool available;

  @override
  Future<PickedTextFile> pick() async => picked;

  @override
  Future<bool> canPick() async => available;
}

/// Reads text as the flow's own reader does, without the worker isolate that a
/// test's clock never completes.
Future<ImportedLink> readLinkAtOnce(String text) async =>
    classifyPastedLink(text);

/// The profiles the routing import was handed.
final routingProfilesHandedOn = <String>[];

/// The television's page that opens the add flow, at 960x540: a button stands
/// where the shelf's add tile does.
Future<void> pumpTvAdd(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  PickedTextFile picked = const NothingPicked(),
  bool canPickFile = true,
}) async {
  RecordingAddController.stored.clear();
  RecordingAddController.firstFetch = Completer();
  routingProfilesHandedOn.clear();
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
      detailsOverride(spellboxDetails(providerId: 7)),
      homeControllerProvider.overrideWith(RecordingAddController.new),
      configFilePickerProvider.overrideWithValue(
        FakeConfigFilePicker(picked, available: canPickFile),
      ),
      pastedLinkReaderProvider.overrideWithValue(readLinkAtOnce),
      routingLinkHandlerProvider.overrideWithValue(
        RoutingLinkHandler()
          ..open = (json) async => routingProfilesHandedOn.add(json),
      ),
    ],
  );
  await tester.tap(find.byKey(tvAddOpener));
  await pumpFrames(tester);
}

/// TV18 to TV20: the D-pad down to Type a link, and OK.
Future<void> openTypeLink(WidgetTester tester) => pressKeys(tester, [
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.select,
]);

/// Enters [link] in TV20's field.
Future<void> enterLink(WidgetTester tester, String link) async {
  await tester.enterText(find.byType(EditableText), link);
  await pumpFrames(tester);
}

/// Done on the system keyboard.
Future<void> pressKeyboardDone(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await pumpFrames(tester);
}
