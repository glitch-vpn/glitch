// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch_vpn/data/net/check_client.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch_vpn/data/vpn/diagnostics.dart';
import 'package:glitch_vpn/features/diagnostics/application/diagnostics_restore.dart'
    show diagnosticsStarterProvider;

/// Starts each run as a [FakeDiagnosticsRun] holding [initial]'s state for the
/// provider it was started over, and hands it to [onStarted].
Override fakeDiagnosticsStarter({
  required DiagnosticsProgress Function(ProviderWithServers provider) initial,
  void Function(FakeDiagnosticsRun run)? onStarted,
}) => diagnosticsStarterProvider.overrideWithValue(({
  required vpn,
  required client,
  required provider,
  required checkAddresses,
  required preferences,
  required geoAssetsDir,
  required restore,
  required notification,
}) {
  final run = FakeDiagnosticsRun(client, geoAssetsDir: geoAssetsDir)
    ..emit(initial(provider));
  onStarted?.call(run);
  return run;
});

/// A run a test drives by hand. Stopping it ends the stream with the last state
/// marked stopped, as the real one does.
class FakeDiagnosticsRun implements DiagnosticsRun {
  FakeDiagnosticsRun(this.client, {this.geoAssetsDir = ''});

  final CheckClient client;

  /// The folder of geo files the run was started with.
  final String geoAssetsDir;
  final _progress = StreamController<DiagnosticsProgress>();
  DiagnosticsProgress? latest;
  int stops = 0;

  @override
  Stream<DiagnosticsProgress> get progress => _progress.stream;

  void emit(DiagnosticsProgress state) {
    latest = state;
    _progress.add(state);
  }

  Future<void> end({bool stopped = false}) async {
    final last = latest!;
    emit(DiagnosticsProgress(servers: last.servers, stopped: stopped));
    client.close();
    await _progress.close();
  }

  @override
  Future<void> stop() async {
    stops++;
    if (!_progress.isClosed) await end(stopped: true);
  }
}
