// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'until.dart';

/// A real AmneziaWG server of one version, or a `WireGuard` one, of
/// `tool/awg_server`, whose page only its own VPN opens. `AWG_SERVER` names the
/// program built from it. Its page also gives the files it is started with, by
/// their names: `fileUrl('list')`.
class AwgServer {
  AwgServer._(this.version);

  static Future<AwgServer> start(
    String version, {
    Map<String, List<int>> files = const {},
  }) async {
    final server = AwgServer._(version);
    final folder = await Directory.systemTemp.createTemp('awg_server');
    addTearDown(() => folder.delete(recursive: true));
    for (final MapEntry(key: name, value: bytes) in files.entries) {
      await File('${folder.path}/$name').writeAsBytes(bytes);
    }
    await server._run(folder.path);
    return server;
  }

  static const address = '203.0.113.1';

  /// Where the file [name] is, which takes [seconds] to come.
  static String fileUrl(String name, {int seconds = 0}) =>
      'http://$address/$name?seconds=$seconds';

  final String version;

  /// The client's config, with keys made for this run.
  late final String conf;

  /// Every datagram that came, in hex.
  final datagrams = <String>[];

  /// The files that were given whole, by their names.
  final given = <String>[];

  String get page => 'from the server of $version';

  Future<void> _run(String folder) async {
    final program = await Process.start(Platform.environment['AWG_SERVER']!, [
      '-datagrams',
      '-files',
      folder,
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
          if (line.startsWith('gave ')) {
            given.add(line.substring('gave '.length));
          } else if (serves) {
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
