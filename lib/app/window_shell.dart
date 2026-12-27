// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/layout/shell_mode.dart';
import 'reduce_motion.dart';

/// Hands [builder] the shell the window holds: the device's own [device], or
/// the tablet's where a touch window is wide and high enough
/// (`ShellMode.forWindow`). The window is read from the view, above the app's
/// own `MediaQuery`.
///
/// The builder runs again only when the shell changes, as a window turns,
/// splits or unfolds, so the tree below keeps its state and nothing below
/// rebuilds for a resize that leaves the shell as it was. A desktop's or a
/// television's window never changes its shell, so it is not watched at all.
class WindowShell extends StatefulWidget {
  const WindowShell({required this.device, required this.builder, super.key});

  final ShellMode device;
  final Widget Function(BuildContext context, ShellMode shellMode) builder;

  @override
  State<WindowShell> createState() => _WindowShellState();
}

class _WindowShellState extends State<WindowShell> with WidgetsBindingObserver {
  late ShellMode _shell = _held();

  bool get _following => widget.device == ShellMode.mobile;

  ShellMode _held() {
    if (!_following) return widget.device;
    final view = View.of(context);

    return ShellMode.forWindow(
      widget.device,
      view.physicalSize / view.devicePixelRatio,
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(WindowShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _shell = _held();
  }

  @override
  void didChangeMetrics() {
    if (!_following) return;
    final held = _held();
    if (held != _shell) setState(() => _shell = held);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget shell = Builder(
      builder: (context) => widget.builder(context, _shell),
    );
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
      // The Windows embedder leaves Animation effects out of the view.
      shell = Consumer(
        builder:
            (context, ref, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: ref.watch(systemAnimationsDisabledProvider),
              ),
              child: child!,
            ),
        child: shell,
      );
    }
    return MediaQuery.fromView(view: View.of(context), child: shell);
  }
}
