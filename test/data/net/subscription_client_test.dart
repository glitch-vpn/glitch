// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_routes.dart';

import '../../support/fake_transport.dart';

/// Headers dart:io adds on its own. The contract lists three of ours and
/// nothing else, so the assertion is what may appear rather than what may not.
const _protocolHeaders = [
  'host',
  'accept-encoding',
  'content-length',
  'connection',
  'transfer-encoding',
];

/// Resolves every host to the loopback server listening on the port it names.
/// The address checks read the URL rather than what it resolves to, so an origin
/// they call public is one this machine cannot listen on — and `127.0.0.1` as
/// the origin permits the very hop under test.
class _LoopbackNames extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..connectionFactory =
            (url, proxyHost, proxyPort) =>
                Socket.startConnect(InternetAddress.loopbackIPv4, url.port);
}

void main() {
  final servers = <HttpServer>[];
  final transports = <HttpSubscriptionTransport>[];

  Future<HttpServer> serve(
    void Function(HttpRequest request) handle, {
    String host = '127.0.0.1',
  }) async {
    final server = await HttpServer.bind(host, 0);
    server.listen(handle);
    servers.add(server);
    return server;
  }

  Uri urlOf(HttpServer server, [String path = '/sub']) =>
      Uri.parse('http://${server.address.host}:${server.port}$path');

  Future<HttpServer> redirectingTo(String location) => serve((request) {
    request.response
      ..statusCode = HttpStatus.movedTemporarily
      ..headers.set(HttpHeaders.locationHeader, location)
      ..close();
  });

  /// An address on a host the policy reads as public, answered by a loopback
  /// server all the same: the checks read the URL rather than what it resolves
  /// to, and a public origin is what makes a hop into the loopback range a hop
  /// the transport must refuse.
  Uri publicOrigin(HttpServer server) =>
      Uri.parse('http://panel.example.com:${server.port}/sub');

  HttpSubscriptionTransport transport({
    String version = '9.9.9',
    String? platform = 'testos',
    Duration stallTimeout = const Duration(seconds: 10),
    Duration totalTimeout = const Duration(minutes: 5),
    int maximumBodyBytes = 8 * 1024 * 1024,
  }) {
    final client = HttpSubscriptionTransport(
      version: version,
      platform: platform,
      stallTimeout: stallTimeout,
      totalTimeout: totalTimeout,
      maximumBodyBytes: maximumBodyBytes,
    );
    transports.add(client);
    return client;
  }

  Map<String, List<String>> captureOf(HttpRequest request) {
    final headers = <String, List<String>>{};
    request.headers.forEach((name, values) => headers[name] = values);
    return headers;
  }

  /// Installed before the transport is built: it reads the override once, when
  /// its client is constructed.
  void resolveHostsToLoopback() {
    HttpOverrides.global = _LoopbackNames();
    addTearDown(() => HttpOverrides.global = null);
  }

  tearDown(() async {
    for (final client in transports) {
      client.close();
    }
    transports.clear();
    for (final server in servers) {
      await server.close(force: true);
    }
    servers.clear();
  });

  test(
    'a provider without a length can finish a list with the last chunk',
    () async {
      for (final complete in [false, true]) {
        final server = await serve((request) async {
          final socket = await request.response.detachSocket(
            writeHeaders: false,
          );
          socket.add(
            ascii.encode(
              'HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n4\r\nlist\r\n',
            ),
          );
          if (complete) socket.add(ascii.encode('0\r\n\r\n'));
          await socket.close();
        });
        final answer = await transport().getForUser(urlOf(server));
        if (complete) {
          expect(answer.text, 'list');
        } else {
          expect(answer.status, isA<TransportFailed>());
          expect(answer.body, isEmpty);
        }
      }
    },
  );

  group('the request', () {
    test('names the app, its version and the platform', () async {
      late Map<String, List<String>> sent;
      final server = await serve((request) {
        sent = captureOf(request);
        request.response
          ..write('vless://token@example.com:443')
          ..close();
      });

      await transport().getForUser(urlOf(server));

      expect(sent['user-agent'], ['Glitch/9.9.9 (testos)']);
    });

    test('takes the platform from the host when none is given', () async {
      late Map<String, List<String>> sent;
      final server = await serve((request) {
        sent = captureOf(request);
        request.response.close();
      });

      await transport(
        version: '1.2.3',
        platform: null,
      ).getForUser(urlOf(server));

      expect(sent['user-agent'], [
        'Glitch/1.2.3 (${Platform.operatingSystem})',
      ]);
    });

    test('accepts anything and says nothing about the device', () async {
      late Map<String, List<String>> sent;
      final server = await serve((request) {
        sent = captureOf(request);
        request.response.close();
      });

      await transport().getForUser(urlOf(server));

      expect(sent['accept'], ['*/*']);
      expect(
        sent.keys.where(
          (name) => !_protocolHeaders.contains(name) && name != 'user-agent',
        ),
        ['accept'],
      );
    });

    test('carries no identifier unless one is passed', () async {
      late Map<String, List<String>> sent;
      final server = await serve((request) {
        sent = captureOf(request);
        request.response.close();
      });

      await transport().getForUser(urlOf(server));

      expect(sent.containsKey('x-hwid'), isFalse);
    });

    test('carries the identifier it is given', () async {
      late Map<String, List<String>> sent;
      final server = await serve((request) {
        sent = captureOf(request);
        request.response.close();
      });

      await transport().getForUser(
        urlOf(server),
        hwid: '8f14e45f-ea2c-4f9c-b1ab-6c5f4d2e7a13',
      );

      expect(sent['x-hwid'], ['8f14e45f-ea2c-4f9c-b1ab-6c5f4d2e7a13']);
    });
  });

  group('a conditional fetch', () {
    test('sends both validators exactly as they were stored', () async {
      late Map<String, List<String>> sent;
      final server = await serve((request) {
        sent = captureOf(request);
        request.response
          ..statusCode = HttpStatus.notModified
          ..close();
      });

      await transport().getForUser(
        urlOf(server),
        etag: 'W/"33a64df5"',
        lastModified: 'Wed, 21 Oct 2026 07:28:00 GMT',
      );

      expect(sent['if-none-match'], ['W/"33a64df5"']);
      expect(sent['if-modified-since'], ['Wed, 21 Oct 2026 07:28:00 GMT']);
    });

    test('surfaces an unchanged subscription as 304', () async {
      final server = await serve((request) {
        request.response
          ..statusCode = HttpStatus.notModified
          ..close();
      });

      final response = await transport().getForUser(
        urlOf(server),
        etag: '"abc"',
      );

      expect(response.status, isA<StatusCode>());
      expect((response.status as StatusCode).value, 304);
      expect(response.body, isEmpty);
    });

    test('hands back the validators the response carried', () async {
      final server = await serve((request) {
        request.response.headers
          ..set(HttpHeaders.etagHeader, '"33a64df5"')
          ..set(
            HttpHeaders.lastModifiedHeader,
            'Wed, 21 Oct 2026 07:28:00 GMT',
          );
        request.response
          ..write('vless://token@example.com:443')
          ..close();
      });

      final response = await transport().getForUser(urlOf(server));

      expect(response.etag, '"33a64df5"');
      expect(response.lastModified, 'Wed, 21 Oct 2026 07:28:00 GMT');
    });
  });

  group('redirects', () {
    test('the target cannot set validators for the original path', () async {
      final server = await serve((request) {
        if (request.uri.path == '/sub') {
          request.response.redirect(Uri.parse('/next'));
          return;
        }
        request.response.headers
          ..set(HttpHeaders.etagHeader, '"1"')
          ..set(
            HttpHeaders.lastModifiedHeader,
            'Wed, 21 Oct 2026 07:28:00 GMT',
          );
        request.response
          ..write('list')
          ..close();
      });
      final response = await transport().getForUser(urlOf(server, '/sub'));
      expect(response.body, utf8.encode('list'));
      expect(response.etag, isNull);
      expect(response.lastModified, isNull);
    });

    Future<HttpServer> chainOf(int hops) => serve((request) {
      final hop = int.parse(request.uri.pathSegments.last);
      if (hop < hops) {
        request.response.redirect(
          Uri.parse('/hop/${hop + 1}'),
          status: HttpStatus.movedTemporarily,
        );
        return;
      }
      request.response
        ..write('vless://token@example.com:443')
        ..close();
    });

    test('are followed for five hops', () async {
      final server = await chainOf(5);

      final response = await transport().getForUser(urlOf(server, '/hop/0'));

      expect((response.status as StatusCode).value, 200);
      expect(response.body, utf8.encode('vless://token@example.com:443'));
    });

    test('give up on the sixth', () async {
      final server = await chainOf(6);

      final response = await transport().getForUser(urlOf(server, '/hop/0'));

      expect(response.status, isA<TransportFailed>());
    });

    test(
      'reach another host, and the address they end on is not reported',
      () async {
        final elsewhere = await serve((request) {
          request.response
            ..write('vless://token@elsewhere.example.com:443')
            ..close();
        }, host: 'localhost');
        final server = await serve((request) {
          request.response.redirect(
            urlOf(elsewhere),
            status: HttpStatus.movedPermanently,
          );
        });

        expect(urlOf(elsewhere).host, isNot(urlOf(server).host));

        final response = await transport().getForUser(urlOf(server));

        expect(
          response.body,
          utf8.encode('vless://token@elsewhere.example.com:443'),
        );
        expect('$response', isNot(contains(urlOf(elsewhere).host)));
        expect('$response', isNot(contains('${elsewhere.port}')));
      },
    );

    test('keep the app named on the host they land on', () async {
      late Map<String, List<String>> sent;
      final elsewhere = await serve((request) {
        sent = captureOf(request);
        request.response.close();
      }, host: 'localhost');
      final server = await serve((request) {
        request.response.redirect(
          urlOf(elsewhere),
          status: HttpStatus.movedPermanently,
        );
      });

      expect(urlOf(elsewhere).host, isNot(urlOf(server).host));

      await transport().getForUser(urlOf(server), hwid: 'a-b-c');

      expect(sent['user-agent'], ['Glitch/9.9.9 (testos)']);
      expect(sent['x-hwid'], ['a-b-c']);
    });

    test(
      'are still followed between two hosts neither of which is local',
      () async {
        resolveHostsToLoopback();
        final mirror = await serve((request) {
          request.response
            ..write('vless://token@mirror.example.com:443')
            ..close();
        });
        final server = await redirectingTo(
          'http://mirror.example.com:${mirror.port}/sub',
        );

        final response = await transport().getForUser(publicOrigin(server));

        expect(
          response.body,
          utf8.encode('vless://token@mirror.example.com:443'),
        );
      },
    );

    test('a Location off http(s) is refused rather than followed', () async {
      final client = transport();
      for (final location in const [
        'ftp://example.com/servers.txt',
        'file:///etc/passwd',
        'data:text/plain,vless://x',
      ]) {
        final server = await redirectingTo(location);

        final response = await client.getForUser(urlOf(server));

        expect(response.status, isA<TransportFailed>(), reason: location);
      }
    });
  });

  group('a 303', () {
    Future<HttpServer> seeOtherTo(String location) => serve((request) {
      request.response
        ..statusCode = HttpStatus.seeOther
        ..headers.set(HttpHeaders.locationHeader, location)
        ..close();
    });

    test('is followed as a GET', () async {
      late String method;
      final target = await serve((request) {
        method = request.method;
        request.response
          ..write('vless://token@example.com:443')
          ..close();
      });
      final server = await seeOtherTo(urlOf(target, '/moved').toString());

      final response = await transport().getForUser(urlOf(server));

      expect(method, 'GET');
      expect(response.body, utf8.encode('vless://token@example.com:443'));
    });

    test('is refused when it lands off http(s)', () async {
      final server = await seeOtherTo('ftp://example.com/servers.txt');

      final response = await transport().getForUser(urlOf(server));

      expect(response.status, isA<TransportFailed>());
    });

    test(
      "is refused into the user's own network from a public origin",
      () async {
        resolveHostsToLoopback();
        var dialled = 0;
        final inside = await serve((request) {
          dialled++;
          request.response.close();
        });
        final server = await seeOtherTo(
          'http://192.168.13.7:${inside.port}/moved',
        );

        final response = await transport().getForUser(publicOrigin(server));

        expect(response.status, isA<TransportFailed>());
        expect(dialled, isZero);
      },
    );
  });

  group("a redirect into the user's own network", () {
    test('is refused when the subscription came from a public host', () async {
      resolveHostsToLoopback();
      final inside = await serve((request) {
        request.response
          ..write('vless://token@inside.example.com:443')
          ..close();
      });
      final server = await redirectingTo(urlOf(inside, '/moved').toString());

      final response = await transport().getForUser(publicOrigin(server));

      expect(response.status, isA<TransportFailed>());
    });

    test('leaves the address it named undialled', () async {
      resolveHostsToLoopback();
      var dialled = 0;
      final inside = await serve((request) {
        dialled++;
        request.response.close();
      });
      final server = await redirectingTo(
        'http://192.168.13.7:${inside.port}/moved',
      );

      await transport().getForUser(publicOrigin(server));

      expect(dialled, isZero);
    });

    test(
      'is followed when the subscription is served from there too',
      () async {
        final inside = await serve((request) {
          request.response
            ..write('vless://token@inside.example.com:443')
            ..close();
        });
        final server = await redirectingTo(urlOf(inside, '/moved').toString());

        final response = await transport().getForUser(urlOf(server));

        expect(
          response.body,
          utf8.encode('vless://token@inside.example.com:443'),
        );
      },
    );
  });

  group('the hops a response reports', () {
    test('are all on the user network when every one is', () async {
      final inside = await serve((request) => request.response.close());
      final server = await redirectingTo(urlOf(inside, '/moved').toString());

      final response = await transport().getForUser(urlOf(server));

      expect(response.everyHopOnUsersNetwork, isTrue);
      expect(response.anyHopHttps, isFalse);
    });

    test('are not all on it when a local host redirected out', () async {
      resolveHostsToLoopback();
      final outside = await serve((request) => request.response.close());
      final server = await redirectingTo(
        'http://panel.example.com:${outside.port}/moved',
      );

      final response = await transport().getForUser(urlOf(server));

      expect(response.status, isA<StatusCode>());
      expect(response.everyHopOnUsersNetwork, isFalse);
    });

    test('are not all on it when a public host redirected in', () async {
      resolveHostsToLoopback();
      final server = await redirectingTo('http://192.168.13.7:1/moved');

      final response = await transport().getForUser(publicOrigin(server));

      expect(response.status, isA<TransportFailed>());
      expect(response.everyHopOnUsersNetwork, isFalse);
    });
  });

  group('a body past the size cap', () {
    test('is told as an answer that is too large', () async {
      final server = await serve((request) {
        request.response
          ..add(List.filled(64 * 1024, 0x61))
          ..close();
      });

      final response = await transport(
        maximumBodyBytes: 4096,
      ).getForUser(urlOf(server));

      expect(response.status, isA<AnswerTooLarge>());
    });

    test('a body up to the cap is delivered whole', () async {
      final server = await serve((request) {
        request.response
          ..add(List.filled(4096, 0x61))
          ..close();
      });

      final response = await transport(
        maximumBodyBytes: 4096,
      ).getForUser(urlOf(server));

      expect((response.status as StatusCode).value, 200);
      expect(response.body, hasLength(4096));
    });
  });

  group('a fetch that produces nothing', () {
    test('is abandoned when no response ever starts', () async {
      final server = await serve((request) {});

      final response = await transport(
        stallTimeout: const Duration(milliseconds: 150),
      ).getForUser(urlOf(server));

      expect(response.status, isA<TransportFailed>());
      expect(
        (response.status as TransportFailed).failure,
        TransportFailure.timeout,
      );
    });

    test('is abandoned when the body stops part way', () async {
      final server = await serve((request) async {
        request.response.write('#profile-title: half a subscription\n');
        await request.response.flush();
      });

      final response = await transport(
        stallTimeout: const Duration(milliseconds: 150),
      ).getForUser(urlOf(server));

      expect(
        (response.status as TransportFailed).failure,
        TransportFailure.timeout,
      );
    });

    test('is abandoned when a body drips forever', () async {
      Timer? drip;
      final server = await serve((request) {
        drip = Timer.periodic(const Duration(milliseconds: 10), (timer) async {
          try {
            request.response.write('.');
            await request.response.flush();
          } on Object {
            timer.cancel();
          }
        });
      });
      addTearDown(() => drip?.cancel());

      final elapsed = Stopwatch()..start();
      final response = await transport(
        stallTimeout: const Duration(seconds: 5),
        totalTimeout: const Duration(milliseconds: 300),
      ).getForUser(urlOf(server));

      expect(
        (response.status as TransportFailed).failure,
        TransportFailure.timeout,
      );
      // A drip either side of the stall timeout never stalls, so this can only
      // have been the guard on the whole read.
      expect(elapsed.elapsed, lessThan(const Duration(seconds: 3)));
    });

    test('reports a refused connection rather than throwing', () async {
      final closed = await HttpServer.bind('127.0.0.1', 0);
      final url = urlOf(closed);
      await closed.close(force: true);

      final response = await transport().getForUser(url);

      expect(response.status, isA<TransportFailed>());
    });
  });

  group('a Retry-After header', () {
    test('is read as seconds', () async {
      final server = await serve((request) {
        request.response
          ..statusCode = HttpStatus.tooManyRequests
          ..headers.set(HttpHeaders.retryAfterHeader, '120')
          ..close();
      });

      final response = await transport().getForUser(urlOf(server));

      expect(response.retryAfter, const Duration(seconds: 120));
    });

    test('is read as a date', () async {
      final server = await serve((request) {
        request.response
          ..statusCode = HttpStatus.serviceUnavailable
          ..headers.set(
            HttpHeaders.retryAfterHeader,
            HttpDate.format(DateTime.now().add(const Duration(minutes: 10))),
          )
          ..close();
      });

      final response = await transport().getForUser(urlOf(server));

      expect(response.retryAfter, isNotNull);
      expect(response.retryAfter!.inMinutes, inInclusiveRange(8, 10));
    });

    test('is absent when the response carries none', () async {
      final server = await serve((request) => request.response.close());

      expect((await transport().getForUser(urlOf(server))).retryAfter, isNull);
    });
  });

  group('the response', () {
    test('decodes its body as utf-8', () async {
      final server = await serve((request) {
        request.response
          ..write('vless://token@example.com:443#🇩🇪 Germany')
          ..close();
      });

      final response = await transport().getForUser(urlOf(server));

      expect(
        response.body,
        utf8.encode('vless://token@example.com:443#🇩🇪 Germany'),
      );
    });

    test('repeats none of the body when it is described', () async {
      final server = await serve((request) {
        request.response
          ..write('vless://6f1c-secret-token@example.com:443#Germany')
          ..close();
      });

      final response = await transport().getForUser(urlOf(server));

      expect('$response', isNot(contains('secret')));
      expect('$response', isNot(contains('vless')));
      expect('$response', contains('${response.body.length} bytes'));
    });
  });

  test('reads a header sent as UTF-8 as it was written, and any other as '
      'Latin-1', () async {
    // HttpServer takes ASCII header values only, so the bytes go out by hand.
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    server.listen((socket) async {
      await socket.first;
      socket.add([
        ...ascii.encode('HTTP/1.1 200 OK\r\n'),
        ...ascii.encode('profile-title: '),
        ...utf8.encode('Мой VPN'),
        ...ascii.encode('\r\nannounce: '),
        ...utf8.encode('Скидка — 50 %'),
        ...ascii.encode('\r\nsupport-url: '),
        ...latin1.encode('https://example.com/café'),
        ...ascii.encode('\r\netag: '),
        ...utf8.encode('"café"'),
        ...ascii.encode('\r\nlocation: '),
        ...utf8.encode('/café'),
        ...ascii.encode('\r\ncontent-length: 0\r\n'),
        ...ascii.encode('connection: close\r\n\r\n'),
      ]);
      await socket.flush();
      await socket.close();
    });

    final response = await transport().get(
      Uri.parse('http://127.0.0.1:${server.port}/sub'),
      owner: const UserOwner(),
    );

    expect(response.headers['profile-title'], 'Мой VPN');
    expect(response.headers['announce'], 'Скидка — 50 %');
    expect(response.headers['support-url'], 'https://example.com/café');
    // A validator and an address go back as they arrived.
    final asArrived = latin1.decode(utf8.encode('"café"'));
    expect(response.headers['etag'], asArrived);
    expect(response.etag, asArrived);
    expect(response.headers['location'], latin1.decode(utf8.encode('/café')));
  });
}
