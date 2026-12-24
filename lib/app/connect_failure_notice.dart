// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/l10n/failure_text.dart';
import '../data/connect_cause.dart';
import '../data/data_providers.dart';
import '../data/live_session.dart';
import '../data/vpn/vpn_service.dart';
import '../i18n/translations.g.dart';

part 'connect_failure_notice.g.dart';

/// Answered by `ConnectFailureNotice.kt` in `packages/hand_disconnect`, which
/// every engine has, one with no interface included.
@visibleForTesting
const connectFailureChannel = MethodChannel(
  'io.github.glitchvpn/connect_failure',
);

/// Says in Android's shade why a connect failed, while no interface is on the
/// screen to say it, and takes it away once it is no longer so. The notice
/// outlives the process that showed it, so a session that comes up here takes
/// away one from before.
@Riverpod(keepAlive: true)
void connectFailureNotice(Ref ref) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  ref.listen(standingConnectFailureProvider, (previous, failure) {
    if (failure != null && previous == null) {
      unawaited(showConnectFailureNotice(ref.container, failure));
    } else if (failure == null && previous != null) {
      unawaited(_callNotice('cancel'));
    }
  });
  ref.listen(connectionPhaseProvider, (_, phase) {
    if (phase == ConnectionPhase.connecting || phase.carriesSession) {
      unawaited(_callNotice('cancel'));
    }
  }, fireImmediately: true);
}

Future<void> showConnectFailureNotice(
  ProviderContainer container,
  ConnectFailure failure,
) async {
  if (kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android ||
      container.read(appOnScreenProvider)()) {
    return;
  }
  await _callNotice('show', {
    'title': FailedConnect(failure).localized(t),
    'text': t.tray.status.failed,
  });
}

Future<void> _callNotice(String method, [Map<String, String>? words]) async {
  try {
    await connectFailureChannel.invokeMethod<void>(method, words);
  } on PlatformException {
    // Home still says why the connect failed.
  } on MissingPluginException {
    // The shade is unavailable in this engine.
  }
}
