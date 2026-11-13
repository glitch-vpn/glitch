// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/vpn/diagnostics.dart';
import '../../../data/vpn/diagnostics_run.dart';

part 'diagnostics_starter.g.dart';

/// Starts a run. The default is the real one; it is the seam a test replaces.
@Riverpod(keepAlive: true)
DiagnosticsStarter diagnosticsStarter(Ref ref) => startDiagnostics;
