// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// Whether the body of the container around it is still crossfading into a
/// new one. The body's switcher reports through [GlitchBodySwapReporter]; the
/// container's route listens, so a hold on input counts its guard from the end
/// of the step's own motion as well as of the route's.
class GlitchBodySwaps extends ChangeNotifier {
  int _entering = 0;

  bool get moving => _entering > 0;

  void _enter() {
    _entering++;
    notifyListeners();
  }

  void _settle() {
    _entering--;
    notifyListeners();
  }
}

class GlitchBodySwapScope extends InheritedWidget {
  const GlitchBodySwapScope({
    required this.swaps,
    required super.child,
    super.key,
  });

  final GlitchBodySwaps swaps;

  static GlitchBodySwaps? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<GlitchBodySwapScope>()?.swaps;

  @override
  bool updateShouldNotify(GlitchBodySwapScope oldWidget) => false;
}

/// Wraps a body that enters through a switcher's [animation]: while the body is
/// coming in, the nearest [GlitchBodySwapScope] reports a swap moving. A body
/// that is leaving, or that stood from the start, reports nothing.
class GlitchBodySwapReporter extends StatefulWidget {
  const GlitchBodySwapReporter({
    required this.animation,
    required this.child,
    super.key,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  State<GlitchBodySwapReporter> createState() => _GlitchBodySwapReporterState();
}

class _GlitchBodySwapReporterState extends State<GlitchBodySwapReporter> {
  GlitchBodySwaps? _swaps;
  bool _entering = false;

  @override
  void initState() {
    super.initState();
    _swaps = GlitchBodySwapScope.maybeOf(context);
    widget.animation.addStatusListener(_onStatus);
    _report(widget.animation.status);
  }

  void _onStatus(AnimationStatus status) => _report(status);

  void _report(AnimationStatus status) {
    final entering = status == AnimationStatus.forward;
    if (entering == _entering) return;
    _entering = entering;
    if (entering) {
      _swaps?._enter();
    } else {
      _swaps?._settle();
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    if (_entering) _swaps?._settle();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
