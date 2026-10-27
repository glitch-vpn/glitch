// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

/// [text] as UTF-8 in standard padded base64.
String base64Of(String text) => base64.encode(utf8.encode(text));

/// A `vmess://` link in v2rayN's base64 JSON form.
String vmessJsonLink(Map<String, Object?> fields) =>
    'vmess://${base64.encode(utf8.encode(jsonEncode(fields)))}';
