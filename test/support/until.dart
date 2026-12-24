// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// Waits until [holds]. The test's own time limit ends a wait for what never
/// comes.
Future<void> until(bool Function() holds) async {
  while (!holds()) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}
