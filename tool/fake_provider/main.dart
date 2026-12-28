// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import '../../test/support/localhost_certificate.dart';
import 'server.dart';
import 'vless_server.dart';

const _usage = '''
usage: dart run tool/fake_provider/main.dart [--port 18580] [--live [--address <ip>]]

Starts a loopback-only fake subscription provider for manual and agent QA walks.
With --live, /sub/live hands out a server that runs beside it. --address has that
server listen where another machine of the local network reaches it. Behind that
server, http://$providerBehindServer lists another, which is reached over TLS.''';

Future<void> main(List<String> arguments) async {
  var port = defaultFakeProviderPort;
  var live = false;
  InternetAddress? address;

  for (var i = 0; i < arguments.length; i++) {
    final argument = arguments[i];
    switch (argument) {
      case '-h':
      case '--help':
        stdout.writeln(_usage);
        return;
      case '--live':
        live = true;
      case '--address' when i + 1 < arguments.length:
        address = InternetAddress(arguments[++i]);
      case '--port':
      case '-p':
        if (i + 1 >= arguments.length) {
          stderr.writeln('Missing value after $argument');
          exitCode = 64;
          return;
        }
        final parsed = int.tryParse(arguments[++i]);
        if (parsed == null || parsed < 0 || parsed > 65535) {
          stderr.writeln('Invalid port: ${arguments[i]}');
          exitCode = 64;
          return;
        }
        port = parsed;
      default:
        if (argument.startsWith('--port=')) {
          final raw = argument.substring('--port='.length);
          final parsed = int.tryParse(raw);
          if (parsed == null || parsed < 0 || parsed > 65535) {
            stderr.writeln('Invalid port: $raw');
            exitCode = 64;
            return;
          }
          port = parsed;
        } else {
          stderr.writeln('Unknown argument: $argument');
          stderr.writeln(_usage);
          exitCode = 64;
          return;
        }
    }
  }

  Future<FakeVlessServer> startServer(
    String name, {
    ServerCertificate? certificate,
  }) => FakeVlessServer.start(
    name: name,
    address: address,
    onAsked: (place) => stdout.writeln('$name was asked for $place'),
    certificate: certificate,
  );
  final liveServer = live ? await startServer('Harbor 01') : null;
  final encryptedServer =
      live
          ? await startServer(
            'Kestrel 02',
            certificate: (
              context: localhostServerContext(),
              pem: localhostCertificate,
            ),
          )
          : null;
  if (liveServer != null && encryptedServer != null) {
    liveServer.subscription = encryptedServer.link;
    encryptedServer
      ..subscription = encryptedServer.link
      ..isSlow = true;
    stdout.writeln('Harbor 01 answers: ${liveServer.page}');
    stdout.writeln(
      'Kestrel 02 is on port ${Uri.parse(encryptedServer.link).port}',
    );
  }
  final server = await FakeProviderServer.start(
    port: port,
    liveLinks: [if (liveServer != null) liveServer.link],
    onLog: stdout.writeln,
  );
  stdout.writeln(
    'Fake provider listening on ${server.baseUri} (Ctrl+C to stop)',
  );

  final stopped = Completer<void>();
  late final StreamSubscription<ProcessSignal> sigint;
  StreamSubscription<ProcessSignal>? sigterm;

  Future<void> shutdown(ProcessSignal _) async {
    if (stopped.isCompleted) return;
    stopped.complete();
  }

  sigint = ProcessSignal.sigint.watch().listen(shutdown);
  if (!Platform.isWindows) {
    sigterm = ProcessSignal.sigterm.watch().listen(shutdown);
  }

  await stopped.future;
  await sigint.cancel();
  await sigterm?.cancel();
  await server.close();
  await liveServer?.close();
  await encryptedServer?.close();
}
