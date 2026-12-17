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
import '../data/repositories/server_group.dart';
import '../features/home/application/home_notifier.dart';
import '../features/home/application/live_node.dart';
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
}) {
  final chosen = selectionIn(groups, home).server;
  final name = home.balanced || chosen == null ? null : chosen.name;
  return (
    hasServer: anyServers(groups),
    requiresVpnConsent: mode == ConnectionMode.vpn,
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

  void publish() {
    // Groups still loading would read as no server and dim the tile for a moment.
    final groups = ref.read(serverGroupsProvider()).value;
    final mode = ref.read(preferencesProvider).value?.connectionMode;
    if (groups == null || mode == null) return;
    final publication = quickActionsPublication(
      groups: groups,
      home: ref.read(homeControllerProvider),
      translations: t,
      mode: mode,
    );
    if (publication == last) return;
    last = publication;
    unawaited(_send(publication));
  }

  ref.listen(serverGroupsProvider(), (_, _) => publish());
  ref.listen(homeControllerProvider, (_, _) => publish());
  ref.listen(preferencesProvider, (_, _) => publish());
  final language = LocaleSettings.getLocaleStream().listen((_) => publish());
  ref.onDispose(language.cancel);
  publish();
}

/// A press on the tile or the shortcut that needs Android's consent opens the
/// app and asks it to connect. Each request is a number, so two in a row both
/// reach a listener. Only Android has either.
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
