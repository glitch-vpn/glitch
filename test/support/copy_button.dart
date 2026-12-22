// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/utils/platform_channels.dart';

/// The icon button whose accessible name is [label].
Finder findIconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is GlitchButton && widget.semanticLabel == label,
);

/// Answers the system clipboard for the current test and puts the platform
/// channel back when it ends. [onCopy] receives each text copied.
void captureClipboard(void Function(String? text) onCopy) =>
    _capture(SystemChannels.platform, (call) {
      if (call.method == 'Clipboard.setData') {
        onCopy((call.arguments as Map)['text'] as String?);
      }
    });

/// [captureClipboard] for what is copied as a secret. The two never stand in for
/// each other, so a test of a secret fails when its button copies it plain.
void captureSecretClipboard(void Function(String? text) onCopy) =>
    _capture(secretClipboardChannel, (call) {
      if (call.method == 'copy') onCopy(call.arguments as String?);
    });

void _capture(MethodChannel channel, void Function(MethodCall call) onCall) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    onCall(call);
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}
