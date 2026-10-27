// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';

/// The icon button whose accessible name is [label].
Finder findIconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is GlitchButton && widget.semanticLabel == label,
);

/// Answers the system clipboard for the current test and puts the platform
/// channel back when it ends. [onCopy] receives each text copied.
void captureClipboard(void Function(String? text) onCopy) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      onCopy((call.arguments as Map)['text'] as String?);
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}
