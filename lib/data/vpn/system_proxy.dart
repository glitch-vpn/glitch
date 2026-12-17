// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';

/// What became of a [SystemProxy] call.
sealed class SystemProxyOutcome {
  const SystemProxyOutcome();
}

/// Windows is as the call asked, a restore with nothing to put back included.
final class SystemProxyDone extends SystemProxyOutcome {
  const SystemProxyDone();
}

/// Another program or the person changed the setting since, and it was left.
final class SystemProxyNotOurs extends SystemProxyOutcome {
  const SystemProxyNotOurs();
}

/// A policy of this computer forbids changing the setting.
final class SystemProxyPolicyForbids extends SystemProxyOutcome {
  const SystemProxyPolicyForbids();
}

/// The app runs as another account than the desktop's, whose programs would
/// not see the setting.
final class SystemProxyAnotherAccount extends SystemProxyOutcome {
  const SystemProxyAnotherAccount();
}

/// After a failed point nothing is left pointed at the app. After a failed
/// restore the runner tries again by itself.
final class SystemProxyFailed extends SystemProxyOutcome {
  const SystemProxyFailed(this.code);

  /// The Win32 error, or null when the runner did not answer.
  final int? code;
}

/// This system has no proxy setting the app changes.
final class SystemProxyUnsupported extends SystemProxyOutcome {
  const SystemProxyUnsupported();
}

/// Points the system's proxy setting at the app, and puts back what stood there.
abstract interface class SystemProxy {
  /// Points at `127.0.0.1:[port]`. A later call moves it to another port and
  /// keeps what the first one saved.
  Future<SystemProxyOutcome> point(int port);

  Future<SystemProxyOutcome> restore();
}

/// `point` and `restore`, answered by the Windows runner. Named also in
/// `windows/runner/flutter_window.cpp`.
const systemProxyChannel = MethodChannel('io.github.glitchvpn/system_proxy');

class PlatformSystemProxy implements SystemProxy {
  PlatformSystemProxy({bool? isWindows})
    : _isWindows = isWindows ?? Platform.isWindows;

  final bool _isWindows;

  @override
  Future<SystemProxyOutcome> point(int port) => _call('point', port);

  @override
  Future<SystemProxyOutcome> restore() => _call('restore');

  Future<SystemProxyOutcome> _call(String method, [int? port]) async {
    if (!_isWindows) return const SystemProxyUnsupported();
    try {
      final answer = await systemProxyChannel.invokeMapMethod<String, Object?>(
        method,
        port,
      );
      return switch (answer?['outcome']) {
        'done' => const SystemProxyDone(),
        'notOurs' => const SystemProxyNotOurs(),
        'policyForbids' => const SystemProxyPolicyForbids(),
        'anotherAccount' => const SystemProxyAnotherAccount(),
        _ => SystemProxyFailed(answer?['code'] as int?),
      };
    } on MissingPluginException {
      return const SystemProxyFailed(null);
    } on PlatformException {
      return const SystemProxyFailed(null);
    }
  }
}
