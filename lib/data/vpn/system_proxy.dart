// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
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

/// Another program or the person changed the setting since the last point, and
/// it was left. A point answers it only at the port it already pointed at: the
/// session can go on.
final class SystemProxyNotOurs extends SystemProxyOutcome {
  const SystemProxyNotOurs();
}

/// A policy of this computer forbids changing the setting. A restore answers it
/// while a policy keeps Windows on settings of the whole computer: what stood
/// there stays saved for a later one.
final class SystemProxyPolicyForbids extends SystemProxyOutcome {
  const SystemProxyPolicyForbids();
}

/// The app runs as another account than the desktop's, whose programs would
/// not see the setting.
final class SystemProxyAnotherAccount extends SystemProxyOutcome {
  const SystemProxyAnotherAccount();
}

/// The call did not go through, and nothing tries it again until the next call or
/// the app's next start. Windows may point at the app's port, by this point or an
/// earlier one: [SystemProxy.restore] follows a failed point.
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
  /// Points at `127.0.0.1:[port]`, which already has to be served. Another port
  /// than the last call's moves it; the same port changes nothing. A refusal
  /// leaves an earlier point standing, for [restore] to end.
  ///
  /// It can take seconds. A session that ended meanwhile has already called
  /// [restore], and calls it once more after this answer.
  Future<SystemProxyOutcome> point(int port);

  /// Puts back what stood there. Any number of calls does no harm, one with
  /// nothing pointed included.
  Future<SystemProxyOutcome> restore();

  /// Another program or the person changed the setting since the last point, told
  /// once and at once. A later point at the same port answers
  /// [SystemProxyNotOurs] while that stands.
  Stream<void> get onTaken;
}

/// `point` and `restore`, answered by the Windows runner, and its own `taken`.
/// Named also in `windows/runner/flutter_window.cpp`.
const systemProxyChannel = MethodChannel('io.github.glitchvpn/system_proxy');

class PlatformSystemProxy implements SystemProxy {
  PlatformSystemProxy({bool? isWindows})
    : _isWindows = isWindows ?? Platform.isWindows;

  final bool _isWindows;

  late final StreamController<void> _taken = StreamController.broadcast(
    onListen:
        () => systemProxyChannel.setMethodCallHandler((call) async {
          if (call.method == 'taken') _taken.add(null);
        }),
    onCancel: () => systemProxyChannel.setMethodCallHandler(null),
  );

  @override
  Stream<void> get onTaken => _isWindows ? _taken.stream : const Stream.empty();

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
