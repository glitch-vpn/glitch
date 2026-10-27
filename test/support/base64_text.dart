// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

/// [text] as the base64 a deep link's payload is written in.
String base64Text(String text) => base64.encode(utf8.encode(text));
