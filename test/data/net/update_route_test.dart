// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/tables.dart' show UpdateRouteChoice;
import 'package:glitch/data/geo/geo_transport.dart';
import 'package:glitch/data/net/address_policy.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/routed_http_client.dart';
import 'package:glitch/data/net/socks5_connector.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_route.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:path/path.dart' as p;

import '../../support/fake_transport.dart';
import '../../support/localhost_certificate.dart';
import '../../support/results.dart';

typedef _Login = ({String user, String password});

/// Routes handed out one at a time, as the download asks for the next, with a
/// count of how many it was asked for and for whom.
class _Sequence extends UpdateRoutes {
  _Sequence(this.routes);

  final List<UpdateRoute> routes;
  final owners = <UpdateOwner>[];
  var offered = 0;

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) async* {
    owners.add(owner);
    for (final route in routes) {
      offered++;
      yield route;
    }
  }
}

/// A route the test changes between two downloads.
class _SwitchableRoutes extends UpdateRoutes {
  _SwitchableRoutes(this.route);

  UpdateRoute route;

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) =>
      Stream.value(route);
}

/// Bytes read a count at a time, then relayed.
class _Reader {
  _Reader(Socket socket) {
    _subscription = socket.listen(
      (chunk) {
        _held.add(chunk);
        _waiting?.complete();
        _waiting = null;
      },
      // A connection that was reset is done, and says so next.
      onError: (Object _) {},
      onDone: () {
        _closed = true;
        _waiting?.complete();
        _waiting = null;
      },
    );
  }

  late final StreamSubscription<Uint8List> _subscription;
  final _held = BytesBuilder();
  Completer<void>? _waiting;
  var _closed = false;

  Future<Uint8List> take(int count) async {
    while (_held.length < count) {
      if (_closed) throw StateError('closed');
      final waiting = _waiting = Completer<void>();
      await waiting.future;
    }
    final all = _held.takeBytes();
    _held.add(Uint8List.sublistView(all, count));
    return Uint8List.sublistView(all, 0, count);
  }

  void relayTo(Socket to) {
    final rest = _held.takeBytes();
    if (rest.isNotEmpty) to.add(rest);
    _subscription
      ..onData(to.add)
      ..onDone(to.destroy);
  }
}

/// A SOCKS5 proxy on the loopback that answers every name with the loopback, and
/// records the names it was asked for.
class _Socks5Proxy {
  _Socks5Proxy._(this._server, this.login);

  final ServerSocket _server;
  final _Login? login;
  final requested = <String>[];

  static Future<_Socks5Proxy> start({_Login? login}) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final proxy = _Socks5Proxy._(server, login);
    server.listen(proxy._serve);
    return proxy;
  }

  int get port => _server.port;

  Future<void> close() => _server.close();

  Future<void> _serve(Socket client) async {
    // The download may close while this still sends.
    client.done.ignore();
    final reader = _Reader(client);
    try {
      final head = await reader.take(2);
      final methods = await reader.take(head[1]);
      final wanted = login == null ? 0 : 2;
      if (!methods.contains(wanted)) {
        client.add([5, 0xff]);
        await client.close();
        return;
      }
      client.add([5, wanted]);
      if (login case final login?) {
        await reader.take(1);
        final user = utf8.decode(await reader.take((await reader.take(1))[0]));
        final password = utf8.decode(
          await reader.take((await reader.take(1))[0]),
        );
        final accepted = user == login.user && password == login.password;
        client.add([1, accepted ? 0 : 1]);
        if (!accepted) {
          await client.close();
          return;
        }
      }
      final request = await reader.take(4);
      final host = switch (request[3]) {
        3 => utf8.decode(await reader.take((await reader.take(1))[0])),
        1 => InternetAddress.fromRawAddress(await reader.take(4)).address,
        _ => throw StateError('address type'),
      };
      final portBytes = await reader.take(2);
      requested.add(host);
      final upstream = await Socket.connect(
        InternetAddress.loopbackIPv4,
        (portBytes[0] << 8) | portBytes[1],
      );
      client.add([5, 0, 0, 1, 127, 0, 0, 1, 0, 0]);
      upstream.done.ignore();
      reader.relayTo(upstream);
      // Destroying the connection would drop what it has not sent yet.
      upstream.listen(
        client.add,
        onDone: () => unawaited(client.close()),
        onError: (Object _) {},
      );
    } on Object {
      client.destroy();
    }
  }
}

/// An HTTP proxy that answers each request itself, and asks for a login first.
class _HttpProxy {
  _HttpProxy._(this._server);

  final HttpServer _server;
  final seen = <String>[];

  static Future<_HttpProxy> start({_Login? login}) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final proxy = _HttpProxy._(server);
    server.listen((request) {
      proxy.seen.add('${request.method} ${request.uri}');
      final expected =
          login == null
              ? null
              : 'Basic ${base64.encode(utf8.encode('${login.user}:${login.password}'))}';
      final given = request.headers.value('proxy-authorization');
      if (expected != null && given != expected) {
        request.response
          ..statusCode = HttpStatus.proxyAuthenticationRequired
          ..headers.set('proxy-authenticate', 'Basic realm="proxy"')
          ..close();
        return;
      }
      request.response
        ..write('through the proxy')
        ..close();
    });
    return proxy;
  }

  int get port => _server.port;

  Future<void> close() => _server.close(force: true);
}

