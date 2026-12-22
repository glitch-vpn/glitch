// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/result.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart' show ConnectionMode;
import '../data/repositories/proxy_settings.dart' show ProxySettings;
import '../data/repositories/settings_repository.dart';
import '../data/vpn/service_resume.dart';
import '../data/vpn/vpn_service.dart' show ConnectFailure, StartCancelled;
import '../features/home/application/home_notifier.dart';
import '../features/home/presentation/permission_flow.dart';
import '../features/settings/application/routing_reconnect.dart';
import 'route_observer.dart';
import 'slang_notice_push_texts.dart';
import 'television.dart';

/// The composition root: the one place the overrides every entry point needs
/// are listed, shared by the UI and by the isolate Android starts for a
/// system-started tunnel.
Future<ProviderContainer> appContainer() async {
  final info = await PackageInfo.fromPlatform();
  final container = ProviderContainer(
    overrides: [
      appVersionProvider.overrideWithValue(info.version),
      noticePushTextsProvider.overrideWithValue(const SlangNoticePushTexts()),
      settingsRepositoryProvider.overrideWith(settingsOnThisDevice),
      routingReconnectProvider.overrideWith(reconnectHome),
      proxyPanelReconnectProvider.overrideWith(reconnectHomeProxy),
      unattendedConnectProvider.overrideWith(connectHomeUnattended),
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

/// Only the interface's engine can ask whether the device is a television: a
/// start with no interface goes by the stored mode, so on a television the
/// interface leaves the VPN there.
Future<void> storeVpnOnTelevision(ProviderContainer container) async {
  if (!await container.read(isTelevisionProvider.future)) return;
  await container
      .read(settingsRepositoryProvider)
      .setConnectionMode(ConnectionMode.vpn);
}

/// What a feature that cannot import the home calls to put the connection back
/// on the current selection.
@visibleForTesting
Future<Result<void, ConnectFailure>> Function() reconnectHome(Ref ref) {
  final routes = ref.watch(appRouteObserverProvider);
  return () => reconnectThroughDisclosure(routes.navigator);
}

@visibleForTesting
Future<Result<void, ConnectFailure>> Function(ProxySettings opened)
reconnectHomeProxy(Ref ref) =>
    (opened) =>
        ref.read(homeControllerProvider.notifier).applyProxySettings(opened);

/// What the data layer calls to connect again once the service is back.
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

/// Stands in for the container a headless isolate builds. A test sets it so a
/// disconnect driven with no interface reads a store the test owns, and the
/// encrypted database stays closed.
@visibleForTesting
Future<ProviderContainer> Function()? headlessContainerForTesting;

/// Runs [body] on the running UI's container when this isolate has one, and on
/// a container of its own, disposed afterwards, in a fresh isolate.
Future<T> withSystemStartContainer<T>(
  Future<T> Function(ProviderContainer container) body,
) async {
  final running = _uiContainer;
  if (running != null) return body(running);
  final build = headlessContainerForTesting ?? appContainer;
  final own = await build();
  try {
    return await body(own);
  } finally {
    own.dispose();
  }
}
