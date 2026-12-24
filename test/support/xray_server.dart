// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'scripted_server.dart';
import 'until.dart';

/// The program that plays the servers. CI's Engines job fetches it and the core.
final xrayProgram = Platform.environment['XRAY'];

/// A user made up for the test servers.
const madeUpUser = '6f1c1c52-0d3b-4b7a-9a55-3d1f0c2b7e10';

/// Answers every site with [page], so a page tells who was asked for it.
Future<ScriptedServer> startExit(String page) async {
  final exit = await ScriptedServer.start();
  addTearDown(exit.close);
  return exit..whenExhausted = ScriptedResponse.text(200, page);
}

/// The sites [exit] was asked for, in order. A test opens a site on a port of
/// its own; the core's probes keep to 80 and 443.
List<String> sitesAsked(ScriptedServer exit) => [
  for (final request in exit.requests)
    if (request.header('host')!.split(':') case [final site, _]) site,
];

/// A real Xray as a VLESS server, whose every connection ends at an exit of its
/// own. It listens on the exit's port at the next loopback address, where nobody
/// else can take it.
class XrayServer {
  XrayServer._(this.name, this._exit);

  static Future<XrayServer> start(
    String name, {
    Duration delay = Duration.zero,
  }) async {
    final exit = await startExit('from $name');
    final server = XrayServer._(name, exit..delay = delay);
    await server._run();
    return server;
  }

  final String name;
  final ScriptedServer _exit;
  final _accepted = <String>[];

  String get page => 'from $name';
  String get link =>
      'vless://$madeUpUser@127.0.0.2:${_exit.port}#${Uri.encodeComponent(name)}';

  /// The sites it took a connection for, in order, the ones that came to
  /// nothing too. Its log may come behind the pages.
  Future<List<String>> asked() async {
    await until(() => _accepted.length >= sitesAsked(_exit).length);
    return _accepted;
  }

  Future<void> _run() async {
    final xray = await Process.start(xrayProgram!, ['run']);
    addTearDown(() {
      xray.kill();
      return xray.exitCode;
    });
    // Without the firewall's rule its own machine is out of a server's reach.
    xray.stdin.write(
      '''
{"log": {"loglevel": "warning"},
 "inbounds": [{"listen": "127.0.0.2", "port": ${_exit.port}, "protocol": "vless",
  "settings": {"decryption": "none", "clients": [{"id": "$madeUpUser"}]}}],
 "outbounds": [{"protocol": "freedom",
  "settings": {"redirect": "127.0.0.1:${_exit.port}", "firewall": [{"action": "allow"}]}}]}''',
    );
    await xray.stdin.close();
    var started = false;
    // It writes everything here, what stops its start too.
    xray.stdout.transform(utf8.decoder).transform(const LineSplitter()).listen((
      line,
    ) {
      printOnFailure('$name: $line');
      started |= line.endsWith(' started');
      final taken = RegExp(r' accepted tcp:(\S+):(\d+)').firstMatch(line);
      if (taken != null && !{'80', '443'}.contains(taken[2])) {
        _accepted.add(taken[1]!);
      }
    });
    await until(() => started);
  }
}

/// A server that takes a connection and never answers, as one blocked on the
/// way does. Answers its link.
Future<String> startSilentServer(String name) async {
  final socket = await ServerSocket.bind('127.0.0.2', 0);
  addTearDown(socket.close);
  final taken = <Socket>[];
  addTearDown(() {
    for (final connection in taken) {
      connection.destroy();
    }
  });
  socket.listen(taken.add);
  return 'vless://$madeUpUser@127.0.0.2:${socket.port}#${Uri.encodeComponent(name)}';
}

/// A resolver that finds every name on this machine, so past the VPN a site that
/// does not open was stopped, not merely unknown. Answers its address.
Future<String> startResolver() async {
  final socket = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(socket.close);
  socket.listen((_) {
    final asked = socket.receive();
    if (asked == null) return;
    final question = asked.data.sublist(12, asked.data.indexOf(0, 12) + 5);
    socket.send(
      [
        ...[...asked.data.take(2), 0x81, 0x80, 0, 1, 0, 1, 0, 0, 0, 0],
        ...question,
        ...[0xc0, 12, 0, 1, 0, 1, 0, 0, 0, 60, 0, 4, 127, 0, 0, 1],
      ],
      asked.address,
      asked.port,
    );
  });
  return '127.0.0.1:${socket.port}';
}
