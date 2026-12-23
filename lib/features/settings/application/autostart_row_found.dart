// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'autostart_row_found.g.dart';

/// The Start automatically row the update window's link opens on (F19 found).
///
/// [animated] holds the fill, then fades it. A frame that must keep the fill
/// sets [animated] false.
class AutostartRowHighlight {
  const AutostartRowHighlight({this.visible = false, this.animated = true});

  final bool visible;
  final bool animated;

  static const none = AutostartRowHighlight();
}

@riverpod
class AutostartRowFound extends _$AutostartRowFound {
  KeepAliveLink? _pending;

  @override
  AutostartRowHighlight build() => AutostartRowHighlight.none;

  void show() {
    if (state.visible) return;
    // The link can arrive before Settings has loaded its preferences.
    _pending = ref.keepAlive();
    state = const AutostartRowHighlight(visible: true);
  }

  /// Once mounted, the row's subscription owns the highlight.
  void shown() {
    _pending?.close();
    _pending = null;
  }

  void clear() => state = AutostartRowHighlight.none;
}
