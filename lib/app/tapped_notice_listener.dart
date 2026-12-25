// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tapped_notice_source.dart';

/// Tells [onTapped] of each notice tapped in the system's shade, the one that
/// opened the app included. That one waits until this is on screen, so a tap
/// while the app was not running opens it too.
class TappedNoticeListener extends ConsumerStatefulWidget {
  const TappedNoticeListener({
    required this.onTapped,
    required this.child,
    super.key,
  });

  final ValueChanged<int> onTapped;
  final Widget child;

  @override
  ConsumerState<TappedNoticeListener> createState() =>
      _TappedNoticeListenerState();
}

class _TappedNoticeListenerState extends ConsumerState<TappedNoticeListener> {
  late final StreamSubscription<int> _taps;

  @override
  void initState() {
    super.initState();
    final source = ref.read(tappedNoticeSourceProvider);
    _taps = source.tapped.listen((noticeId) => widget.onTapped(noticeId));
    unawaited(
      source.takeLaunchNotice().then((noticeId) {
        if (mounted && noticeId != null) widget.onTapped(noticeId);
      }),
    );
  }

  @override
  void dispose() {
    unawaited(_taps.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
