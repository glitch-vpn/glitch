// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'first_run_import_launch.g.dart';

/// Whether a provider's import link started this run (OM5): the add step is
/// then left out of the first run, since the import is already under way.
@Riverpod(keepAlive: true)
class FirstRunImportLaunch extends _$FirstRunImportLaunch {
  @override
  bool build() => false;

  void mark() => state = true;
}
