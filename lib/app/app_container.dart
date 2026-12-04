// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/result.dart';
import '../data/data_providers.dart';
import '../data/vpn/vpn_service.dart' show ConnectFailure;
import '../features/home/application/home_notifier.dart';
import '../features/settings/application/routing_reconnect.dart';
import 'slang_notice_push_texts.dart';

/// The composition root: the one place the overrides every entry point needs
/// are listed, shared by the UI and by the isolate Android starts for a
/// system-started tunnel.
Future<ProviderContainer> appContainer() async {
  final info = await PackageInfo.fromPlatform();
  return ProviderContainer(
    overrides: [
      appVersionProvider.overrideWithValue(info.version),
      noticePushTextsProvider.overrideWithValue(const SlangNoticePushTexts()),
      routingReconnectProvider.overrideWith(_reconnectHome),
    ],
  );
}

/// What a feature that cannot import the home calls to put the connection back
/// on the current selection.
Future<Result<void, ConnectFailure>> Function() _reconnectHome(Ref ref) =>
    () => ref.read(homeControllerProvider.notifier).reconnect();

ProviderContainer? _uiContainer;

/// Records the container the running UI owns, so a system start arriving in the
/// same isolate works on it instead of opening the database a second time.
/// Passing null forgets it.
void adoptUiContainer(ProviderContainer? container) {
  _uiContainer = container;
}

/// Runs [body] on the running UI's container when this isolate has one, and on
/// a container of its own, disposed afterwards, in a fresh isolate.
Future<T> withSystemStartContainer<T>(
  Future<T> Function(ProviderContainer container) body,
) async {
  final running = _uiContainer;
  if (running != null) return body(running);
  final own = await appContainer();
  try {
    return await body(own);
  } finally {
    own.dispose();
  }
}
