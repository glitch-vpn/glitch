// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

int _counter = 0;

/// A process-unique suffix for a scratch file or directory name, so two writes
/// racing on the same target never collide on the temporary name they build
/// under before renaming into place.
String uniqueTempSuffix() =>
    '${DateTime.now().microsecondsSinceEpoch}-${_counter++}';
