// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/utils/untrusted_input.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart' show ConnectionMode;
import '../data/live_session.dart';
import '../data/repositories/server_group.dart';
import '../features/home/application/home_notifier.dart';
import '../features/home/application/live_node.dart';
import '../features/home/application/permission_schedule.dart';
import '../i18n/translations.g.dart';

part 'quick_actions.g.dart';

/// `QuickActions.CHANNEL` in `QuickActions.kt`: Dart calls `publish` with what
/// the quick settings tile and the launcher's shortcut cannot read themselves,
/// and `takeLaunchConnect`; the host calls `connect` when a press that needs
/// Android's consent opens the app that is already running.
@visibleForTesting
const quickActionsChannel = MethodChannel('io.github.glitchvpn/quick_actions');

/// The words the tile and the shortcut show, in the app's language. Kotlin
/// keeps them for a start with no interface, so a language change sends them
/// again.
typedef QuickActionsWords =
    ({
      String notConnected,
      String connecting,
      String disconnecting,
      String noServer,
      String connect,
      String disconnect,
    });

typedef QuickActionsPublication =
    ({
      bool hasServer,
      String serverName,
      bool requiresVpnConsent,
      bool connectOverStop,
      String? switching,
      QuickActionsWords words,
    });

/// What the tile says about the choice: the server picked on Home, or Auto
/// when a pool is. The tunnel's own state is not here: Android's service
/// holds it.
QuickActionsPublication quickActionsPublication({
  required List<ServerGroup> groups,
  required HomeState home,
  required Translations translations,
  ConnectionMode mode = ConnectionMode.vpn,
  bool connectOverStop = false,
  bool switching = false,
}) {
  final chosen = selectionIn(groups, home).server;
  final name = home.balanced || chosen == null ? null : chosen.name;
  return (
    hasServer: anyServers(groups),
    requiresVpnConsent: mode == ConnectionMode.vpn,
    connectOverStop: connectOverStop,
    switching: switching ? translations.home.status.switching : null,
    serverName:
        name == null
            ? translations.serverSelection.auto.title
            : clampedForDisplay(name, maximum: maximumServerNameLine),
    words: (
      notConnected: translations.home.status.notConnected,
      connecting: translations.notification.connecting,
      disconnecting: translations.notification.disconnecting,
      noServer: translations.home.status.noServer,
      connect: translations.tray.connect,
      disconnect: translations.tray.disconnect,
    ),
  );
}

Map<String, Object> quickActionsPayload(QuickActionsPublication publication) =>
    {
      'hasServer': publication.hasServer,
      'serverName': publication.serverName,
      'requiresVpnConsent': publication.requiresVpnConsent,
      'connectOverStop': publication.connectOverStop,
      if (publication.switching case final switching?) 'switching': switching,
      'words': {
        'notConnected': publication.words.notConnected,
        'connecting': publication.words.connecting,
        'disconnecting': publication.words.disconnecting,
        'noServer': publication.words.noServer,
        'connect': publication.words.connect,
        'disconnect': publication.words.disconnect,
      },
    };

/// Tells Android what the tile and the shortcut need of the interface: whether a
/// server is saved, the chosen one's name, and the words. Android only, since no other
/// platform has either.
@Riverpod(keepAlive: true)
void quickActions(Ref ref) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  QuickActionsPublication? last;
  var publicationQueued = false;

  void publish() {
    // Groups still loading would read as no server and dim the tile for a moment.
    final groups = ref.read(serverGroupsProvider()).value;
    final mode = ref.read(preferencesProvider).value?.connectionMode;
    if (groups == null || mode == null) return;
    final connectOverStop =
        ref.read(sessionStartProvider) == PendingStart.cancelled;
    final publication = quickActionsPublication(
      groups: groups,
      home: ref.read(homeControllerProvider),
      translations: t,
      mode: mode,
      connectOverStop: connectOverStop,
      switching:
          !connectOverStop &&
          ref.read(statusPhaseProvider) == ConnectionPhase.switching,
    );
    if (publication == last) return;
    last = publication;
    unawaited(_send(publication));
  }

  // A refusal updates the chosen server and the phase together.
  void queuePublication() {
    if (publicationQueued) return;
    publicationQueued = true;
    scheduleMicrotask(() {
      publicationQueued = false;
      if (ref.mounted) publish();
    });
  }

  ref.listen(serverGroupsProvider(), (_, _) => queuePublication());
  ref.listen(homeControllerProvider, (_, _) => queuePublication());
  ref.listen(preferencesProvider, (_, _) => queuePublication());
  ref.listen(sessionStartProvider, (_, _) => queuePublication());
  ref.listen(statusPhaseProvider, (_, _) => queuePublication());
  final language = LocaleSettings.getLocaleStream().listen(
    (_) => queuePublication(),
  );
  ref.onDispose(language.cancel);
  publish();
}

/// Completes when Connect on launch declined for want of the VPN consent.
@Riverpod(keepAlive: true)
Completer<void> launchLacksConsent(Ref ref) => Completer<void>();

/// A press on the tile or the shortcut that needs Android's consent opens the
/// app and asks it to connect. A launch that lacks the consent asks the same
/// way, unless the question has stood in this process already. Each request is
/// a number, so two in a row both reach a listener. Only Android has either.
@Riverpod(keepAlive: true)
Stream<int> quickConnectRequests(Ref ref) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return const Stream.empty();
  }
  final requests = StreamController<int>();
  var count = 0;
  void ask() {
    if (!requests.isClosed) requests.add(++count);
  }

  quickActionsChannel.setMethodCallHandler((call) async {
    if (call.method == 'connect') ask();
  });
  ref.onDispose(() {
    quickActionsChannel.setMethodCallHandler(null);
    unawaited(requests.close());
  });
  unawaited(
    _launchAsksToConnect().then((asks) {
      if (asks) ask();
    }),
  );
  unawaited(
    ref.read(launchLacksConsentProvider).future.then((_) {
      if (ref.mounted && !ref.read(vpnConsentQuestionProvider)) ask();
    }),
  );
  return requests.stream;
}

Future<bool> _launchAsksToConnect() async {
  try {
    return await quickActionsChannel.invokeMethod<bool>('takeLaunchConnect') ??
        false;
  } on Object catch (error) {
    debugPrint('Quick actions launch not read: ${error.runtimeType}');
    return false;
  }
}

Future<void> _send(QuickActionsPublication publication) async {
  try {
    await quickActionsChannel.invokeMethod<void>(
      'publish',
      quickActionsPayload(publication),
    );
  } on Object catch (error) {
    debugPrint('Quick actions were not published: ${error.runtimeType}');
  }
}
