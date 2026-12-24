// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/geo/geo_transport.dart';
import 'package:glitch/data/net/address_policy.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/socks5_connector.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_route.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:path/path.dart' as p;

import '../../support/fake_transport.dart';

// A certificate for `localhost` made for these tests, with its key.
const _certificate = '''
-----BEGIN CERTIFICATE-----
MIIBmjCCAUGgAwIBAgIUQOVJW04NoEXwYVQ1TwNQxSqcM+IwCgYIKoZIzj0EAwIw
FDESMBAGA1UEAwwJbG9jYWxob3N0MCAXDTI2MTEwNTIyMDAxOFoYDzIxMjYxMDEy
MjIwMDE4WjAUMRIwEAYDVQQDDAlsb2NhbGhvc3QwWTATBgcqhkjOPQIBBggqhkjO
PQMBBwNCAARkW6uU5utG2ix9NlqqpB/twXN44h92cazYO4PnQKQh3f3K6A3stcUc
Y8J0lSad8+7lUaw/jjmomL3/OvS7wviBo28wbTAdBgNVHQ4EFgQUvfOs7M1N/fuB
Wc8QIbXdPwRu0bgwHwYDVR0jBBgwFoAUvfOs7M1N/fuBWc8QIbXdPwRu0bgwDwYD
VR0TAQH/BAUwAwEB/zAaBgNVHREEEzARgglsb2NhbGhvc3SHBH8AAAEwCgYIKoZI
zj0EAwIDRwAwRAIgIBQ/xTc5v6Bp69IahNur0bMN5Rz2qVLHvYNeiMavHvkCICYo
lkjJJg6HdLhoXCi6U8e0PIKJkU4a7P/vbZ+g/tm5
-----END CERTIFICATE-----
''';

