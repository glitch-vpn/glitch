// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:isolate';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'off_ui_thread.g.dart';

/// Runs [computation] on a worker isolate. Tests override [offUiThreadProvider]
/// so widget suites stay under FakeAsync or can hold a worker in flight.
typedef OffUiThread = Future<T> Function<T>(FutureOr<T> Function() computation);

Future<T> runOffUiThread<T>(FutureOr<T> Function() computation) =>
    Isolate.run(computation);

@Riverpod(keepAlive: true)
OffUiThread offUiThread(Ref ref) => runOffUiThread;