void main() {
  final closers = <Future<void> Function()>[];
  final transports = <HttpSubscriptionTransport>[];

  tearDown(() async {
    for (final transport in transports) {
      transport.close();
    }
    transports.clear();
    for (final close in closers) {
      await close();
    }
    closers.clear();
  });

  Future<({HttpServer server, List<String> hits})> origin({
    bool secure = false,
    String body = 'origin',
  }) async {
    final hits = <String>[];
    final HttpServer server;
    if (secure) {
      server = await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        localhostServerContext(),
      );
    } else {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    }
    server.listen((request) {
      hits.add(request.headers.host ?? '');
      request.response
        ..write(body)
        ..close();
    });
    closers.add(() => server.close(force: true));
    return (server: server, hits: hits);
  }

  Future<_Socks5Proxy> socks5({_Login? login}) async {
    final proxy = await _Socks5Proxy.start(login: login);
    closers.add(proxy.close);
    return proxy;
  }

  Future<_HttpProxy> httpProxy({_Login? login}) async {
    final proxy = await _HttpProxy.start(login: login);
    closers.add(proxy.close);
    return proxy;
  }

  HttpSubscriptionTransport transportFor(
    UpdateRoutes routes, {
    Duration stallTimeout = const Duration(seconds: 2),
    Duration totalTimeout = const Duration(minutes: 5),
  }) {
    final transport = HttpSubscriptionTransport(
      version: 'test',
      routes: routes,
      stallTimeout: stallTimeout,
      totalTimeout: totalTimeout,
    );
    transports.add(transport);
    return transport;
  }

  UpdateRoutes through(String address) {
    final proxy =
        (ProxyAddress.parse(address) as Ok<ProxyAddress, Object?>).value;
    return FixedUpdateRoute(ProxiedUpdates(proxy));
  }

  Future<String> bodyOf(FetchResponse response) async {
    expect(response.status, isA<StatusCode>());
    return response.text;
  }

  group('a proxy address', () {
    ProxyAddress parsed(String text) =>
        (ProxyAddress.parse(text) as Ok<ProxyAddress, Object?>).value;

    test('keeps its login, decoded, and shows none of it', () {
      final address = parsed('socks5://me:p%40ss@10.0.0.2:1080');

      expect(address.scheme, ProxyScheme.socks5);
      expect(address.host, '10.0.0.2');
      expect(address.port, 1080);
      expect(address.user, 'me');
      expect(address.password, 'p@ss');
      expect(address.toString(), isNot(contains('p@ss')));
    });

    test('reads http and https proxies', () {
      expect(parsed('http://proxy.test:8080').scheme, ProxyScheme.http);
      expect(parsed('https://proxy.test:8443/').scheme, ProxyScheme.https);
    });

    test('refuses what is not a proxy address, and says why', () {
      ProxyAddressFailure? why(String text) => switch (ProxyAddress.parse(
        text,
      )) {
        Err(:final failure) => failure,
        Ok() => null,
      };

      expect(why(''), ProxyAddressFailure.notAnAddress);
      expect(why('proxy.test:8080'), ProxyAddressFailure.notAnAddress);
      expect(
        why('socks4://proxy.test:1080'),
        ProxyAddressFailure.unsupportedScheme,
      );
      expect(why('socks5://proxy.test'), ProxyAddressFailure.missingPort);
      expect(
        why('http://proxy.test:8080/path'),
        ProxyAddressFailure.notAnAddress,
      );
      expect(
        why('socks5://me@proxy.test:1080'),
        ProxyAddressFailure.notAnAddress,
      );
      expect(
        why('http://me:a%40b@proxy.test:8080'),
        ProxyAddressFailure.notAnAddress,
      );
    });
  });

  group('a download', () {
    test('goes out on its own when the route is direct', () async {
      final site = await origin();

      final response = await transportFor(
        const FixedUpdateRoute(DirectUpdates()),
      ).getForUser(Uri.parse('http://127.0.0.1:${site.server.port}/'));

      expect(await bodyOf(response), 'origin');
    });

    test('goes to an HTTP proxy with its login', () async {
      final proxy = await httpProxy(login: (user: 'me', password: 'pw'));
      final site = await origin();

      final response = await transportFor(
        through('http://me:pw@127.0.0.1:${proxy.port}'),
      ).getForUser(Uri.parse('http://127.0.0.1:${site.server.port}/sub'));

      expect(await bodyOf(response), 'through the proxy');
      expect(proxy.seen.single, contains('/sub'));
      expect(site.hits, isEmpty);
    });

    test('goes through a SOCKS5 proxy, which looks the name up', () async {
      final proxy = await socks5();
      final site = await origin();

      final response = await transportFor(
        through('socks5://127.0.0.1:${proxy.port}'),
      ).getForUser(Uri.parse('http://provider.test:${site.server.port}/sub'));

      expect(await bodyOf(response), 'origin');
      expect(proxy.requested, ['provider.test']);
    });

    test('presents the SOCKS5 login', () async {
      final proxy = await socks5(login: (user: 'me', password: 'p@ss'));
      final site = await origin();

      final response = await transportFor(
        through('socks5://me:p%40ss@127.0.0.1:${proxy.port}'),
      ).getForUser(Uri.parse('http://provider.test:${site.server.port}/'));

      expect(await bodyOf(response), 'origin');
    });

    test('is secured end to end through a SOCKS5 proxy', () async {
      SecurityContext.defaultContext.setTrustedCertificatesBytes(
        utf8.encode(localhostCertificate),
      );
      final proxy = await socks5();
      final site = await origin(secure: true);

      final response = await transportFor(
        through('socks5://127.0.0.1:${proxy.port}'),
      ).getForUser(Uri.parse('https://localhost:${site.server.port}/'));

      expect(await bodyOf(response), 'origin');
      expect(proxy.requested, ['localhost']);
    });

    test('carries an address on the user\'s network, and its answer is not '
        'judged as coming from there', () async {
      final proxy = await socks5();
      final site = await origin();

      final response = await transportFor(
        through('socks5://127.0.0.1:${proxy.port}'),
      ).getForUser(Uri.parse('http://192.168.1.5:${site.server.port}/sub'));

      expect(await bodyOf(response), 'origin');
      expect(proxy.requested, ['192.168.1.5']);
      expect(response.everyHopOnUsersNetwork, isFalse);
      final judged = NamingSource(
        Uri.parse('http://192.168.1.5/sub'),
        everyHopOnUsersNetwork: response.everyHopOnUsersNetwork,
        anyHopHttps: response.anyHopHttps,
      );
      expect(judged.allowsAddress(Uri.parse('http://192.168.1.1/x')), isFalse);
    });

    test('never reaches the site when the SOCKS5 login is wrong', () async {
      final proxy = await socks5(login: (user: 'me', password: 'right'));
      final site = await origin();

      final response = await transportFor(
        through('socks5://me:wrong@127.0.0.1:${proxy.port}'),
      ).getForUser(Uri.parse('http://127.0.0.1:${site.server.port}/'));

      expect(response.status, isA<TransportFailed>());
      expect(site.hits, isEmpty);
    });

    test('fails rather than going direct when the proxy is down', () async {
      final site = await origin();
      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final deadPort = closed.port;
      await closed.close();

      for (final address in [
        'socks5://127.0.0.1:$deadPort',
        'http://127.0.0.1:$deadPort',
      ]) {
        final response = await transportFor(
          through(address),
        ).getForUser(Uri.parse('http://127.0.0.1:${site.server.port}/'));

        expect(response.status, isA<TransportFailed>(), reason: address);
        expect(
          fetchFailureOf(response.status).chosenRoute,
          UpdateRouteChoice.proxy,
        );
      }
      expect(site.hits, isEmpty);
    });

    test('fails when a chosen proxy reads as none', () async {
      final site = await origin();

      final response = await transportFor(
        const FixedUpdateRoute(UnusableUpdateRoute()),
      ).getForUser(Uri.parse('http://127.0.0.1:${site.server.port}/'));

      expect(response.status, isA<TransportFailed>());
      expect(site.hits, isEmpty);
    });

    test('follows the route as it stands at the next download', () async {
      final proxy = await socks5();
      final site = await origin();
      final routes = _SwitchableRoutes(const DirectUpdates());
      final transport = transportFor(routes);
      final url = Uri.parse('http://provider.test:${site.server.port}/');

      final direct = await transport.getForUser(
        Uri.parse('http://127.0.0.1:${site.server.port}/'),
      );
      routes.route = ProxiedUpdates(
        (ProxyAddress.parse('socks5://127.0.0.1:${proxy.port}')
                as Ok<ProxyAddress, Object?>)
            .value,
      );
      final proxied = await transport.getForUser(url);

      expect(await bodyOf(direct), 'origin');
      expect(await bodyOf(proxied), 'origin');
      expect(proxy.requested, ['provider.test']);
    });

    test('is a geo file downloaded through the proxy as well', () async {
      final proxy = await socks5();
      final site = await origin();
      final scratch = await Directory.systemTemp.createTemp('update_route');
      addTearDown(() => scratch.delete(recursive: true));
      final geo = GeoTransport(
        version: 'test',
        routes: through('socks5://127.0.0.1:${proxy.port}'),
      );
      addTearDown(geo.close);

      final result = await geo.fetch(
        Uri.parse('http://geo.test:${site.server.port}/geoip.dat'),
        owner: const UserOwner(),
        destination: File(p.join(scratch.path, 'geoip.dat')),
      );

      expect(result, isA<GeoHttpDownloaded>());
      expect(proxy.requested, ['geo.test']);
    });
  });

  test('a cancelled dial closes its connection in the middle of TLS', () async {
    final proxy = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    closers.add(proxy.close);
    final greeted = Completer<void>();
    final closed = Completer<void>();
    proxy.listen((client) async {
      final reader = _Reader(client);
      await reader.take(3);
      client.add([5, 0]);
      await reader.take(4);
      await reader.take((await reader.take(1))[0] + 2);
      client.add([5, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
      // The first byte of TLS, which is left without an answer.
      await reader.take(1);
      greeted.complete();
      reader._subscription.onDone(closed.complete);
    });

    final dial = await connectThroughSocks5(
      Uri.parse('https://provider.test/'),
      (ProxyAddress.parse('socks5://127.0.0.1:${proxy.port}')
              as Ok<ProxyAddress, Object?>)
          .value,
      timeout: const Duration(seconds: 2),
      closesDuringTls: true,
    );
    final refused = expectLater(
      dial.socket,
      throwsA(isA<HandshakeException>()),
    );
    await greeted.future;
    dial.cancel();

    await refused;
    await closed.future.timeout(const Duration(seconds: 1));
  });

  test('a cancelled dial closes its connection between the proxy\'s reply and '
      'TLS', () async {
    final proxy = await socks5();
    final site = await origin();
    late final ConnectionTask<Socket> dial;
    await IOOverrides.runZoned(
      () async {
        dial = await connectThroughSocks5(
          Uri.parse('https://provider.test:${site.server.port}/'),
          (ProxyAddress.parse('socks5://127.0.0.1:${proxy.port}')
                  as Ok<ProxyAddress, Object?>)
              .value,
          timeout: const Duration(seconds: 2),
          closesDuringTls: true,
        );
        await expectLater(
          dial.socket.timeout(const Duration(seconds: 1)),
          throwsA(isA<HandshakeException>()),
        );
      },
      // The loopback connection in between is made once the proxy has replied.
      serverSocketBind: (
        address,
        port, {
        backlog = 0,
        v6Only = false,
        shared = false,
      }) async {
        dial.cancel();
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return Zone.root.run(() => ServerSocket.bind(address, port));
      },
    );
  });

  test('a download closed in the middle of its body leaves no error '
      'behind', () async {
    SecurityContext.defaultContext.setTrustedCertificatesBytes(
      utf8.encode(localhostCertificate),
    );
    final proxy = await socks5();
    final address =
        (ProxyAddress.parse('socks5://127.0.0.1:${proxy.port}')
                as Ok<ProxyAddress, Object?>)
            .value;
    final site = await origin(secure: true, body: 'x' * 20000000);
    final client =
        HttpClient()
          ..findProxy = ((_) => 'DIRECT')
          ..connectionFactory =
              (url, _, _) => connectThroughSocks5(
                url,
                address,
                timeout: const Duration(seconds: 2),
                closesDuringTls: true,
              );
    final request = await client.getUrl(
      Uri.parse('https://localhost:${site.server.port}/'),
    );
    final arrived = Completer<void>();
    final ended = Completer<void>();
    void end() => ended.isCompleted ? null : ended.complete();
    (await request.close()).listen(
      (_) => arrived.isCompleted ? null : arrived.complete(),
      onError: (Object _) => end(),
      onDone: end,
    );
    await arrived.future;
    client.close(force: true);

    await ended.future.timeout(const Duration(seconds: 2));
    // An error nobody took would come now, and fail the test.
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });

  test('a long body read slowly comes whole from a host that closes behind '
      'it', () async {
    SecurityContext.defaultContext.setTrustedCertificatesBytes(
      utf8.encode(localhostCertificate),
    );
    final body = List.generate(60000, (line) => 'line $line').join('\n');
    final proxy = await socks5();
    final address =
        (ProxyAddress.parse('socks5://127.0.0.1:${proxy.port}')
                as Ok<ProxyAddress, Object?>)
            .value;
    final client =
        HttpClient()
          ..findProxy = ((_) => 'DIRECT')
          ..connectionFactory =
              (url, proxyHost, proxyPort) => connectThroughSocks5(
                url,
                address,
                timeout: const Duration(seconds: 2),
                closesDuringTls: true,
              );
    addTearDown(() => client.close(force: true));

    for (final scheme in ['http', 'https']) {
      final site = await origin(secure: scheme == 'https', body: body);
      final request = await client.getUrl(
        Uri.parse('$scheme://localhost:${site.server.port}/'),
      );
      request.persistentConnection = false;
      final received = BytesBuilder();
      await for (final chunk in await request.close()) {
        received.add(chunk);
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }

      expect(utf8.decode(received.takeBytes()), body, reason: scheme);
    }
  });

  Future<String> deadSocks5() async {
    final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = closed.port;
    await closed.close();
    return 'socks5://127.0.0.1:$port';
  }

  group('a try with a time to begin', () {
    Future<(RouteAttempt<String>, Duration)> fetch(
      int port,
      ServerSearch search, {
      int sitePort = 80,
    }) async {
      final client = RoutedHttpClient(
        userAgent: 'test',
        connectionTimeout: const Duration(seconds: 5),
      );
      addTearDown(client.close);
      final proxy = valueOf(ProxyAddress.parse('socks5://127.0.0.1:$port'));
      final took = Stopwatch()..start();
      search.resume();
      final attempt = await client.fetch<String>(
        RelayedUpdates(proxy, search: search),
        Uri.parse('http://provider.test:$sitePort/sub'),
        stallTimeout: const Duration(seconds: 5),
        prepare: (_, _) {},
        read: (response, _) async {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          return (
            outcome: await utf8.decodeStream(response),
            end: AttemptEnd.answered,
          );
        },
        failed: (error, _) => (outcome: '$error', end: AttemptEnd.failed),
      );
      return (attempt, took.elapsed);
    }

    test('ends with that time where the server is silent', () async {
      final silent = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(silent.close);
      silent.listen((_) {});
      final search = ServerSearch(limit: const Duration(milliseconds: 200))
        ..beginTry(last: false);

      final (attempt, took) = await fetch(silent.port, search);

      expect(attempt.end, AttemptEnd.failed);
      expect(took, lessThan(const Duration(seconds: 2)));
      expect(search.left, greaterThan(Duration.zero));
    });

    test('is not counted while the download comes', () async {
      final site = await origin();
      final proxy = await socks5();
      final search = ServerSearch(limit: const Duration(seconds: 3));

      final (attempt, _) = await fetch(
        proxy.port,
        search,
        sitePort: site.server.port,
      );
      final left = search.left;
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(attempt, (outcome: 'origin', end: AttemptEnd.answered));
      expect(search.left, left);
      expect(left, greaterThan(const Duration(milliseconds: 100)));
    });
  });

  group('a download through a relay', () {
    RelayedUpdates relayThrough(_Socks5Proxy proxy) => RelayedUpdates(
      (ProxyAddress.parse('socks5://127.0.0.1:${proxy.port}')
              as Ok<ProxyAddress, Object?>)
          .value,
    );

    /// A host that turns away the first [times] who ask, for good by default.
    Future<Uri> refusingHost({
      int times = 1 << 30,
      int status = HttpStatus.forbidden,
    }) async {
      final host = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      closers.add(() => host.close(force: true));
      var hits = 0;
      host.listen((request) {
        if (++hits <= times) {
          request.response
            ..statusCode = status
            ..headers.set(HttpHeaders.retryAfterHeader, '60')
            ..write('blocked');
        } else {
          request.response.write('whole');
        }
        unawaited(request.response.close());
      });
      return Uri.parse('http://provider.test:${host.port}/sub');
    }

    test('tries the next relay after a 403', () async {
      final routes = _Sequence([
        relayThrough(await socks5()),
        relayThrough(await socks5()),
      ]);
      final response = await transportFor(
        routes,
      ).getForUser(await refusingHost(times: 1));
      expect(await bodyOf(response), 'whole');
      expect(routes.offered, 2);
    });

    test('a refusal that every server brought is the provider\'s', () async {
      for (final status in [403, 410, 503]) {
        final routes = _Sequence([
          relayThrough(await socks5()),
          relayThrough(await socks5()),
        ]);
        final response = await transportFor(
          routes,
        ).getForUser(await refusingHost(status: status));
        expect((response.status as StatusCode).value, status);
        expect(await bodyOf(response), 'blocked');
        expect(response.retryAfter, const Duration(seconds: 60));
        expect(routes.offered, 2);
      }
    });

    test(
      'a refusal beside a road that failed is no provider\'s word',
      () async {
        final refused = relayThrough(await socks5());
        final dead = RelayedUpdates(
          (ProxyAddress.parse(await deadSocks5()) as Ok<ProxyAddress, Object?>)
              .value,
        );
        for (final order in [
          [refused, dead],
          [dead, refused],
        ]) {
          final response = await transportFor(
            _Sequence(order),
          ).getForUser(await refusingHost());
          expect(
            fetchFailureOf(response.status).chosenRoute,
            UpdateRouteChoice.server,
          );
          expect(response.status, isA<TransportFailed>());
        }
      },
    );

    test('a refusal that never ends does not keep the next server '
        'waiting', () async {
      var hits = 0;
      final host = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      closers.add(() => host.close(force: true));
      host.listen((request) async {
        if (++hits > 1) {
          request.response.write('whole');
          return request.response.close();
        }
        final socket = await request.response.detachSocket(writeHeaders: false);
        unawaited(socket.done.then((_) {}, onError: (_) {}));
        socket.add(
          ascii.encode('HTTP/1.1 403 No\r\nContent-Length: 40000\r\n\r\n'),
        );
        final drip = Timer.periodic(
          const Duration(milliseconds: 50),
          (_) => socket.add([0x61]),
        );
        addTearDown(drip.cancel);
      });
      final response = await transportFor(
        _Sequence([relayThrough(await socks5()), relayThrough(await socks5())]),
        stallTimeout: const Duration(milliseconds: 400),
        totalTimeout: const Duration(seconds: 3),
      ).getForUser(Uri.parse('http://provider.test:${host.port}/sub'));
      expect(await bodyOf(response), 'whole');
    });

    test('a lapsed plan brings its list by a server', () async {
      final routes = _Sequence([
        relayThrough(await socks5()),
        relayThrough(await socks5()),
      ]);
      final response = await transportFor(
        routes,
      ).getForUser(await refusingHost(status: HttpStatus.paymentRequired));
      expect((response.status as StatusCode).value, 402);
      expect(await bodyOf(response), 'blocked');
      expect(routes.offered, 1);
    });

    test('a digest names the chosen server only when the server '
        'failed', () async {
      for (final (relay, named) in [
        (await deadSocks5(), UpdateRouteChoice.server),
        ('socks5://127.0.0.1:${(await socks5()).port}', null),
      ]) {
        final geo = GeoTransport(
          version: 'test',
          routes: FixedUpdateRoute(
            RelayedUpdates(
              (ProxyAddress.parse(relay) as Ok<ProxyAddress, Object?>).value,
            ),
          ),
        );
        addTearDown(geo.close);
        GeoHttpFailed? failure;
        final digest = await geo.fetchDigest(
          await refusingHost(),
          owner: const UserOwner(),
          onFailure: (failed) => failure = failed,
        );
        expect(digest, isNull);
        expect(failure, isNotNull);
        expect(failure!.chosenRoute, named);
      }
    });

    test('a geo file goes through the next relay after a 403', () async {
      final routes = _Sequence([
        relayThrough(await socks5()),
        relayThrough(await socks5()),
      ]);
      final geo = GeoTransport(version: 'test', routes: routes);
      addTearDown(geo.close);
      final folder = await Directory.systemTemp.createTemp('geo_relay');
      addTearDown(() => folder.delete(recursive: true));
      final destination = File(p.join(folder.path, 'geoip.dat'));
      final result = await geo.fetch(
        await refusingHost(times: 1),
        owner: const ProviderOwner(1),
        destination: destination,
      );
      expect(result, isA<GeoHttpDownloaded>());
      expect(await destination.readAsString(), 'whole');
    });

    test('never carries an address on the user\'s network', () async {
      final proxy = await socks5();
      final site = await origin();
      final routes = _Sequence([relayThrough(proxy)]);

      final response = await transportFor(
        routes,
      ).getForUser(Uri.parse('http://127.0.0.1:${site.server.port}/'));

      expect(response.status, isA<TransportFailed>());
      expect(proxy.requested, isEmpty);
      expect(site.hits, isEmpty);
    });

    test('never carries a geo address on the user\'s network', () async {
      final proxy = await socks5();
      final site = await origin();
      final scratch = await Directory.systemTemp.createTemp('update_route');
      addTearDown(() => scratch.delete(recursive: true));
      final geo = GeoTransport(
        version: 'test',
        routes: _Sequence([relayThrough(proxy)]),
      );
      addTearDown(geo.close);

      final result = await geo.fetch(
        Uri.parse('http://192.168.1.10:${site.server.port}/geoip.dat'),
        owner: const UserOwner(),
        destination: File(p.join(scratch.path, 'geoip.dat')),
      );

      expect(result, isA<GeoHttpFailed>());
      expect(proxy.requested, isEmpty);
    });

    group('redirected to a name only a LAN resolves', () {
      const targets = [
        'http://nas:8080/x',
        'http://box.lan/x',
        'http://svc.internal/x',
      ];

      Future<HttpServer> redirectingTo(String location) async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        server.listen((request) {
          request.response
            ..statusCode = HttpStatus.found
            ..headers.set(HttpHeaders.locationHeader, location)
            ..close();
        });
        closers.add(() => server.close(force: true));
        return server;
      }

      test('is never followed for a subscription', () async {
        for (final target in targets) {
          final proxy = await socks5();
          final site = await redirectingTo(target);

          final response = await transportFor(
            _Sequence([relayThrough(proxy)]),
          ).getForUser(Uri.parse('http://provider.test:${site.port}/sub'));

          expect(response.status, isA<TransportFailed>(), reason: target);
          expect(proxy.requested, ['provider.test'], reason: target);
        }
      });

      test('is never followed for a geo file', () async {
        final scratch = await Directory.systemTemp.createTemp('update_route');
        addTearDown(() => scratch.delete(recursive: true));
        for (final target in targets) {
          final proxy = await socks5();
          final site = await redirectingTo(target);
          final geo = GeoTransport(
            version: 'test',
            routes: _Sequence([relayThrough(proxy)]),
          );
          addTearDown(geo.close);

          final result = await geo.fetch(
            Uri.parse('http://provider.test:${site.port}/geoip.dat'),
            owner: const UserOwner(),
            destination: File(p.join(scratch.path, 'geoip.dat')),
          );

          expect(result, isA<GeoHttpFailed>(), reason: target);
          expect(proxy.requested, ['provider.test'], reason: target);
        }
      });

      test('is not what asked for it: the name itself is refused', () async {
        final proxy = await socks5();
        final site = await origin();

        final response = await transportFor(
          _Sequence([relayThrough(proxy)]),
        ).getForUser(Uri.parse('http://nas:${site.server.port}/sub'));

        expect(response.status, isA<TransportFailed>());
        expect(proxy.requested, isEmpty);
      });
    });

    test(
      'is a response never judged as coming from the user\'s network',
      () async {
        final proxy = await socks5();
        final site = await origin();
        final url = Uri.parse('http://provider.test:${site.server.port}/sub');

        final response = await transportFor(
          _Sequence([relayThrough(proxy)]),
        ).getForUser(url);

        expect(await bodyOf(response), 'origin');
        expect(response.everyHopOnUsersNetwork, isFalse);
        final judged = NamingSource(
          Uri.parse('http://127.0.0.1/sub'),
          everyHopOnUsersNetwork: response.everyHopOnUsersNetwork,
          anyHopHttps: response.anyHopHttps,
        );
        expect(
          judged.allowsAddress(Uri.parse('http://192.168.1.1/x')),
          isFalse,
        );
      },
    );
  });

  group('a download that has several routes to try', () {
    UpdateRoute routeTo(String address) =>
        (through(address) as FixedUpdateRoute).route;

    test('goes on to the next route when one cannot be dialled', () async {
      final proxy = await socks5();
      final site = await origin();
      final routes = _Sequence([
        routeTo(await deadSocks5()),
        routeTo('socks5://127.0.0.1:${proxy.port}'),
      ]);

      final response = await transportFor(
        routes,
      ).getForUser(Uri.parse('http://provider.test:${site.server.port}/'));

      expect(await bodyOf(response), 'origin');
      expect(routes.offered, 2);
    });

    test('names the proxy that refused its login', () async {
      final refusing = await httpProxy(login: (user: 'me', password: 'pw'));
      final site = await origin();

      final response = await transportFor(
        through('http://127.0.0.1:${refusing.port}'),
      ).getForUser(Uri.parse('http://127.0.0.1:${site.server.port}/'));

      expect(
        (response.status as TransportFailed).chosenRoute,
        UpdateRouteChoice.proxy,
      );
      expect(site.hits, isEmpty);
    });

    test('ends on the failure of the last route when none connects', () async {
      final routes = _Sequence([
        routeTo(await deadSocks5()),
        routeTo(await deadSocks5()),
      ]);

      final response = await transportFor(
        routes,
      ).getForUser(Uri.parse('http://127.0.0.1:9/'));

      expect(response.status, isA<TransportFailed>());
      expect(routes.offered, 2);
    });

    test('tells the routes whose download it is', () async {
      final routes = _Sequence([const DirectUpdates()]);
      final site = await origin();

      await transportFor(routes).get(
        Uri.parse('http://127.0.0.1:${site.server.port}/'),
        owner: const ProviderOwner(7),
      );

      expect(routes.owners, [const ProviderOwner(7)]);
    });

    test('goes on to the next route for a geo file too', () async {
      final proxy = await socks5();
      final site = await origin();
      final scratch = await Directory.systemTemp.createTemp('update_route');
      addTearDown(() => scratch.delete(recursive: true));
      final routes = _Sequence([
        routeTo(await deadSocks5()),
        routeTo('socks5://127.0.0.1:${proxy.port}'),
      ]);
      final geo = GeoTransport(version: 'test', routes: routes);
      addTearDown(geo.close);

      final result = await geo.fetch(
        Uri.parse('http://geo.test:${site.server.port}/geoip.dat'),
        owner: const UserOwner(),
        destination: File(p.join(scratch.path, 'geoip.dat')),
      );

      expect(result, isA<GeoHttpDownloaded>());
      expect(routes.offered, 2);
    });

    test('keeps a geo answer that is no file from the next route', () async {
      final proxy = await socks5();
      final site = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      closers.add(() => site.close(force: true));
      site.listen((request) {
        request.response.statusCode = HttpStatus.notFound;
        unawaited(request.response.close());
      });
      final scratch = await Directory.systemTemp.createTemp('update_route');
      addTearDown(() => scratch.delete(recursive: true));
      final routes = _Sequence([
        const DirectUpdates(),
        routeTo('socks5://127.0.0.1:${proxy.port}'),
      ]);
      final geo = GeoTransport(version: 'test', routes: routes);
      addTearDown(geo.close);

      final result = await geo.fetch(
        Uri.parse('http://127.0.0.1:${site.port}/geoip.dat'),
        owner: const UserOwner(),
        destination: File(p.join(scratch.path, 'geoip.dat')),
      );

      expect(result, isA<GeoHttpFailed>());
      expect(routes.offered, 1);
    });

    group('whose answer stalls', () {
      /// Sends a status line and the first of a body, then nothing.
      Future<Uri> stallingAfter(String status) async {
        final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        final held = <Socket>[];
        server.listen((socket) {
          held.add(socket);
          socket.listen((_) {});
          socket.add(
            utf8.encode(
              'HTTP/1.1 $status\r\nContent-Length: 1000\r\n\r\nbegun',
            ),
          );
        });
        closers.add(() async {
          for (final socket in held) {
            socket.destroy();
          }
          await server.close();
        });
        return Uri.parse('http://127.0.0.1:${server.port}/');
      }

      test(
        'is an answer for a subscription only when the status refuses it',
        () async {
          for (final (status, asked) in [
            ('403 Forbidden', 1),
            ('503 Service Unavailable', 1),
            ('200 OK', 2),
          ]) {
            final routes = _Sequence([
              const DirectUpdates(),
              const DirectUpdates(),
            ]);
            final transport = transportFor(
              routes,
              stallTimeout: const Duration(milliseconds: 300),
            );

            final response = await transport.getForUser(
              await stallingAfter(status),
            );

            expect(
              response.status,
              asked == 1 ? isA<StatusCode>() : isA<TransportFailed>(),
              reason: status,
            );
            expect(routes.offered, asked, reason: status);
          }
        },
      );

      test(
        'is an answer for a geo file only when the status refuses it',
        () async {
          final scratch = await Directory.systemTemp.createTemp('update_route');
          addTearDown(() => scratch.delete(recursive: true));
          for (final (status, asked) in [('403 Forbidden', 1), ('200 OK', 2)]) {
            final routes = _Sequence([
              const DirectUpdates(),
              const DirectUpdates(),
            ]);
            final geo = GeoTransport(
              version: 'test',
              routes: routes,
              stallTimeout: const Duration(milliseconds: 300),
            );
            addTearDown(geo.close);

            final result = await geo.fetch(
              await stallingAfter(status),
              owner: const UserOwner(),
              destination: File(p.join(scratch.path, 'geoip.dat')),
            );

            expect(result, isA<GeoHttpFailed>(), reason: status);
            expect(routes.offered, asked, reason: status);
          }
        },
      );
    });

    group('and an answer that breaks', () {
      /// A provider whose page is whole for a proxy and breaks for the device.
      Future<({Uri url, _Socks5Proxy proxy, _Sequence routes})> brokenDirectly(
        Future<void> Function(HttpRequest request) breakOff,
      ) async {
        final proxy = await socks5();
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        server.listen((request) async {
          if (proxy.requested.isEmpty) return breakOff(request);
          request.response.write('the whole list');
          await request.response.close();
        });
        closers.add(() => server.close(force: true));
        return (
          url: Uri.parse('http://localhost:${server.port}/sub'),
          proxy: proxy,
          routes: _Sequence([
            const DirectUpdates(),
            routeTo('socks5://127.0.0.1:${proxy.port}'),
          ]),
        );
      }

      Future<Socket> begun(HttpRequest request) async {
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.add(
          utf8.encode('HTTP/1.1 200 OK\r\nContent-Length: 40000\r\n\r\n'),
        );
        socket.add(List.filled(16 * 1024, 0x61));
        await socket.flush();
        closers.add(() async => socket.destroy());
        return socket;
      }

      test('goes on when the redirect leads to a closed host', () async {
        final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        final target = 'http://localhost:${closed.port}/list';
        await closed.close();
        final provider = await brokenDirectly(
          (request) => request.response.redirect(Uri.parse(target)),
        );

        final response = await transportFor(
          provider.routes,
        ).getForUser(provider.url);

        expect(await bodyOf(response), 'the whole list');
        expect(provider.proxy.requested, ['localhost']);
      });

      test('goes on when the body stops after 16 KB', () async {
        final provider = await brokenDirectly(
          (request) async => begun(request),
        );

        final response = await transportFor(
          provider.routes,
          stallTimeout: const Duration(milliseconds: 300),
        ).getForUser(provider.url);

        expect(await bodyOf(response), 'the whole list');
      });

      test('goes on when the body is cut', () async {
        final provider = await brokenDirectly(
          (request) async => (await begun(request)).close(),
        );

        final response = await transportFor(
          provider.routes,
        ).getForUser(provider.url);

        expect(await bodyOf(response), 'the whole list');
      });

      test(
        'takes a list delimited only by closing the connection, and says so',
        () async {
          final provider = await brokenDirectly((request) async {
            final socket = await request.response.detachSocket(
              writeHeaders: false,
            );
            socket.add(
              ascii.encode('HTTP/1.1 200 OK\r\nConnection: close\r\n\r\npart'),
            );
            await socket.close();
          });
          final response = await transportFor(
            provider.routes,
          ).getForUser(provider.url);
          expect(await bodyOf(response), 'part');
          expect(response.mayBeCut, isTrue);
          expect(provider.routes.offered, 1);
        },
      );

      test('leaves a whole refusal to the provider', () async {
        for (final status in [403, 404, 410, 503]) {
          final provider = await brokenDirectly((request) async {
            request.response
              ..statusCode = status
              ..write('no');
            await request.response.close();
          });

          final response = await transportFor(
            provider.routes,
          ).getForUser(provider.url);

          expect((response.status as StatusCode).value, status);
          expect(provider.routes.offered, 1, reason: '$status');
        }
      });

      test('leaves a list over the ceiling, which is as long by any '
          'route', () async {
        final provider = await brokenDirectly((request) async {
          request.response.write('a list that is too long');
          await request.response.close();
        });
        final transport = HttpSubscriptionTransport(
          version: 'test',
          routes: provider.routes,
          maximumBodyBytes: 4,
        );
        transports.add(transport);

        final response = await transport.getForUser(provider.url);

        expect(response.status, isA<TransportFailed>());
        expect(provider.routes.offered, 1);
      });
    });

    group('and a provider that only drips', () {
      /// A body with a byte every 50 ms, cut after [lasting].
      Future<Uri> dripping({required Duration lasting}) async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        server.listen((request) async {
          final socket = await request.response.detachSocket(
            writeHeaders: false,
          );
          unawaited(socket.done.then((_) {}, onError: (_) {}));
          socket.add(
            utf8.encode('HTTP/1.1 200 OK\r\nContent-Length: 40000\r\n\r\n'),
          );
          final drip = Timer.periodic(
            const Duration(milliseconds: 50),
            (_) => socket.add([0x61]),
          );
          Timer(lasting, () {
            drip.cancel();
            socket.destroy();
          });
        });
        closers.add(() => server.close(force: true));
        return Uri.parse('http://127.0.0.1:${server.port}/');
      }

      test('a redirect and waiting for headers spend the same time', () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        closers.add(() => server.close(force: true));
        final hits = <String>[];
        server.listen((request) async {
          hits.add(request.uri.path);
          await Future<void>.delayed(const Duration(milliseconds: 350));
          request.response
            ..statusCode = HttpStatus.found
            ..headers.set(HttpHeaders.locationHeader, '/next');
          await request.response.close().catchError(
            (Object _) => request.response,
          );
        });
        final response = await transportFor(
          const FixedUpdateRoute(DirectUpdates()),
          totalTimeout: const Duration(milliseconds: 550),
        ).getForUser(Uri.parse('http://127.0.0.1:${server.port}/'));
        expect(
          (response.status as TransportFailed).failure,
          TransportFailure.timeout,
        );
        expect(hits, ['/', '/next']);
      });

      test('waiting for a SOCKS connection spends the download time', () async {
        final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        closers.add(() => server.close());
        final sockets = <Socket>[];
        server.listen(sockets.add);
        addTearDown(() {
          for (final socket in sockets) {
            socket.destroy();
          }
        });
        final watch = Stopwatch()..start();
        final response = await transportFor(
          through('socks5://127.0.0.1:${server.port}'),
          totalTimeout: const Duration(milliseconds: 350),
        ).getForUser(Uri.parse('http://provider.test/'));
        expect(response.status, isA<TransportFailed>());
        expect(sockets, hasLength(1));
        expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
      });

      test('has one time for the whole body, whatever the routes', () async {
        final routes = _Sequence(List.filled(4, const DirectUpdates()));
        final watch = Stopwatch()..start();

        final response = await transportFor(
          routes,
          stallTimeout: const Duration(seconds: 1),
          totalTimeout: const Duration(milliseconds: 900),
        ).getForUser(await dripping(lasting: const Duration(seconds: 5)));

        expect(response.status, isA<TransportFailed>());
        expect(routes.offered, 1);
        expect(watch.elapsed, lessThan(const Duration(milliseconds: 1700)));
      });

      test('is not taken to another server once the servers have had their '
          'time', () async {
        final routes = _Sequence(List.filled(4, const DirectUpdates()));

        final response = await transportFor(
          routes,
          stallTimeout: const Duration(milliseconds: 200),
        ).getForUser(await dripping(lasting: const Duration(seconds: 1)));

        expect(response.status, isA<TransportFailed>());
        expect(routes.offered, 2);
      });
    });

    test('goes on to the next route for a digest too', () async {
      final proxy = await socks5();
      final site = await origin();
      final routes = _Sequence([
        routeTo(await deadSocks5()),
        routeTo('socks5://127.0.0.1:${proxy.port}'),
      ]);
      final geo = GeoTransport(version: 'test', routes: routes);
      addTearDown(geo.close);

      await geo.fetchDigest(
        Uri.parse('http://geo.test:${site.server.port}/geoip.dat.sha256'),
        owner: const UserOwner(),
      );

      expect(routes.offered, 2);
      expect(proxy.requested, ['geo.test']);
    });
  });
}
