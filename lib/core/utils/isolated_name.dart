// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// [name] wrapped in a first-strong isolate, so a right-to-left name inside a
/// left-to-right line (or the reverse) cannot reorder the words around it. A
/// name that came from a device has had its own bidi controls dropped.
String isolatedName(String name) => '\u2068$name\u2069';