const _privateKey = '''
-----BEGIN PRIVATE KEY-----
MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQgq92eHuFCqpTzzU8D
5INSMXVNZN8dum1wu5jnVIz58cKhRANCAARkW6uU5utG2ix9NlqqpB/twXN44h92
cazYO4PnQKQh3f3K6A3stcUcY8J0lSad8+7lUaw/jjmomL3/OvS7wviB
-----END PRIVATE KEY-----
''';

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
      reader.relayTo(upstream);
      // Destroying the connection would drop what it has not sent yet.
      upstream.listen(client.add, onDone: () => unawaited(client.close()));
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
      final context =
          SecurityContext()
            ..useCertificateChainBytes(utf8.encode(_certificate))
            ..usePrivateKeyBytes(utf8.encode(_privateKey));
      server = await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        context,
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

  HttpSubscriptionTransport transportFor(UpdateRoutes routes) {
    final transport = HttpSubscriptionTransport(
      version: 'test',
      routes: routes,
      stallTimeout: const Duration(seconds: 2),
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
        utf8.encode(_certificate),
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
    );
    final refused = expectLater(dial.socket, throwsA(isA<SocketException>()));
    await greeted.future;
    dial.cancel();

    await refused;
    await closed.future.timeout(const Duration(seconds: 1));
  });

  group('a connection through a SOCKS5 proxy', () {
    /// The app's end of a connection that stands, and the host's. With
    /// [securedBy] that one stands between, and TLS is up.
    Future<({Socket app, Socket host, _Reader reader})> connected({
      SecureServerSocket? securedBy,
    }) async {
      final proxy = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      closers.add(proxy.close);
      final carried = Completer<(Socket, _Reader)>();
      proxy.listen((client) async {
        client.done.ignore();
        final reader = _Reader(client);
        await reader.take(3);
        client.add([5, 0]);
        await reader.take(4);
        await reader.take((await reader.take(1))[0] + 2);
        client.add([5, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
        if (securedBy != null) {
          final behind = await Socket.connect('127.0.0.1', securedBy.port);
          addTearDown(behind.destroy);
          reader.relayTo(behind);
          behind.listen(client.add, onError: (Object _) {});
        }
        carried.complete((client, reader));
      });
      final dial = await connectThroughSocks5(
        Uri.parse(
          securedBy == null ? 'http://provider.test/' : 'https://localhost/',
        ),
        (ProxyAddress.parse('socks5://127.0.0.1:${proxy.port}')
                as Ok<ProxyAddress, Object?>)
            .value,
        timeout: const Duration(seconds: 2),
      );
      final app = await dial.socket;
      addTearDown(app.destroy);
      app.done.ignore();
      final (host, reader) = await carried.future;
      addTearDown(host.destroy);
      return (app: app, host: host, reader: reader);
    }

    /// Writes until the host, which reads nothing, takes no more.
    Future<({int flushed, Future<void> waiting})> fill(Socket app) async {
      final chunk = Uint8List(60000);
      for (var flushed = 0; ; flushed += chunk.length) {
        app.add(chunk);
        final waiting = app.flush();
        final isOut = await Future.any([
          waiting.then((_) => true),
          Future.delayed(const Duration(milliseconds: 300), () => false),
        ]);
        if (!isOut) return (flushed: flushed, waiting: waiting);
      }
    }

    test(
      'calls a write flushed no sooner than a Socket does',
      () async {
        final (:app, host: _, :reader) = await connected();
        reader._subscription.pause();
        final (:flushed, :waiting) = await fill(app);
        waiting.ignore();

        final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        closers.add(server.close);
        server.listen((host) {
          addTearDown(host.destroy);
          host.listen(null).pause();
        });
        final socket = await Socket.connect('127.0.0.1', server.port);
        addTearDown(socket.destroy);
        final plain = await fill(socket);
        plain.waiting.ignore();

        expect(flushed, lessThanOrEqualTo(plain.flushed));
        // Only Windows takes a write before it is out.
      },
      skip: !Platform.isWindows,
    );

    test('sends everything to a host that has closed its own side', () async {
      final (:app, :host, :reader) = await connected();
      reader._subscription.pause();
      final hostClosed = Completer<void>();
      app.listen(null, onDone: hostClosed.complete);
      unawaited(host.close());
      await hostClosed.future;
      app.add(Uint8List(3000000));
      final closing = app.close();
      var count = 0;
      final received = Completer<int>();
      reader._subscription
        ..onData((bytes) => count += bytes.length)
        ..onDone(() => received.complete(count))
        ..resume();

      await closing;
      expect(await received.future, 3000000);
    });

    test(
      'tells the writer that it broke, whoever closes it for that',
      () async {
        SecurityContext.defaultContext.setTrustedCertificatesBytes(
          utf8.encode(localhostCertificate),
        );
        final server = await SecureServerSocket.bind(
          InternetAddress.loopbackIPv4,
          0,
          localhostServerContext(),
        );
        closers.add(server.close);
        server.listen((_) {});
        final (:app, :host, :reader) = await connected(securedBy: server);
        app.listen(null, onError: (Object _) => app.destroy());
        reader._subscription.pause();
        final (flushed: _, :waiting) = await fill(app);
        final broken = expectLater(waiting, throwsA(isA<TlsException>()));
        host.add(Uint8List(100));

        await broken;
      },
    );

    test('tells the writer of an error in what it was given', () async {
      final (:app, host: _, reader: _) = await connected();

      await expectLater(
        app.addStream(Stream.error(const FormatException())),
        throwsFormatException,
      );
    });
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

  group('a download through a relay', () {
    RelayedUpdates relayThrough(_Socks5Proxy proxy) => RelayedUpdates(
      (ProxyAddress.parse('socks5://127.0.0.1:${proxy.port}')
              as Ok<ProxyAddress, Object?>)
          .value,
    );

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
    Future<String> deadSocks5() async {
      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = closed.port;
      await closed.close();
      return 'socks5://127.0.0.1:$port';
    }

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

    test('stops at the first answer, a refusal included', () async {
      final refusing = await httpProxy(login: (user: 'me', password: 'pw'));
      final proxy = await socks5();
      final site = await origin();
      final routes = _Sequence([
        routeTo('http://127.0.0.1:${refusing.port}'),
        routeTo('socks5://127.0.0.1:${proxy.port}'),
      ]);

      final response = await transportFor(
        routes,
      ).getForUser(Uri.parse('http://127.0.0.1:${site.server.port}/'));

      expect((response.status as StatusCode).value, 407);
      expect(routes.offered, 1);
      expect(proxy.requested, isEmpty);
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
      final refusing = await httpProxy(login: (user: 'me', password: 'pw'));
      final proxy = await socks5();
      final site = await origin();
      final scratch = await Directory.systemTemp.createTemp('update_route');
      addTearDown(() => scratch.delete(recursive: true));
      final routes = _Sequence([
        routeTo('http://127.0.0.1:${refusing.port}'),
        routeTo('socks5://127.0.0.1:${proxy.port}'),
      ]);
      final geo = GeoTransport(version: 'test', routes: routes);
      addTearDown(geo.close);

      final result = await geo.fetch(
        Uri.parse('http://127.0.0.1:${site.server.port}/geoip.dat'),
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

      test('is an answer for a subscription, 403 or not', () async {
        for (final status in ['403 Forbidden', '200 OK']) {
          final routes = _Sequence([
            const DirectUpdates(),
            const DirectUpdates(),
          ]);
          final transport = HttpSubscriptionTransport(
            version: 'test',
            routes: routes,
            stallTimeout: const Duration(milliseconds: 300),
          );
          transports.add(transport);

          final response = await transport.getForUser(
            await stallingAfter(status),
          );

          expect(response.status, isA<TransportFailed>(), reason: status);
          expect(routes.offered, 1, reason: status);
        }
      });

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
