// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/result.dart';
import '../data/data_providers.dart';
import '../data/geo/geo_file_owner.dart';
import '../data/repositories/settings_repository.dart';
import '../data/vpn/service_resume.dart';
import '../data/vpn/session_routing.dart' show SessionRouting;
import '../data/vpn/vpn_service.dart'
    show ConnectFailure, StartCancelled, SwitchFailed;
import '../features/home/application/connect_steps.dart';
import '../features/home/application/home_notifier.dart';
import '../features/home/presentation/add_config_panel.dart';
import '../features/home/presentation/connect_press.dart';
import '../features/settings/application/routing_reconnect.dart';
import 'slang_notice_push_texts.dart';
import 'connect_steps.dart';
import 'television.dart';

/// The composition root: the one place the overrides every entry point needs
/// are listed, shared by the UI and by the isolate Android starts for a
/// system-started tunnel, which names itself in [geoFiles].
Future<ProviderContainer> appContainer({
  GeoFileOwner geoFiles = GeoFileOwner.interface,
}) async {
  final info = await PackageInfo.fromPlatform();
  final container = ProviderContainer(
    overrides: [
      appVersionProvider.overrideWithValue(info.version),
      geoFileOwnerProvider.overrideWithValue(geoFiles),
      refusalToldProvider.overrideWith(refusalToldByAddSteps),
      noticePushTextsProvider.overrideWithValue(const SlangNoticePushTexts()),
      settingsRepositoryProvider.overrideWith(settingsOnThisDevice),
      routingReconnectProvider.overrideWith(reconnectHome),
      serverPickProvider.overrideWithValue(pickThroughDisclosure),
      geoFilesReconnectProvider.overrideWith(reconnectHomeForGeoFiles),
      unattendedConnectProvider.overrideWith(connectHomeUnattended),
      connectStepsProvider.overrideWith(connectStepsHere),
    ],
  );
  // Before the settings are read, and before the first frame, so a television
  // never draws the phone's shell first.
  await container.read(isTelevisionProvider.future);
  return container;
}

/// Read once it is known whether this is a television.
@visibleForTesting
SettingsRepository settingsOnThisDevice(Ref ref) => SettingsRepository(
  ref.watch(appDatabaseProvider),
  television: ref.watch(isTelevisionProvider).requireValue,
);

/// A link being added and refused is told by the add steps that are open over it.
@visibleForTesting
Future<bool> Function(int providerId) refusalToldByAddSteps(Ref ref) =>
    (providerId) async =>
        await ref.read(openAddConfigProvider).flow?.tellsTriesOf(providerId) ??
        false;

/// What a change the running session has not taken calls once it is made.
@visibleForTesting
Future<Result<void, ConnectFailure>?> Function({bool keepsRules}) reconnectHome(
  Ref ref,
) =>
    ({bool keepsRules = false}) => ref
        .read(homeControllerProvider.notifier)
        .reconnectForChange(keepsRules: keepsRules);

@visibleForTesting
Future<Result<GeoFilesReconnect, SwitchFailed>> Function(SessionRouting session)
reconnectHomeForGeoFiles(Ref ref) =>
    (session) =>
        ref.read(homeControllerProvider.notifier).reconnectForGeoFiles(session);

/// What the data layer calls to connect again after a session was lost
/// with its service or its tunnel.
@visibleForTesting
Future<Result<void, ConnectFailure>> Function() connectHomeUnattended(
  Ref ref,
) =>
    () => ref
        .read(homeControllerProvider.notifier)
        .connectStoredSelection(
          allowElevation: false,
          proxyRefusal: const StartCancelled(),
        );

ProviderContainer? _uiContainer;

/// Records the container the running UI owns, so a system start arriving in the
/// same isolate works on it instead of opening the database a second time.
/// Passing null forgets it.
void adoptUiContainer(ProviderContainer? container) {
  _uiContainer = container;
}

/// Whether [container] is the running UI's, so the app is open.
bool isUiContainer(ProviderContainer container) =>
    identical(container, _uiContainer);

/// Stands in for the container a headless isolate builds. A test sets it so a
/// disconnect driven with no interface reads a store the test owns, and the
/// encrypted database stays closed.
@visibleForTesting
Future<ProviderContainer> Function()? headlessContainerForTesting;

Future<ProviderContainer>? _headlessContainer;
var _headlessBodies = 0;

/// Runs [body] on the running UI's container when this isolate has one, and in
/// a headless isolate on the container of its own. A disconnect that arrives
/// during a start shares the start's container, disposed after the last body:
/// with a second connection to the database here, a write that meets the
/// other's transaction would block the one thread that can finish it.
Future<T> withSystemStartContainer<T>(
  Future<T> Function(ProviderContainer container) body,
) async {
  final running = _uiContainer;
  if (running != null) return body(running);
  final shared =
      _headlessContainer ??=
          headlessContainerForTesting?.call() ??
          appContainer(geoFiles: GeoFileOwner.systemStart);
  _headlessBodies++;
  ProviderContainer? own;
  try {
    own = await shared;
    return await body(own);
  } finally {
    _headlessBodies--;
    if (_headlessBodies == 0) {
      _headlessContainer = null;
      own?.dispose();
    }
  }
}
