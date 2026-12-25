// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:collection/collection.dart';

/// The names a [FakeVlessServer] answers, on port 80. Neither is anywhere else,
/// so a page that opens has come through the tunnel.
const siteBehindServer = 'a-site.glitch.test';
const pingBehindServer = 'ping.glitch.test';

/// A VLESS server for a session with no provider behind it, on loopback unless
/// it is started at another address of this computer. It is
/// the whole internet of that session: [siteBehindServer] gives [page],
/// [pingBehindServer] an empty answer, and every other connection is closed.
/// While it does not answer, it takes connections and stays silent. [page] asked
/// for at `/stay` goes on, a dot at a time, for as long as its session lives.
class FakeVlessServer {
  FakeVlessServer._(this._server, this.name, this._userId, this._onAsked) {
    _server.listen((client) => unawaited(_serve(client)));
  }

  /// [port] and [userId] make it the server an earlier process of the test had,
  /// for an app that kept its link.
  static Future<FakeVlessServer> start({
    required String name,
    int port = 0,
    List<int>? userId,
    void Function(String place)? onAsked,
    InternetAddress? address,
  }) async {
    final source = Random.secure();
    return FakeVlessServer._(
      await ServerSocket.bind(address ?? InternetAddress.loopbackIPv4, port),
      name,
      Uint8List.fromList(
        userId ?? [for (var i = 0; i < 16; i++) source.nextInt(256)],
      ),
      onAsked,
    );
  }

  final ServerSocket _server;
  final String name;
  final Uint8List _userId;
  final void Function(String place)? _onAsked;

  /// What is asked while this is false is never answered, also once the server
  /// is back.
  var answers = true;

  /// What the tunnel asked for, as `host:port`, in order.
  final List<String> asked = [];

  /// Names this server, not another of the same [name], and what it was asked
  /// for.
  String get page => '$name, $_id, gave $siteBehindServer:80';

  String get _id {
    final id =
        _userId.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    final parts = [
      id.substring(0, 8),
      id.substring(8, 12),
      id.substring(12, 16),
      id.substring(16, 20),
      id.substring(20),
    ];
    return parts.join('-');
  }

  String get link =>
      'vless://$_id@${_server.address.address}:${_server.port}'
      '?type=tcp&security=none&encryption=none#${Uri.encodeComponent(name)}';

  Future<void> close() => _server.close();

  Future<void> _serve(Socket client) async {
    final incoming = _ByteReader(client);
    try {
      final (host, port) = await _readRequest(incoming);
      asked.add('$host:$port');
      _onAsked?.call('$host:$port');
      if (!answers) return await incoming.readToEnd();
      final answer = switch ((host, port)) {
        (siteBehindServer, 80) => _httpAnswer('200 OK', page),
        (pingBehindServer, 80) => _httpAnswer('204 No Content', ''),
        _ => null,
      };
      if (answer == null) return;
      // The answer's header: version 0, nothing added.
      client.add(const [0, 0]);
      final request = await incoming.readThrough(ascii.encode('\r\n\r\n'));
      if (request.startsWith('GET /stay ')) return await _stay(client);
      client.add(answer);
      await client.flush();
      await client.close();
    } on Exception {
      // Either end closing its connection ends this one.
    } finally {
      client.destroy();
    }
  }

  Future<void> _stay(Socket client) async {
    client.write('HTTP/1.1 200 OK\r\nConnection: close\r\n\r\n$page');
    // Ends when a write finds the connection gone.
    while (true) {
      client.write('.');
      await client.flush();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  List<int> _httpAnswer(String status, String body) {
    final bytes = utf8.encode(body);
    return [
      ...ascii.encode(
        'HTTP/1.1 $status\r\nContent-Type: text/plain; charset=utf-8\r\n'
        'Content-Length: ${bytes.length}\r\nConnection: close\r\n\r\n',
      ),
      ...bytes,
    ];
  }

  Future<(String host, int port)> _readRequest(_ByteReader incoming) async {
    await incoming.read(1);
    final sentId = await incoming.read(_userId.length);
    if (!_sameBytes(sentId, _userId)) {
      throw const FormatException('unknown user');
    }
    await incoming.read((await incoming.read(1)).single);
    // The command: 3 is a multiplexed connection, which names no host.
    if ((await incoming.read(1)).single == 3) return ('multiplexed', 0);
    final [high, low] = await incoming.read(2);
    final host = switch ((await incoming.read(1)).single) {
      1 => InternetAddress.fromRawAddress(await incoming.read(4)).address,
      2 => utf8.decode(await incoming.read((await incoming.read(1)).single)),
      _ => InternetAddress.fromRawAddress(await incoming.read(16)).address,
    };
    return (host, high << 8 | low);
  }
}

final _sameBytes = const ListEquality<int>().equals;

class _ByteReader {
  _ByteReader(Stream<Uint8List> stream) : _chunks = StreamIterator(stream);

  final StreamIterator<Uint8List> _chunks;
  var _held = Uint8List(0);

  Future<Uint8List> read(int count) async {
    while (_held.length < count) {
      if (!await _chunks.moveNext()) throw const FormatException('cut short');
      _held = Uint8List.fromList([..._held, ..._chunks.current]);
    }
    final taken = Uint8List.sublistView(_held, 0, count);
    _held = Uint8List.sublistView(_held, count);
    return taken;
  }

  Future<void> readToEnd() async {
    while (await _chunks.moveNext()) {}
  }

  Future<String> readThrough(List<int> ending) async {
    final taken = <int>[];
    while (taken.length < ending.length ||
        !_sameBytes(taken.sublist(taken.length - ending.length), ending)) {
      taken.add((await read(1)).single);
    }
    return latin1.decode(taken);
  }
}
