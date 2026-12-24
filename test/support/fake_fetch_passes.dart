// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:glitch/core/result.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show FetchPass, FetchPassReply;

/// The core and the Windows service as a fetch meets them: a loopback listener
/// for one connection, one connection at a time, and an end at the first byte
/// sent before the reply. Every host stands on this machine's loopback.
class FakeFetchPasses {
  /// The targets passes were opened for, as `host:port`.
  final asked = <String>[];

  /// What the next CONNECTs are answered, in order; carried once it is empty.
  final replies = <FetchPassReply>[];

  /// What opening a pass fails with, when it does.
  FetchPassFailure? failure;

  /// Holds each reply until it completes.
  Completer<void>? replyGate;

  /// Leaves a carried connection without a host behind it.
  bool hostIsSilent = false;

  /// Closes a carried connection at the request's first byte.
  bool cutsRequests = false;

  /// Whether a byte came before the reply.
  bool sentEarly = false;

  /// Completes as a CONNECT arrives, and as a carried connection takes bytes.
  final connectArrived = Completer<void>();
  final bytesArrived = Completer<void>();

  /// How many connections are open now, and how many were refused for that.
  int open = 0;
  int refusedForAnother = 0;

  final _listeners = <ServerSocket>[];

  Future<Result<FetchPass, FetchPassFailure>> openPass(
    String host,
    int port, {
    required bool Function() cancelled,
  }) async {
    asked.add('$host:$port');
    if (failure case final failure?) return Err(failure);
    final listener = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    _listeners.add(listener);
    unawaited(
      listener.first.then((client) {
        unawaited(listener.close());
        return _serve(client, host, port);
      }, onError: (_) {}),
    );
    return Ok(FetchPass(port: listener.port, user: 'user', password: 'secret'));
  }

  Future<void> close() async {
    for (final listener in _listeners) {
      await listener.close();
    }
  }

  /// Until nothing is open, which a test bounds itself.
  Future<void> allClosed() async {
    while (open > 0) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  Future<void> _serve(Socket client, String host, int port) async {
    final another = open > 0;
    open++;
    final held = <int>[];
    var wake = Completer<void>();
    Socket? upstream;
    var carried = false;
    client.listen(
      (chunk) {
        if (carried && !bytesArrived.isCompleted) bytesArrived.complete();
        if (carried && cutsRequests) {
          client.destroy();
          return;
        }
        if (upstream case final upstream?) {
          upstream.add(chunk);
          return;
        }
        held.addAll(chunk);
        if (!wake.isCompleted) wake.complete();
      },
      onDone: () {
        open--;
        upstream?.destroy();
        client.destroy();
      },
      onError: (_) {},
    );
    unawaited(client.done.then((_) {}, onError: (_) {}));

    Future<List<int>> take(int count) async {
      while (held.length < count) {
        wake = Completer<void>();
        await wake.future;
      }
      final taken = held.sublist(0, count);
      held.removeRange(0, count);
      return taken;
    }

    await take((await take(2))[1]);
    client.add([5, 2]);
    await take(1);
    final user = utf8.decode(await take((await take(1))[0]));
    final password = utf8.decode(await take((await take(1))[0]));
    if (user != 'user' || password != 'secret') {
      client.destroy();
      return;
    }
    client.add([1, 0]);
    await take(4);
    final name = utf8.decode(await take((await take(1))[0]));
    final portBytes = await take(2);
    if (!connectArrived.isCompleted) connectArrived.complete();
    if (replyGate case final gate?) await gate.future;
    if (held.isNotEmpty) sentEarly = true;

    final FetchPassReply reply;
    if (name != host || (portBytes[0] << 8 | portBytes[1]) != port) {
      reply = FetchPassReply.wrongTarget;
    } else if (another) {
      refusedForAnother++;
      reply = FetchPassReply.refused;
    } else {
      reply = replies.isEmpty ? FetchPassReply.carried : replies.removeAt(0);
    }
    if (reply == FetchPassReply.carried && !hostIsSilent && !cutsRequests) {
      final host = await Socket.connect(InternetAddress.loopbackIPv4, port);
      // Destroying the connection would drop what it has not sent yet.
      host.listen(
        client.add,
        onDone: () => unawaited(client.close()),
        onError: (_) {},
      );
      unawaited(host.done.then((_) {}, onError: (_) {}));
      upstream = host;
    }
    carried = reply == FetchPassReply.carried;
    client.add([5, reply.code, 0, 1, 0, 0, 0, 0, 0, 0]);
    if (!carried) await client.close();
  }
}
