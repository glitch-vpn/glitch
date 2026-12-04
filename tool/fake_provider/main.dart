// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'server.dart';

const _usage = '''
usage: dart run tool/fake_provider/main.dart [--port 18580] [--host 127.0.0.1]

Starts a local fake subscription provider for manual and agent QA walks.''';

Future<void> main(List<String> arguments) async {
  var port = defaultFakeProviderPort;
  var host = '127.0.0.1';

  for (var i = 0; i < arguments.length; i++) {
    final argument = arguments[i];
    switch (argument) {
      case '-h':
      case '--help':
        stdout.writeln(_usage);
        return;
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
      case '--host':
        if (i + 1 >= arguments.length) {
          stderr.writeln('Missing value after $argument');
          exitCode = 64;
          return;
        }
        host = arguments[++i];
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
        } else if (argument.startsWith('--host=')) {
          host = argument.substring('--host='.length);
        } else {
          stderr.writeln('Unknown argument: $argument');
          stderr.writeln(_usage);
          exitCode = 64;
          return;
        }
    }
  }

  final server = await FakeProviderServer.start(
    host: host,
    port: port,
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
}
