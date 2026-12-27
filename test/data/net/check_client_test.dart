// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/check_addresses.dart';
import 'package:glitch/data/net/check_client.dart';
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/data/vpn/server_relay.dart';

/// A SOCKS5 listener on loopback standing in for a relay. Every target it is
/// asked for is written to [requested]; it answers [replyCode] when that is
/// set, and otherwise connects the client to [upstream], whatever the target.
class _Relay {
  _Relay(this._server, this.upstream, this.replyCode) {
    _server.listen(_serve);
  }

  static Future<_Relay> start({HttpServer? upstream, int? replyCode}) async =>
      _Relay(
        await ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
        upstream,
        replyCode,
      );

  final ServerSocket _server;
  final HttpServer? upstream;
  final int? replyCode;
  final requested = <String>[];

  ServerRelay get relay => ServerRelay(
    address: 'socks5://user:password@127.0.0.1:${_server.port}',
    close: () async {},
  );

  Future<void> close() => _server.close();

  Future<void> _serve(Socket client) async {
    final inbox = <int>[];
    var wake = Completer<void>();
    Socket? target;
    client.listen(
      (chunk) {
        final forward = target;
        if (forward != null) {
          forward.add(chunk);
          return;
        }
        inbox.addAll(chunk);
        if (!wake.isCompleted) wake.complete();
      },
      onDone: () {
        target?.close();
        if (!wake.isCompleted) wake.complete();
      },
      onError: (_) {},
    );
    Future<List<int>> take(int count) async {
      while (inbox.length < count) {
        wake = Completer<void>();
        await wake.future;
      }
      final taken = inbox.sublist(0, count);
      inbox.removeRange(0, count);
      return taken;
    }

    final greeting = await take(2);
    await take(greeting[1]);
    client.add([5, 2]);
    await take(1);
    final userLength = (await take(1))[0];
    await take(userLength);
    final passwordLength = (await take(1))[0];
    await take(passwordLength);
    client.add([1, 0]);
    final head = await take(4);
    final host = switch (head[3]) {
      3 => utf8.decode(await take((await take(1))[0])),
      _ => (await take(4)).join('.'),
    };
    final port = await take(2);
    requested.add('$host:${port[0] << 8 | port[1]}');

    final code = replyCode;
    if (code != null) {
      client.add([5, code, 0, 1, 0, 0, 0, 0, 0, 0]);
      await client.close();
      return;
    }
    final upstreamSocket = await Socket.connect(
      InternetAddress.loopbackIPv4,
      upstream!.port,
    );
    target = upstreamSocket;
    client.add([5, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
    unawaited(client.addStream(upstreamSocket).whenComplete(client.close));
  }
}

void main() {
  final closers = <Future<void> Function()>[];
  tearDown(() async {
    for (final close in closers) {
      await close();
    }
    closers.clear();
  });

  Future<HttpServer> upstream(void Function(HttpRequest request) handle) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(handle);
    closers.add(() => server.close(force: true));
    return server;
  }

  Future<_Relay> relayTo(HttpServer? server, {int? replyCode}) async {
    final relay = await _Relay.start(upstream: server, replyCode: replyCode);
    closers.add(relay.close);
    return relay;
  }

  CheckClient newClient({Duration timeout = const Duration(seconds: 5)}) {
    final client = CheckClient(timeout: timeout);
    closers.add(() async => client.close());
    return client;
  }

  group('a check', () {
    test(
      'reports the status and the time of a GET through the relay',
      () async {
        final server = await upstream((request) {
          request.response
            ..statusCode = 204
            ..close();
        });
        final relay = await relayTo(server);

        final outcome = await newClient().get(
          'http://check.example.com/generate_204',
          through: relay.relay,
        );

        expect(outcome.result.status, 204);
        expect(outcome.result.passed, isTrue);
        expect(outcome.result.milliseconds, isNotNull);
        expect(outcome.connectMilliseconds, isNotNull);
        expect(
          outcome.connectMilliseconds,
          lessThanOrEqualTo(outcome.result.milliseconds!),
        );
        expect(relay.requested, ['check.example.com:80']);
      },
    );

    test(
      'times connect to the response headers, not the SOCKS reply',
      () async {
        final server = await upstream((request) async {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          request.response.close();
        });
        final relay = await relayTo(server);

        final outcome = await newClient().get(
          'http://check.example.com/',
          through: relay.relay,
        );

        expect(outcome.connectMilliseconds, greaterThanOrEqualTo(250));
      },
    );

    test('sends the fixed user agent and no cookie or login', () async {
      HttpHeaders? seen;
      final server = await upstream((request) {
        seen = request.headers;
        request.response.close();
      });
      final relay = await relayTo(server);

      await newClient().get('http://check.example.com/', through: relay.relay);

      expect(seen!.value(HttpHeaders.userAgentHeader), CheckClient.userAgent);
      expect(seen!.value(HttpHeaders.cookieHeader), isNull);
      expect(seen!.value(HttpHeaders.authorizationHeader), isNull);
    });

    test('keeps the body of an IP literal and nothing else', () async {
      final server = await upstream((request) {
        request.response
          ..write('203.0.113.7\n')
          ..close();
      });
      final relay = await relayTo(server);

      final outcome = await newClient().get(
        'http://echo.example.com/',
        through: relay.relay,
      );

      expect(outcome.exitAddress, '203.0.113.7');
    });

    test('keeps an IPv6 literal too', () async {
      final server = await upstream((request) {
        request.response
          ..write('2001:db8::7')
          ..close();
      });
      final relay = await relayTo(server);

      final outcome = await newClient().get(
        'http://echo.example.com/',
        through: relay.relay,
      );

      expect(outcome.exitAddress, '2001:db8::7');
    });

    test('drops a body that is not an address', () async {
      final server = await upstream((request) {
        request.response
          ..write('<html>sign in to the network</html>')
          ..close();
      });
      final relay = await relayTo(server);

      final outcome = await newClient().get(
        'http://check.example.com/',
        through: relay.relay,
      );

      expect(outcome.exitAddress, isNull);
      expect(outcome.result.status, 200);
    });

    test('drops a body longer than 64 bytes, an address or not', () async {
      final server = await upstream((request) {
        request.response
          ..write('203.0.113.7${' ' * 80}')
          ..close();
      });
      final relay = await relayTo(server);

      final outcome = await newClient().get(
        'http://echo.example.com/',
        through: relay.relay,
      );

      expect(outcome.exitAddress, isNull);
    });
  });

  group('a redirect', () {
    /// What a check of [address] comes to when the site answers [status] with
    /// [location], having been asked once and nothing else asked.
    Future<CheckResult> answeredWith(
      String address, {
      int status = 301,
      List<String> location = const [],
    }) async {
      var requests = 0;
      final server = await upstream((request) {
        requests++;
        request.response.statusCode = status;
        request.response.headers.noFolding(HttpHeaders.locationHeader);
        for (final value in location) {
          request.response.headers.add(HttpHeaders.locationHeader, value);
        }
        request.response.close();
      });
      final relay = await relayTo(server);

      final outcome = await newClient().get(address, through: relay.relay);

      expect(requests, 1);
      expect(relay.requested, ['${Uri.parse(address).host}:80']);
      expect(outcome.result.failure, isNull);
      expect(outcome.result.status, status);
      return outcome.result;
    }

    for (final (where, location) in [
      ('its full name', 'https://www.example.com/'),
      ('a path of its own', '/home'),
      ('another site', 'https://other.example.net/'),
      ('plain HTTP', 'http://www.example.com/'),
      ('itself', 'http://example.com/'),
    ]) {
      test('of an added site to $where passes and is not followed', () async {
        final result = await answeredWith(
          'http://example.com/',
          location: [location],
        );

        expect(result.passed, isTrue);
      });
    }

    for (final location in [
      'http://192.168.1.1/login',
      'http://127.0.0.1/',
      'http://[::1]/',
      'http://router/',
      '//10.0.0.1/',
      'intent://example.com/',
    ]) {
      test('of an added site to $location does not pass', () async {
        final result = await answeredWith(
          'http://example.com/',
          location: [location],
        );

        expect(result.passed, isFalse);
      });
    }

    test('that names no single address does not pass', () async {
      for (final location in [
        <String>[],
        ['http://[x'],
        ['https://www.example.com/', 'http://192.168.1.1/'],
      ]) {
        final result = await answeredWith(
          'http://example.com/',
          location: location,
        );

        expect(result.passed, isFalse, reason: '$location');
      }
    });

    /// Whether a check passes when the site sends [location] as these bytes.
    Future<bool> passesWithField(String location) async {
      final server = await upstream((request) async {
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.add(
          utf8.encode(
            'HTTP/1.1 302 Found\r\nLocation: $location\r\n'
            'Content-Length: 0\r\n\r\n',
          ),
        );
        await socket.close();
      });
      final relay = await relayTo(server);

      final outcome = await newClient().get(
        'http://example.com/',
        through: relay.relay,
      );

      expect(outcome.result.status, 302);
      expect(relay.requested, ['example.com:80']);
      return outcome.result.passed;
    }

    for (final (what, location) in [
      ('is blank', ''),
      ('holds two addresses', 'https://www.example.com/, http://192.168.1.1/'),
      ('names a port out of range', 'https://www.example.com:70000/'),
      ('names port zero', 'https://www.example.com:0/'),
      (
        'names a host longer than the relay takes',
        'https://${'a.' * 125}example.com/',
      ),
    ]) {
      test('whose Location $what does not pass', () async {
        expect(await passesWithField(location), isFalse);
      });
    }

    for (final (what, location) in [
      ('a comma in its path', 'https://www.example.com/a,b'),
      ('a relative path', 'home'),
      ('a path in unescaped UTF-8', '/страница'),
      ('a port of its own', 'https://www.example.com:8443/'),
    ]) {
      test('whose Location has $what passes', () async {
        expect(await passesWithField(location), isTrue);
      });
    }

    test('is not what a 304 is', () async {
      final result = await answeredWith(
        'http://example.com/',
        status: 304,
        location: ['https://www.example.com/'],
      );

      expect(result.passed, isFalse);
    });

    for (final address in [
      ...defaultCheckAddresses.where(
        (address) => address.startsWith('http://'),
      ),
      'http://captive.apple.com/hotspot-detect.html#top',
    ]) {
      test("of the app's own $address does not pass", () async {
        final result = await answeredWith(
          address,
          status: 302,
          location: ['https://www.example.com/'],
        );

        expect(result.passed, isFalse);
      });
    }
  });

  group('an address the user typed', () {
    for (final address in [
      'http://127.0.0.1/',
      'http://localhost/x',
      'http://192.168.1.1/',
      'http://[::1]/',
      'http://printer.local/',
      'http://router/',
    ]) {
      test('$address is refused before the relay is asked', () async {
        final relay = await relayTo(null);

        final outcome = await newClient().get(address, through: relay.relay);

        expect(outcome.result.failure?.kind, DiagnosticFailureKind.other);
        expect(outcome.result.failure?.code, 'local_address');
        expect(relay.requested, isEmpty);
      });
    }

    test('that is not a web address is refused', () async {
      final relay = await relayTo(null);

      final outcome = await newClient().get(
        'ftp://files.example.com/',
        through: relay.relay,
      );

      expect(outcome.result.failure?.code, 'address');
      expect(relay.requested, isEmpty);
    });
  });

  group('an address with userinfo', () {
    for (final address in [
      'https://user:secret@example.com/',
      'https://user@example.com/',
    ]) {
      test('$address is refused before the relay is asked', () async {
        final relay = await relayTo(null);

        final outcome = await newClient().get(address, through: relay.relay);

        expect(outcome.result.failure?.code, 'address');
        expect(relay.requested, isEmpty);
      });
    }
  });

  group('a failed check', () {
    test('is a timeout when nothing answers in time', () async {
      final server = await upstream((request) {});
      final relay = await relayTo(server);

      final outcome = await newClient(
        timeout: const Duration(milliseconds: 200),
      ).get('http://check.example.com/', through: relay.relay);

      expect(outcome.result.failure?.kind, DiagnosticFailureKind.timedOut);
      expect(outcome.result.status, isNull);
    });

    test('is refused when the server refuses the connection', () async {
      final relay = await relayTo(null, replyCode: 5);

      final outcome = await newClient().get(
        'http://check.example.com/',
        through: relay.relay,
      );

      expect(outcome.result.failure?.kind, DiagnosticFailureKind.refused);
      expect(outcome.connectMilliseconds, isNull);
    });

    test('is unreachable when the server cannot reach the target', () async {
      final relay = await relayTo(null, replyCode: 4);

      final outcome = await newClient().get(
        'http://check.example.com/',
        through: relay.relay,
      );

      expect(outcome.result.failure?.kind, DiagnosticFailureKind.unreachable);
    });

    test('is closed when the target hangs up without an answer', () async {
      final server = await upstream((request) {
        request.response.detachSocket().then((socket) => socket.destroy());
      });
      final relay = await relayTo(server);

      final outcome = await newClient().get(
        'http://check.example.com/',
        through: relay.relay,
      );

      expect(outcome.result.failure?.kind, DiagnosticFailureKind.closed);
      expect(outcome.connectMilliseconds, isNull);
    });

    test(
      'is a failure of its own when the relay address reads as none',
      () async {
        final outcome = await newClient().get(
          'http://check.example.com/',
          through: ServerRelay(address: 'not an address', close: () async {}),
        );

        expect(outcome.result.failure?.kind, DiagnosticFailureKind.other);
        expect(outcome.result.failure?.code, 'relay');
      },
    );
  });
}
