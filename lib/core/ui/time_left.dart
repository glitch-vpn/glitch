// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import '../utils/timestamp_format.dart';

/// K24's time left, «4:12 left»: the minutes and seconds in `code-s` `fg` so the
/// digits do not shift, the word in `body-s` `strong-muted`. The Routing
/// Inspector puts a recording's dot before it, and a diagnostics run's line
/// ends in it.
class TimeLeft extends StatelessWidget {
  const TimeLeft({required this.left, super.key});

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

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: words.substring(0, at), style: wordStyle),
          TextSpan(
            text: time,
            style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
          ),
          TextSpan(text: words.substring(at + time.length), style: wordStyle),
        ],
      ),
      maxLines: 1,
      softWrap: false,
    );
  }
}
