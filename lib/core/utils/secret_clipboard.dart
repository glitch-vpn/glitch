// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'platform_channels.dart';

/// Copies a server's link, a subscription's address or a password, marked as a
/// secret: Android 13 and later hides it in the preview of what was copied, and
/// Windows keeps it out of the clipboard's history and its sync.
Future<void> copySecret(String text) => switch (defaultTargetPlatform) {
  TargetPlatform.android ||
  TargetPlatform.windows => secretClipboardChannel.invokeMethod('copy', text),
  _ => Clipboard.setData(ClipboardData(text: text)),
};
