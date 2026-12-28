// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_container_motion.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/data/db/app_database.dart' show SavedServer;
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/features/home/application/config_file_picker.dart';
import 'package:glitch/features/home/application/config_receiver.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/pasted_link_reader.dart';
import 'package:glitch/features/home/application/subscription_details.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/home/presentation/tv/tv_add_config.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'fake_listening_link.dart';
import 'no_servers_store.dart';
import 'fake_vpn_service.dart';
import 'fixtures.dart';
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

const tvReceivedServer =
    'vless://11111111-2222-3333-4444-555555555555@203.0.113.40:443'
    '?type=tcp&security=tls&sni=office.example.net#Office%20Frankfurt';

/// The seven servers in TV155 and TV156, with made-up credentials.
const tvReceivedServers = '''
vless://11111111-2222-3333-4444-555555555555@de1.example.net:443?type=tcp#Frankfurt%201
vless://11111111-2222-3333-4444-555555555555@de2.example.net:443?type=xhttp#Frankfurt%202
trojan://example-trojan@nl.example.net:443?type=ws#Amsterdam
socks://example-user:example-proxy-password@192.168.1.20:1080#Home%20proxy
hysteria2://example-hysteria@fi.example.net:8443#Helsinki
vmess://11111111-2222-3333-4444-555555555555@pl.example.net:443?type=grpc#Warsaw
ss://YWVzLTEyOC1nY206ZXhhbXBsZS1zcw@198.51.100.7:8388#Tokyo
''';

const tvReceivedPrivateKey = 'BwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwc=';
const tvReceivedPresharedKey = 'CQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQk=';
const tvReceivedAmneziaConfig = '''
[Interface]
PrivateKey = $tvReceivedPrivateKey
Address = 10.8.0.2/32
Jc = 4
Jmin = 40
Jmax = 70

[Peer]
PublicKey = CAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg=
PresharedKey = $tvReceivedPresharedKey
Endpoint = 198.51.100.24:51820
AllowedIPs = 0.0.0.0/0
''';

final SavedServer tvReceivedFileServer = savedServer(1, 'Home router').copyWith(
  protocol: ServerProtocol.amneziaWg,
  rawLink: tvReceivedAmneziaConfig,
  host: '198.51.100.24',
  port: 51820,
);

const tvAddOpener = Key('tv add opener');

/// A home controller that records the blobs it is asked to store, and holds a
/// subscription's first fetch until a test completes [firstFetch].
class RecordingAddController extends HomeController {
  RecordingAddController([this.selection]);

  /// The choice already in force.
  final ServerSelection? selection;

  static final stored = <String>[];
  static final storedWireguardNames = <String>[];
  static final subscribed = <String>[];
  static final deleted = <int>[];
  static var firstFetch = Completer<Result<FirstFetch, RepositoryFailure>>();

  static const _addedOne = AddConfigOutcome(
    added: 1,
    duplicates: 0,
    rejected: [],
    unstored: [],
  );

  /// What `addConfigs` returns.
  static var addConfigsOutcome = _addedOne;

  @override
  Future<Result<FirstFetch, RepositoryFailure>> addSubscription(
    String url, {
    void Function(int providerId)? onCreated,
    bool Function()? cancelled,
    FetchLeave? letThrough,
  }) {
    subscribed.add(url);
    onCreated?.call(7);
    return firstFetch.future;
  }

  @override
  Future<Result<void, RepositoryFailure>> deleteProvider(int providerId) async {
    deleted.add(providerId);
    return const Ok(null);
  }

  @override
  HomeState build() => HomeState(selection: selection);

  @override
  Future<AddConfigOutcome> addConfigs(
    String blob, {
    String? wireguardConfigName,
  }) async {
    stored.add(blob);
    if (wireguardConfigName != null) {
      storedWireguardNames.add(wireguardConfigName);
    }
    return addConfigsOutcome;
  }
}

/// Lands the first fetch of the subscription [RecordingAddController] holds:
/// step 4 draws, with the id the harness's details are made for.
void landFirstFetch({
  AddedSubscription added = const AddedSubscription(
    providerId: 7,
    name: 'Example',
    serverCount: 3,
  ),
}) => RecordingAddController.firstFetch.complete(Ok(FirstFetchLanded(added)));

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
Future<ImportedLink> readLinkAtOnce(String text) async => pastedLinkFrom(text);

Future<IncomingLink> readReceivedAtOnce(String text) async =>
    receivedConfigFrom(text);

/// The profiles the routing import was handed.
final routingProfilesHandedOn = <String>[];

