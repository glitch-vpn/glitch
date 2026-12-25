// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/layout/shell_mode.dart';
import 'desktop_window.dart';
import 'first_run/first_run_gate.dart';
import 'shell/shell_mode_provider.dart';

part 'window_sizer.g.dart';

/// Asks the window to take a shell's frame and completes once it has. The
/// resize reports its own failure, so a caller only waits for it to land.
@Riverpod(keepAlive: true)
Future<void> Function(ShellMode mode) windowResizer(Ref ref) => resizeToShell;

/// Completes with the window, still hidden, as large as the first page's shell,
/// so it is shown once at its size.
Future<void> sizeWindowForFirstPage(ProviderContainer container) async {
  await firstPageKnown(container);
  await container.read(windowResizerProvider)(
    container.read(shellModeProvider),
  );
}

/// The shell the tree draws: the one the user chose, held back until the window
/// is as large as its frame. A start that knows the stored shell has sized the
/// window for it ([sizeWindowForFirstPage]). Where the store answers later, the
/// window opens at the simple frame and grows, so the advanced shell is never
/// drawn into a window too small for it.
///
/// A smaller shell is drawn at once, and the window shrinks around it. Watched
/// from the composition root; nothing else reads it.
@Riverpod(keepAlive: true)
class DrawnShellMode extends _$DrawnShellMode {
  /// Numbers each request, so a resize that lands after a newer choice does not
  /// draw the older one.
  int _request = 0;

  @override
  ShellMode build() {
    ref.listen(shellModeProvider, (_, chosen) => unawaited(_follow(chosen)));
    final chosen = ref.read(shellModeProvider);
    unawaited(ref.read(windowResizerProvider)(chosen));
    return chosen;
  }

  Future<void> _follow(ShellMode chosen) async {
    final request = ++_request;
    final resized = ref.read(windowResizerProvider)(chosen);
    if (!hasDesktopWindow || !_outgrows(state.frame, chosen.frame)) {
      state = chosen;
      return;
    }

    await resized;
    if (request == _request && ref.mounted) state = chosen;
  }

  bool _outgrows(Size drawn, Size frame) =>
      frame.width > drawn.width || frame.height > drawn.height;
}
