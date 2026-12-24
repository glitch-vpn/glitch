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
  Future<void> call(String method, [Map<String, String>? words]) async {
    try {
      await connectFailureChannel.invokeMethod<void>(method, words);
    } on PlatformException {
      // The shade stays as it is, and Home still says it.
    } on MissingPluginException {
      // The same.
    }
  }

  ref.listen(connectCauseProvider, (previous, cause) {
    if (cause is FailedConnect) {
      if (ref.read(appOnScreenProvider)()) return;
      unawaited(
        call('show', {
          'title': cause.localized(t),
          'text': t.tray.status.failed,
        }),
      );
    } else if (previous is FailedConnect) {
      unawaited(call('cancel'));
    }
  });
  ref.listen(connectionPhaseProvider, (_, phase) {
    if (phase == ConnectionPhase.connecting || phase.carriesSession) {
      unawaited(call('cancel'));
    }
  }, fireImmediately: true);
}