/// The television's page that opens the add flow, at 960x540: a button stands
/// where the shelf's add tile does. With [lateDetails], the added subscription's
/// details are not there until the test sets its value, as a store's stream
/// delivers them after the step is drawn. With [incoming], the button opens
/// the confirmation of a link from outside, as the router does, and the input
/// hold has passed once this returns.
Future<void> pumpTvAdd(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  PickedTextFile picked = const NothingPicked(),
  bool canPickFile = true,
  FakeConfigReceiver? receiver,
  ReceivedConfigReader readReceived = readReceivedAtOnce,
  ValueNotifier<SubscriptionDetails?>? lateDetails,
  IncomingImport? incoming,
  AppLocale locale = AppLocale.en,

  /// The subscription as its tries leave it, where a test follows them.
  NoServersStore? store,
}) async {
  RecordingAddController.stored.clear();
  RecordingAddController.storedWireguardNames.clear();
  RecordingAddController.subscribed.clear();
  RecordingAddController.deleted.clear();
  RecordingAddController.firstFetch = Completer();
  final details = lateDetails ?? ValueNotifier<SubscriptionDetails?>(null);
  if (lateDetails == null) {
    unawaited(
      RecordingAddController.firstFetch.future.then((result) {
        if (result case Ok(value: FirstFetchLanded(:final added))) {
          details.value = spellboxDetails(added: added);
        }
      }),
    );
  }
  RecordingAddController.addConfigsOutcome = RecordingAddController._addedOne;
  routingProfilesHandedOn.clear();
  await pumpHome(
    tester,
    root: Consumer(
      builder:
          (context, ref, _) => Scaffold(
            body: Center(
              child: TextButton(
                key: tvAddOpener,
                onPressed:
                    () =>
                        incoming == null
                            ? pushTvAddConfig(context, ref)
                            : pushTvIncomingConfig(
                              context,
                              ref,
                              incoming: incoming,
                            ),
                child: const Text('open'),
              ),
            ),
          ),
    ),
    mode: ShellMode.television,
    variant: variant,
    locale: locale,
    overrides: [
      // TV18 and what follows it open from Home, after the first run.
      ...homeOverrides(
        vpn: FakeVpnService(),
        preferences: preferences(firstRunDone: true),
        noServersStore: store,
      ),
      if (receiver != null) clockProvider.overrideWithValue(receiver.now),
      lateDetailsOverride(7, details),
      homeControllerProvider.overrideWith(RecordingAddController.new),
      configFilePickerProvider.overrideWithValue(
        FakeConfigFilePicker(picked, available: canPickFile),
      ),
      configReceiverOpenerProvider.overrideWithValue(
        (receiver ?? FakeConfigReceiver()).opener,
      ),
      pastedLinkReaderProvider.overrideWithValue(readLinkAtOnce),
      receivedConfigReaderProvider.overrideWithValue(readReceived),
      routingLinkHandlerProvider.overrideWithValue(
        RoutingLinkHandler()
          ..open = (json) async => routingProfilesHandedOn.add(json),
      ),
    ],
  );
  await tester.tap(find.byKey(tvAddOpener));
  await pumpFrames(tester);
  if (incoming != null) {
    await tester.pump(
      GlitchContainerMotion.externalInputGuard + const Duration(seconds: 1),
    );
    await pumpFrames(tester);
  }
}

/// What the router hands the television for [rawLink] in the app's own scheme.
IncomingImport incomingImportFrom(String rawLink) =>
    incomingLinkFrom(rawLink) as IncomingImport;

/// TV18 to TV20: the D-pad down to Type a link, the last way, and OK.
Future<void> openTypeLink(WidgetTester tester) => pressKeys(tester, [
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.select,
]);

/// TV18: the D-pad down to Import from file, the second way, and OK.
Future<void> openImportFromFile(WidgetTester tester) => pressKeys(tester, [
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.select,
]);

/// TV18 to TV19: OK on Receive from phone or computer, the first way.
Future<void> openReceive(WidgetTester tester) =>
    pressKeys(tester, [LogicalKeyboardKey.select]);

/// The phone sends [config] to the link screen that is listening.
Future<void> sendFromPhone(
  WidgetTester tester,
  FakeConfigReceiver receiver,
  String config,
) async {
  receiver.latest.settle(Ok(receivedText(config)));
  await settleTv(tester);
}

/// Enters [link] in the typing overlay's field, the topmost one.
Future<void> enterLink(WidgetTester tester, String link) async {
  await tester.enterText(find.byType(EditableText).last, link);
  await pumpFrames(tester);
}
