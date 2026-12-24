// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:patrol/patrol.dart';

/// What a scenario asks of the system around the app.
abstract interface class Device {
  /// Answers yes to the system's question at the first VPN connect.
  Future<void> allowVpn();

  /// The page at [address] as another program on this device reads it, or null
  /// when it does not open.
  Future<String?> open(Uri address);
}

class AndroidDevice implements Device {
  AndroidDevice(this._android);

  final AndroidAutomator _android;

  @override
  Future<void> allowVpn() =>
      _android.tap(AndroidSelector(resourceName: 'android:id/button1'));

  /// OpenPage.java of android/app/src/androidTest reads it.
  @override
  Future<String?> open(Uri address) async {
    final page = await _shell(
      'app_process / io.github.glitchvpn.glitch.OpenPage $address',
    );
    return page.isEmpty ? null : page;
  }

  /// Runs [command] as the shell user, whose traffic the VPN carries as it
  /// never does the app's own. The port is also in ShellForScenarios.kt.
  Future<String> _shell(String command) async {
    final shell = await Socket.connect(InternetAddress.loopbackIPv4, 18599);
    shell.writeln(command);
    await shell.flush();
    return utf8.decodeStream(shell).timeout(const Duration(seconds: 20));
  }
}

class WindowsDevice implements Device {
  @override
  Future<void> allowVpn() async {}

  @override
  Future<String?> open(Uri address) async {
    final read = await Process.run('curl.exe', ['-sm5', '$address']);
    return read.exitCode == 0 ? '${read.stdout}' : null;
  }
}
