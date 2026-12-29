// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_route.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show FetchPassReply;

import '../../support/fake_fetch_passes.dart';
import '../../support/fake_transport.dart';
import '../../support/localhost_certificate.dart';

class _CountedRoutes extends UpdateRoutes {
  int asked = 0;

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) {
    asked++;
    return Stream.value(const DirectUpdates());
  }
}

void main() {
  late FakeFetchPasses passes;
  late HttpServer host;
  late _CountedRoutes routes;
  late HttpSubscriptionTransport transport;
  late List<HttpRequest> requests;
  late void Function(HttpRequest request) answer;

  setUp(() async {
    passes = FakeFetchPasses();
    requests = [];
    answer = (request) => request.response.write('the list');
    host = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    host.listen((request) {
      requests.add(request);
      answer(request);
      unawaited(request.response.close().then((_) {}, onError: (_) {}));
    });
    routes = _CountedRoutes();
    transport = HttpSubscriptionTransport(
      version: 'test',
      routes: routes,
      stallTimeout: const Duration(seconds: 2),
      openFetchPass: passes.openPass,
    );
  });

  tearDown(() async {
    transport.close();
    await passes.close();
    await host.close(force: true);
  });

  Uri at(
    String name, {
    String scheme = 'http',
    int? port,
    String path = '/s',
  }) => Uri.parse('$scheme://$name:${port ?? host.port}$path');

  FetchLeave leaveFor(List<Uri> addresses) =>
      FetchLeave({for (final address in addresses) fetchOriginOf(address)});

  /// The leave the last [fetch] was given.
  late FetchLeave given;

  /// A download of one address, which ends [leave] as the refresher does.
  Future<FetchResponse> fetch(Uri url, FetchLeave leave) => transport
      .getForUser(url, hwid: 'device', letThrough: given = leave)
      .whenComplete(leave.cancel);

  void redirectTo(Uri target) =>
      answer = (request) {
        if (request.uri.path == target.path) {
          request.response.write('moved');
          return;
        }
        request.response
          ..statusCode = HttpStatus.found
          ..headers.set(HttpHeaders.locationHeader, '$target');
      };

  Matcher endsWith<T extends LetThroughEnd>() => isA<FetchResponse>()
      .having((r) => r.status, 'status', isA<TransportFailed>())
      .having((_) => given.end, 'end', isA<T>());

  Matcher failsWith(TransportFailure failure) => isA<FetchResponse>()
      .having((_) => given.end, 'end', isNull)
      .having((r) => (r.status as TransportFailed).failure, 'failure', failure);

  group('a fetch that is let through', () {
    test('waiting for a pass spends the download time', () async {
      final url = at('provider.test');
      final leave = leaveFor([url]);
      final client = HttpSubscriptionTransport(
        version: 'test',
        totalTimeout: const Duration(milliseconds: 200),
        openFetchPass: (address, owner) async {
          await Future<void>.delayed(const Duration(milliseconds: 600));
          return passes.openPass(address, owner);
        },
      );
      addTearDown(client.close);
      expect(
        await client.getForUser(url, letThrough: given = leave),
        failsWith(TransportFailure.timeout),
      );
      expect(leave.isCancelled, isFalse);
      expect(requests, isEmpty);
    });

    test('waiting for its turn spends none of the download time', () async {
      final url = at('provider.test');
      final client = HttpSubscriptionTransport(
        version: 'test',
        totalTimeout: const Duration(seconds: 1),
        openFetchPass: (address, owner) async {
          await Future<void>.delayed(const Duration(milliseconds: 700));
          return passes.openPass(address, owner);
        },
      );
      addTearDown(client.close);
      Future<FetchResponse> download() {
        final leave = leaveFor([url]);
        return client
            .getForUser(url, letThrough: leave)
            .whenComplete(leave.cancel);
      }

      final answers = await Future.wait([download(), download()]);
      expect(
        [for (final answer in answers) answer.text],
        ['the list', 'the list'],
      );
    });

    test('takes no other route when its answer breaks', () async {
      answer =
          (request) =>
              request.response
                ..contentLength = 40000
                ..write('begun');
      final url = at('provider.test');

      final response = await fetch(url, leaveFor([url]));

      expect(response.status, isA<TransportFailed>());
      expect(requests, hasLength(1));
      expect(routes.asked, 0);
    });

    test('tells an answer that is too large', () async {
      answer = (request) => request.response.write('a list that is too long');
      final url = at('provider.test');
      final client = HttpSubscriptionTransport(
        version: 'test',
        maximumBodyBytes: 4,
        openFetchPass: passes.openPass,
      );
      addTearDown(client.close);

      final response = await client.getForUser(
        url,
        letThrough: given = leaveFor([url]),
      );
      given.cancel();

      expect(response.status, isA<AnswerTooLarge>());
      expect(given.end, isNull);
    });

    test('asks its address once, over a pass and no other route', () async {
      final url = at('provider.test');

      final response = await fetch(url, leaveFor([url]));

      expect(response.text, 'the list');
      expect(given.end, isNull);
      expect(response.everyHopOnUsersNetwork, isFalse);
      expect(passes.asked, ['provider.test:${host.port}']);
      expect(routes.asked, 0);
      final headers = requests.single.headers;
      expect(headers.value('x-hwid'), 'device');
      await passes.allClosed();
    });

    test('a silent host loses its pass at the stall timeout', () async {
      passes.hostIsSilent = true;
      final url = at('provider.test');
      final response = fetch(url, leaveFor([url]));
      await passes.bytesArrived.future;

      expect(
        await response.timeout(const Duration(seconds: 4)),
        failsWith(TransportFailure.timeout),
      );
      await passes.allClosed().timeout(const Duration(milliseconds: 500));
    });

    test('two subscriptions take turns on the one pass', () async {
      final first = at('first.test');
      final second = at('second.test');
      final gate = passes.replyGate = Completer<void>();
      final downloading = fetch(first, leaveFor([first]));
      await passes.connectArrived.future;
      final next = fetch(second, leaveFor([second]));
      passes.replies.addAll([FetchPassReply.carried, FetchPassReply.refused]);
      await pumpEventQueue();
      gate.complete();

      expect((await downloading).text, 'the list');
      expect((await next).text, 'the list');
      expect(requests.map((request) => request.requestedUri.host), [
        first.host,
        second.host,
      ]);
    });

    test('keeps its turn from one address to the next', () async {
      final url = at('provider.test');
      final moved = at('moved.test');
      final other = at('other.test');
      final leave = leaveFor([url, moved]);

      await transport.getForUser(url, letThrough: leave);
      final waiting = fetch(other, leaveFor([other]));
      await pumpEventQueue();
      await transport.getForUser(moved, letThrough: leave);
      expect(requests.map((request) => request.requestedUri.host), [
        url.host,
        moved.host,
      ]);

      leave.cancel();
      expect((await waiting).text, 'the list');
    });

    test('a cancelled wait never opens another pass', () async {
      final first = at('first.test');
      final second = at('second.test');
      final gate = passes.replyGate = Completer<void>();
      final downloading = fetch(first, leaveFor([first]));
      await passes.connectArrived.future;
      final leave = leaveFor([second]);
      final next = fetch(second, leave);
      leave.cancel();
      gate.complete();
      await downloading;
      expect(await next, endsWith<BrokenOff>());
      expect(passes.asked, ['first.test:${host.port}']);
    });

    test('brings a long body whole', () async {
      final body = List.generate(60000, (line) => 'line $line').join('\n');
      answer = (request) => request.response.write(body);
      final url = at('provider.test');

      expect((await fetch(url, leaveFor([url]))).text, body);
    });

    test('asks once whatever the answer is', () async {
      answer =
          (request) =>
              request.response.statusCode = HttpStatus.serviceUnavailable;
      final url = at('provider.test');

      final response = await fetch(url, leaveFor([url]));

      expect((response.status as StatusCode).value, 503);
      expect(requests, hasLength(1));
    });

    test('sends nothing to an http origin that was not told', () async {
      final told = at('provider.test');
      for (final other in [
        at('another.test'),
        at('provider.test', port: host.port + 1),
      ]) {
        await fetch(other, leaveFor([told]));

        expect((given.end! as NeedsOrigin).origin, fetchOriginOf(other));
      }
      expect(passes.asked, isEmpty);
    });

    test('reaches any http origin where the person was told that not all is '
        'encrypted', () async {
      final url = at('provider.test');
      final leave = FetchLeave({
        letThroughOriginOf('http://panel.example.com/sub')!,
      }, reachesAnyHttp: true);

      expect((await fetch(url, leave)).text, 'the list');
    });

    test('is never made to an address on the user\'s network', () async {
      final url = at('nas');

      expect(
        await fetch(url, leaveFor([url])),
        failsWith(TransportFailure.unreachable),
      );
      expect(passes.asked, isEmpty);
    });

    test('sends no byte before the reply', () async {
      final gate = passes.replyGate = Completer<void>();
      final url = at('provider.test');
      final response = fetch(url, leaveFor([url]));
      await passes.connectArrived.future;
      await Future<void>.delayed(const Duration(milliseconds: 100));
      gate.complete();

      expect((await response).text, 'the list');
      expect(passes.sentEarly, isFalse);
    });
  });

  group('a redirect', () {
    test(
      'within the origin takes a second pass once the first is closed',
      () async {
        redirectTo(at('provider.test', path: '/moved'));
        final url = at('provider.test');

        final response = await fetch(url, leaveFor([url]));

        expect(response.text, 'moved');
        expect(passes.asked.toSet(), {'provider.test:${host.port}'});
        expect(passes.asked.length - passes.refusedForAnother, 2);
      },
    );

    test(
      'to an http origin that was not told names it and sends it nothing',
      () async {
        final target = at('cdn.test', path: '/moved');
        redirectTo(target);
        final url = at('provider.test');

        await fetch(url, leaveFor([url]));

        expect((given.end! as NeedsOrigin).origin, fetchOriginOf(target));
        expect(passes.asked, ['provider.test:${host.port}']);

        expect((await fetch(url, leaveFor([url, target]))).text, 'moved');
      },
    );

    test('into the user\'s network is not followed', () async {
      redirectTo(at('192.168.1.1', path: '/moved'));
      final url = at('provider.test');

      expect(
        await fetch(url, leaveFor([url])),
        failsWith(TransportFailure.unreachable),
      );
      expect(passes.asked, hasLength(1));
    });

    test('opens its pass over nothing of the one before', () async {
      // The redirect's body never ends, so only the download can close it.
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      var answered = 0;
      server.listen((client) {
        client
          ..listen((_) {}, onDone: client.destroy, onError: (_) {})
          ..write(
            answered++ == 0
                ? 'HTTP/1.1 302 Found\r\nLocation: /moved\r\n'
                    'Content-Length: 9\r\n\r\n'
                : 'HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\nmoved',
          );
      });
      final strict = HttpSubscriptionTransport(
        version: 'test',
        openFetchPass: (address, owner) async {
          await passes.allClosed().timeout(const Duration(milliseconds: 500));
          return passes.openPass(address, owner);
        },
      );
      addTearDown(strict.close);
      final url = at('provider.test', port: server.port);

      final response = await strict.getForUser(
        url,
        letThrough: leaveFor([url]),
      );

      expect(response.text, 'moved');
      expect(passes.refusedForAnother, 0);
    });

    test(
      'a permanent redirect reports the move though its host fails',
      () async {
        SecurityContext.defaultContext.setTrustedCertificatesBytes(
          utf8.encode(providerCertificate),
        );
        final secure = await HttpServer.bindSecure(
          InternetAddress.loopbackIPv4,
          0,
          providerServerContext(),
        );
        addTearDown(() => secure.close(force: true));
        final target = at('new.test', scheme: 'https', path: '/next');
        secure.listen((request) {
          request.response
            ..statusCode = HttpStatus.permanentRedirect
            ..headers.set(HttpHeaders.locationHeader, '$target')
            ..close();
        });
        final url = at('provider.test', scheme: 'https', port: secure.port);
        final response = await fetch(url, leaveFor([url]));
        expect(response.movedTo, target);
        expect(response.status, isA<TransportFailed>());
        expect(passes.asked, [
          'provider.test:${secure.port}',
          'new.test:${host.port}',
        ]);
      },
    );

    test('from https to http is neither followed nor asked about', () async {
      SecurityContext.defaultContext.setTrustedCertificatesBytes(
        utf8.encode(providerCertificate),
      );
      final secure = await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        providerServerContext(),
      );
      addTearDown(() => secure.close(force: true));
      final target = at('provider.test', path: '/moved');
      var asked = 0;
      secure.listen((request) {
        asked++;
        request.response
          ..statusCode = HttpStatus.found
          ..headers.set(HttpHeaders.locationHeader, '$target')
          ..close();
      });
      final url = at('provider.test', scheme: 'https', port: secure.port);

      expect(
        await fetch(url, leaveFor([url, target])),
        isA<FetchResponse>().having(
          (response) => response.status,
          'status',
          isA<InsecureRedirect>(),
        ),
      );
      expect(given.end, isNull);
      expect(asked, 1);
      expect(requests, isEmpty);
    });

    test('that the service refuses is asked once more', () async {
      redirectTo(at('provider.test', path: '/moved'));
      passes.replies.addAll([FetchPassReply.carried, FetchPassReply.refused]);
      final url = at('provider.test');

      expect((await fetch(url, leaveFor([url]))).text, 'moved');
    });
  });

  group('without an answer', () {
    test('the reply says whose end it was', () async {
      final url = at('provider.test');
      for (final (reply, ending) in [
        (FetchPassReply.noService, endsWith<NoServiceAnswer>()),
        (FetchPassReply.refused, endsWith<NotLetThrough>()),
        (FetchPassReply.wrongTarget, endsWith<NotLetThrough>()),
        (FetchPassReply.ended, endsWith<BrokenOff>()),
        (FetchPassReply.offline, failsWith(TransportFailure.unreachable)),
        (FetchPassReply.unreachable, failsWith(TransportFailure.unreachable)),
        (
          FetchPassReply.addressRejected,
          failsWith(TransportFailure.unreachable),
        ),
      ]) {
        passes
          ..asked.clear()
          ..replies.add(reply);
        // A refusal is asked once more.
        final tries = reply == FetchPassReply.refused ? 2 : 1;
        if (tries == 2) passes.replies.add(reply);

        expect(await fetch(url, leaveFor([url])), ending, reason: reply.name);
        expect(passes.asked, hasLength(tries), reason: reply.name);
      }
      expect(requests, isEmpty);
    });

    test('a pass that does not open was not let through', () async {
      final url = at('provider.test');
      passes.failure = 'FETCH_PASS_FAILED';
      expect(await fetch(url, leaveFor([url])), endsWith<NotLetThrough>());
    });

    test('a service that is not there is told', () async {
      final url = at('provider.test');
      passes.failure = 'FETCH_PASS_NO_SERVICE';

      expect(await fetch(url, leaveFor([url])), endsWith<NoServiceAnswer>());
    });

    test('a service that goes once the provider was asked leaves nothing to '
        'ask again under the same leave', () async {
      redirectTo(at('provider.test', path: '/moved'));
      passes.replies.addAll([FetchPassReply.carried, FetchPassReply.noService]);
      final url = at('provider.test');

      expect(await fetch(url, leaveFor([url])), endsWith<NotLetThrough>());
    });

    test('nor does one that goes after a host cut its TLS', () async {
      passes
        ..cutsRequests = true
        ..replies.addAll([FetchPassReply.carried, FetchPassReply.noService]);
      final leave = leaveFor([]);

      await transport.getForUser(
        at('provider.test', scheme: 'https'),
        letThrough: given = leave,
      );
      expect(leave.end, isA<BrokenOff>());

      expect(
        await fetch(at('moved.test', scheme: 'https'), leave),
        endsWith<NotLetThrough>(),
      );
    });

    test('a connection cut under the request is broken off', () async {
      passes.cutsRequests = true;
      final url = at('provider.test');

      expect(await fetch(url, leaveFor([url])), endsWith<BrokenOff>());
    });

    test('a connection cut in the TLS handshake is broken off', () async {
      passes.cutsRequests = true;
      final url = at('provider.test', scheme: 'https');

      expect(await fetch(url, leaveFor([url])), endsWith<BrokenOff>());
    });

    test('a certificate that is not trusted is a TLS failure', () async {
      final secure = await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        localhostServerContext(),
      );
      addTearDown(() => secure.close(force: true));
      secure.listen((_) {}, onError: (_) {});
      final url = at('provider.test', scheme: 'https', port: secure.port);

      expect(
        await fetch(url, leaveFor([url])),
        failsWith(TransportFailure.tls),
      );
    });

    test('a host that does not speak TLS is a TLS failure', () async {
      final plain = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(plain.close);
      plain.listen((client) {
        client.write('HTTP/1.1 400 Bad Request\r\n\r\n');
        client.listen((_) {}, onDone: client.destroy, onError: (_) {});
      });
      final url = at('provider.test', scheme: 'https', port: plain.port);

      expect(
        await fetch(url, leaveFor([url])),
        failsWith(TransportFailure.tls),
      );
    });
  });

  group('a cancel closes the connection', () {
    Future<void> cancelled(
      FetchLeave leave,
      Future<FetchResponse> response,
    ) async {
      expect(passes.open, 1);
      leave.cancel();

      expect(
        await response.timeout(const Duration(milliseconds: 500)),
        endsWith<BrokenOff>(),
      );
      await passes.allClosed().timeout(const Duration(milliseconds: 500));
    }

    test('and asks for no pass when it comes first', () async {
      final url = at('provider.test');

      expect(
        await fetch(url, leaveFor([url])..cancel()),
        endsWith<BrokenOff>(),
      );
      expect(passes.asked, isEmpty);
    });

    test('while a pass opens sends nothing through it', () async {
      final url = at('provider.test');
      final leave = given = leaveFor([url]);
      final opening = HttpSubscriptionTransport(
        version: 'test',
        openFetchPass: (address, owner) async {
          final pass = await passes.openPass(address, owner);
          leave.cancel();
          return pass;
        },
      );
      addTearDown(opening.close);

      expect(
        await opening.getForUser(url, letThrough: leave),
        endsWith<BrokenOff>(),
      );
      await expectLater(
        passes.connectArrived.future.timeout(const Duration(milliseconds: 300)),
        throwsA(isA<TimeoutException>()),
      );
      expect(requests, isEmpty);
    });

    test('and asks for no other between two tries at one', () async {
      passes.replies.add(FetchPassReply.refused);
      final url = at('provider.test');
      final leave = leaveFor([url]);
      final response = fetch(url, leave);
      await passes.connectArrived.future;
      await passes.allClosed();
      leave.cancel();

      expect(await response, endsWith<BrokenOff>());
      expect(passes.asked, hasLength(1));
    });

    test('while the reply is awaited', () async {
      passes.replyGate = Completer<void>();
      final url = at('provider.test');
      final leave = leaveFor([url]);
      final response = fetch(url, leave);
      await passes.connectArrived.future;

      await cancelled(leave, response);
    });

    test('in the middle of the TLS handshake', () async {
      passes.hostIsSilent = true;
      final url = at('provider.test', scheme: 'https');
      final leave = leaveFor([url]);
      final response = fetch(url, leave);
      await passes.bytesArrived.future;

      await cancelled(leave, response);
    });

    test('while the answer is awaited', () async {
      passes.hostIsSilent = true;
      final url = at('provider.test');
      final leave = leaveFor([url]);
      final response = fetch(url, leave);
      await passes.bytesArrived.future;

      await cancelled(leave, response);
    });
  });

  test('an address nobody can be asked about has no origin to name', () {
    expect(letThroughOriginOf('https://provider.test/s')?.port, 443);
    expect(letThroughOriginOf('http://provider.test/s')?.scheme, 'http');
    for (final address in [
      'http://nas/s',
      'https://10.0.0.2/s',
      'not a link',
    ]) {
      expect(letThroughOriginOf(address), isNull, reason: address);
    }
  });
}
