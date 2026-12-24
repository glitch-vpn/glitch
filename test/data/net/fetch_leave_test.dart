// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_route.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show FetchPassReply;

import '../../support/fake_fetch_passes.dart';
import '../../support/fake_transport.dart';
import '../../support/localhost_certificate.dart';

/// Routes that count how often they were asked for.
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
      refusedPassWait: const Duration(milliseconds: 20),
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
      FetchLeave({for (final address in addresses) FetchOrigin.of(address)});

  Future<FetchResponse> fetch(Uri url, FetchLeave leave) =>
      transport.getForUser(
        url,
        etag: '"stored"',
        lastModified: 'yesterday',
        hwid: 'device',
        letThrough: leave,
      );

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

  Matcher endsWith<T extends LetThroughEnd>() =>
      isA<FetchResponse>().having((r) => r.letThroughEnd, 'end', isA<T>());

  Matcher failsWith(TransportFailure failure) => isA<FetchResponse>()
      .having((r) => r.letThroughEnd, 'end', isNull)
      .having((r) => (r.status as TransportFailed).failure, 'failure', failure);

  group('a fetch that is let through', () {
    test('asks its address once, over a pass and no other route', () async {
      final url = at('provider.test');

      final response = await fetch(url, leaveFor([url]));

      expect(response.text, 'the list');
      expect(response.letThroughEnd, isNull);
      expect(response.everyHopOnUsersNetwork, isFalse);
      expect(passes.asked, ['provider.test:${host.port}']);
      expect(routes.asked, 0);
      final headers = requests.single.headers;
      expect(headers.value(HttpHeaders.ifNoneMatchHeader), isNull);
      expect(headers.value(HttpHeaders.ifModifiedSinceHeader), isNull);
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

    test('closing the transport ends an open pass', () async {
      passes.hostIsSilent = true;
      final url = at('provider.test');
      final response = fetch(url, leaveFor([url]));
      await passes.bytesArrived.future;
      transport.close();

      expect(await response, endsWith<BrokenOff>());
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

    test('a cancelled wait never opens another pass', () async {
      final first = at('first.test');
      final second = at('second.test');
      final gate = passes.replyGate = Completer<void>();
      final downloading = fetch(first, leaveFor([first]));
      await passes.connectArrived.future;
      final leave = leaveFor([second]);
      final next = fetch(second, leave);
      leave.cancel();
      expect(await next, endsWith<BrokenOff>());
      gate.complete();
      await downloading;
      await pumpEventQueue();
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

    test('sends nothing to an origin that was not told', () async {
      final told = at('provider.test');
      for (final other in [
        at('another.test'),
        at('provider.test', port: host.port + 1),
        at('provider.test', scheme: 'https'),
      ]) {
        final response = await fetch(other, leaveFor([told]));

        expect(
          (response.letThroughEnd! as NeedsOrigin).origin,
          FetchOrigin.of(other),
        );
      }
      expect(passes.asked, isEmpty);
    });

    test('is never made to an address on the user\'s network', () async {
      final url = at('nas');

      expect(
        await fetch(url, leaveFor([url])),
        failsWith(TransportFailure.unreachable),
      );
      expect(passes.asked, isEmpty);
    });

    test('is one: the same leave carries no second one', () async {
      final url = at('provider.test');
      final leave = leaveFor([url]);
      expect((await fetch(url, leave)).text, 'the list');

      expect(await fetch(url, leave), endsWith<NotLetThrough>());
      expect(passes.asked, hasLength(1));
      expect(requests, hasLength(1));
    });

    test('is spent by a download that ended without an answer', () async {
      final url = at('provider.test');
      final leave = leaveFor([url]);
      passes.replies.add(FetchPassReply.unreachable);
      expect(await fetch(url, leave), failsWith(TransportFailure.unreachable));

      expect(await fetch(url, leave), endsWith<NotLetThrough>());
      expect(requests, isEmpty);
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
      'to an origin that was not told names it and sends it nothing',
      () async {
        final target = at('cdn.test', path: '/moved');
        redirectTo(target);
        final url = at('provider.test');

        final first = await fetch(url, leaveFor([url]));

        expect(
          (first.letThroughEnd! as NeedsOrigin).origin,
          FetchOrigin.of(target),
        );
        expect(passes.asked, ['provider.test:${host.port}']);

        expect((await fetch(url, leaveFor([url, target]))).text, 'moved');
      },
    );

    test('from http to https of the same host is another origin', () async {
      redirectTo(at('provider.test', scheme: 'https', path: '/moved'));
      final url = at('provider.test');

      final response = await fetch(url, leaveFor([url]));

      expect(
        (response.letThroughEnd! as NeedsOrigin).origin.isEncrypted,
        isTrue,
      );
    });

    test('into the user\'s network is not followed', () async {
      redirectTo(at('192.168.1.1', path: '/moved'));
      final url = at('provider.test');

      expect(
        await fetch(url, leaveFor([url])),
        failsWith(TransportFailure.unreachable),
      );
      expect(passes.asked, hasLength(1));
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

        expect(await fetch(url, leaveFor([url])), ending, reason: reply.name);
        expect(passes.asked, hasLength(1), reason: reply.name);
      }
      expect(requests, isEmpty);
    });

    test('a pass that does not open was not let through', () async {
      final url = at('provider.test');
      passes.failure = const FetchPassUnavailable();
      expect(await fetch(url, leaveFor([url])), endsWith<NotLetThrough>());

      passes.failure = const FetchPassAddressUnusable();
      expect(
        await fetch(url, leaveFor([url])),
        failsWith(TransportFailure.unreachable),
      );
    });

    test('a service that is not there is told from one that runs and knows no '
        'passes', () async {
      final url = at('provider.test');
      Matcher unanswered({required bool running}) =>
          isA<FetchResponse>().having(
            (r) => (r.letThroughEnd! as NoServiceAnswer).running,
            'running',
            running,
          );
      passes.replies.add(FetchPassReply.noService);
      expect(await fetch(url, leaveFor([url])), unanswered(running: true));

      passes.failure = const FetchPassServiceNotRunning();
      expect(await fetch(url, leaveFor([url])), unanswered(running: false));
    });

    test('a service that goes once the provider was asked leaves nothing to '
        'ask again under the same leave', () async {
      redirectTo(at('provider.test', path: '/moved'));
      passes.replies.addAll([FetchPassReply.carried, FetchPassReply.noService]);
      final url = at('provider.test');

      expect(await fetch(url, leaveFor([url])), endsWith<NotLetThrough>());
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
      final leave = leaveFor([url]);
      final opening = HttpSubscriptionTransport(
        version: 'test',
        openFetchPass: (host, port, {required cancelled}) async {
          final pass = await passes.openPass(host, port, cancelled: cancelled);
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
      redirectTo(at('provider.test', path: '/moved'));
      passes.replies.addAll([FetchPassReply.carried, FetchPassReply.refused]);
      final patient = HttpSubscriptionTransport(
        version: 'test',
        stallTimeout: const Duration(seconds: 2),
        openFetchPass: passes.openPass,
        refusedPassWait: const Duration(milliseconds: 300),
      );
      addTearDown(patient.close);
      final url = at('provider.test');
      final leave = leaveFor([url]);
      final response = patient.getForUser(url, letThrough: leave);
      while (passes.asked.length < 2) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      await passes.allClosed();
      leave.cancel();

      expect(await response, endsWith<BrokenOff>());
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(passes.asked, hasLength(2));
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
    expect(letThroughOriginOf('http://provider.test/s')?.isEncrypted, isFalse);
    for (final address in [
      'http://nas/s',
      'https://10.0.0.2/s',
      'not a link',
    ]) {
      expect(letThroughOriginOf(address), isNull, reason: address);
    }
  });

  test('an origin keeps its host out of a log', () {
    expect(
      '${FetchOrigin.of(Uri.parse('https://provider.test/token'))}',
      isNot(contains('provider')),
    );
  });
}
