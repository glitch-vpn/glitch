// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/vpn/diagnostics.dart';
import '../../../data/vpn/diagnostics_run.dart';

part 'diagnostics_restore.g.dart';

/// Puts the user's connection back after a run took it down. Diagnostics never
/// imports the home feature: the shell wires this to the home's own reconnect
/// (`lib/app/app_container.dart`), and where nothing is wired it does nothing.
@Riverpod(keepAlive: true)
Future<void> Function() diagnosticsRestore(Ref ref) => () async {};

/// Starts a run. The default is the real one; it is the seam a test replaces.
@Riverpod(keepAlive: true)
DiagnosticsStarter diagnosticsStarter(Ref ref) => startDiagnostics;
