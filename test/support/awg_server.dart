// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'until.dart';

/// A real AmneziaWG server of one version, or a `WireGuard` one, of
/// `tool/awg_server`, whose page only its own VPN opens. `AWG_SERVER` names the
/// program built from it.
class AwgServer {
  AwgServer._(this.version);

  static Future<AwgServer> start(String version) async {
    final server = AwgServer._(version);
    await server._run();
    return server;
  }

  static const address = '203.0.113.1';

  final String version;

  /// The client's config, with keys made for this run.
  late final String conf;

  /// Every datagram that came, in hex.
  final datagrams = <String>[];

  String get page => 'from the server of $version';

  Future<void> _run() async {
    final program = await Process.start(Platform.environment['AWG_SERVER']!, [
      '-datagrams',
      version,
    ]);
    addTearDown(() {
      program.kill();
      return program.exitCode;
    });
    program.stderr.transform(utf8.decoder).listen(printOnFailure);
    final config = StringBuffer();
    var serves = false;
    program.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          if (serves) {
            datagrams.add(line);
          } else if (line.startsWith('# Serving')) {
            serves = true;
          } else {
            config.writeln(line);
          }
        });
    await until(() => serves);
    conf = '$config';
  }
}
