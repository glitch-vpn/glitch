// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/inspector_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../i18n/translations.g.dart';
import '../application/inspector_recording.dart';

/// K24's mark of a recording that runs: 8, round, `danger`, breathing from 1
/// to 0.35 and back over 1.6 s, still under reduced motion.
class RecordingDot extends StatefulWidget {
  const RecordingDot({super.key});

  static const size = 8.0;
  static const period = Duration(milliseconds: 1600);
  static const dimmest = 0.35;

  @override
  State<RecordingDot> createState() => _RecordingDotState();
}

class _RecordingDotState extends State<RecordingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: RecordingDot.period,
  );

  late final Animation<double> _opacity = TweenSequence([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: RecordingDot.dimmest,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 1,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: RecordingDot.dimmest,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 1,
    ),
  ]).animate(_breath);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _breath.stop();
      _breath.value = 0;
    } else if (!_breath.isAnimating) {
      _breath.repeat();
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final size = RecordingDot.size * tokens.metrics.scale;
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _opacity,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tokens.colors.danger,
          ),
        ),
      ),
    );
  }
}

/// K24's time left: the dot, 8, then «4:12 left», the minutes and seconds in
/// `code-s` `fg` so the digits do not shift and the word in `body-s`
/// `strong-muted`. It ticks once a second while it is on screen.
class RecordingClock extends ConsumerStatefulWidget {
  const RecordingClock({required this.endsAt, super.key});

  final DateTime endsAt;

  @override
  ConsumerState<RecordingClock> createState() => _RecordingClockState();
}

class _RecordingClockState extends ConsumerState<RecordingClock> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && TickerMode.valuesOf(context).enabled) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Subscribed, so the clock redraws at once when tickers come back.
    TickerMode.valuesOf(context);
    return RecordingTimeLeft(
      left: widget.endsAt.difference(ref.read(clockProvider)()),
    );
  }
}

/// The dot and the words of a time left, `left` ahead of a recording's end.
class RecordingTimeLeft extends StatelessWidget {
  const RecordingTimeLeft({required this.left, super.key});

  final Duration left;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final time = formatTimeLeft(left);
    final words = context.t.inspector.timeLeft(time: time);
    final at = words.indexOf(time);
    final wordStyle = tokens.typography.bodyS.copyWith(
      color: tokens.colors.strongMuted,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacingXs,
      children: [
        const RecordingDot(),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: words.substring(0, at), style: wordStyle),
              TextSpan(
                text: time,
                style: tokens.typography.codeS.copyWith(
                  color: tokens.colors.fg,
                ),
              ),
              TextSpan(
                text: words.substring(at + time.length),
                style: wordStyle,
              ),
            ],
          ),
          maxLines: 1,
          softWrap: false,
        ),
      ],
    );
  }
}

/// What the buffer holds once the recording has stopped: `body-s` `muted-fg`.
class RecordingCount extends StatelessWidget {
  const RecordingCount({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      context.t.routeCountText(count),
      maxLines: 1,
      softWrap: false,
      style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
    );
  }
}

/// K24's status: the time left while a recording runs, the count once it has
/// stopped, nothing before the first recording and after Clear.
class RecordingStatus extends StatelessWidget {
  const RecordingStatus({required this.recording, super.key});

  final InspectorRecordingState recording;

  @override
  Widget build(BuildContext context) {
    final endsAt = recording.endsAt;
    if (recording.isRecording && endsAt != null) {
      return RecordingClock(endsAt: endsAt);
    }
    if (recording.phase == RecordingPhase.stopped && recording.count > 0) {
      return RecordingCount(count: recording.count);
    }
    return const SizedBox.shrink();
  }
}

/// K24's button: Stop while a recording runs, Start recording otherwise, the
/// F1 secondary in one place. [size] is compact on the phone's line.
class RecordingButton extends StatelessWidget {
  const RecordingButton({
    required this.recording,
    required this.onPressed,
    this.size = GlitchButtonSize.regular,
    super.key,
  });

  final bool recording;
  final VoidCallback onPressed;
  final GlitchButtonSize size;
  @override
  Widget build(BuildContext context) {
    final translations = context.t.inspector;
    return GlitchButton.secondary(
      label:
          recording ? translations.stopRecording : translations.startRecording,
      size: size,
      onPressed: onPressed,
    );
  }
}
