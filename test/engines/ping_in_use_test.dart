// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/awg_server.dart';
import '../support/engines_host.dart';
import '../support/until.dart';
import '../support/xray_server.dart';

/// Opens the page of [server] again and again until [running] ends, and once
/// more after it.
Future<T> _keepsOpening<T>(
  Glitch glitch,
  AwgServer server,
  Future<T> running,
) async {
  var ended = false;
  unawaited(running.whenComplete(() => ended = true));
  while (!ended) {
    await _opens(glitch, server);
  }
  await _opens(glitch, server);
  return running;
}

/// A greeting that the server ignored is repeated only 5 seconds later.
Future<void> _opens(Glitch glitch, AwgServer server) async => expect(
  await glitch.open(
    AwgServer.address,
    port: 80,
    patience: const Duration(seconds: 4),
  ),
  server.page,
);

void main() {
  onEachWireGuard('loses no page to a ping of the server in use', (
    glitch,
    version,
    written,
  ) async {
    final used = await AwgServer.start(version);
    final others = [for (var i = 0; i < 2; i++) await AwgServer.start(version)];
    for (final server in [used, ...others]) {
      await glitch.paste(written(server.conf), ping: AwgServer.address);
      await glitch.pingsCome();
    }
    await glitch.chooseAdded(0);
    await glitch.connect();
    await _opens(glitch, used);
    expect(await _keepsOpening(glitch, used, glitch.ping([0])), [isNotNull]);
    expect(await _keepsOpening(glitch, used, glitch.ping()), [
      isNotNull,
      isNotNull,
      isNotNull,
    ]);
  });

  onEachWireGuard('opens a page at once after a connect in the middle of a '
      'ping of many', (glitch, version, written) async {
    final used = await AwgServer.start(version);
    final silent = await _SilentServers.start();
    await glitch.paste(written(used.conf), ping: AwgServer.address);
    await glitch.pingsCome();
    await glitch.paste(silent.links, ping: AwgServer.address);
    await glitch.pingsCome();
    await glitch.chooseAdded(0);
    silent.hold();
    // The server in use is the last of the run, and waits for its turn.
    final pinged = glitch.ping([
      for (var place = 1; place <= _silentServers; place++) place,
      0,
    ]);
    await until(() => silent.holdsAny);
    await glitch.connect();
    await _opens(glitch, used);
    silent.release();
    await _keepsOpening(glitch, used, pinged);
  });
}

/// As many as the core pings at a time at most (`pingConcurrency` of its
/// `internal/pinger/concurrency.go`), so a server after them waits for its turn
/// on any computer. With little memory free the core pings fewer at a time.
const _silentServers = 256;

/// Servers that take every connection and answer none. They hold the
/// connections between [hold] and [release], and close them at once otherwise.
class _SilentServers {
  _SilentServers._(this._socket) {
    _socket.listen(
      (connection) => _holds ? _held.add(connection) : connection.destroy(),
    );
  }

  static Future<_SilentServers> start() async {
    final silent = _SilentServers._(await ServerSocket.bind('127.0.0.2', 0));
    addTearDown(silent._socket.close);
    addTearDown(silent.release);
    return silent;
  }

  final ServerSocket _socket;
  final _held = <Socket>[];
  var _holds = false;

  bool get holdsAny => _held.isNotEmpty;

  String get links => [
    for (var i = 0; i < _silentServers; i++)
      'vless://$madeUpUser@127.0.0.2:${_socket.port}#Silent%20$i',
  ].join('\n');

  void hold() => _holds = true;

  void release() {
    _holds = false;
    for (final connection in _held) {
      connection.destroy();
    }
    _held.clear();
  }
}
