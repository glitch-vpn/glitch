// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

/// Whether [error] says that the disk has no room left: `ENOSPC`, and
/// `ERROR_HANDLE_DISK_FULL` and `ERROR_DISK_FULL` of Windows.
bool isDiskFull(Object error) =>
    error is FileSystemException &&
    (Platform.isWindows ? const {39, 112} : const {28}).contains(
      error.osError?.errorCode,
    );
