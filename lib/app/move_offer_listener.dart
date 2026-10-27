// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_providers.dart';
import '../features/home/presentation/subscription_move.dart';

/// How often an offer that found a container open looks again. A container
/// that sits over the home does not tell the home it has gone.
const _recheckInterval = Duration(milliseconds: 500);

/// Puts a provider's move to the user over the home as soon as nothing else is
/// open: a drawer never opens another drawer and a sheet replaces the last, so
/// an offer that arrives under an open container waits for it to close. One
/// offer is on screen at a time; the next follows its answer.
class MoveOfferListener extends ConsumerStatefulWidget {
  const MoveOfferListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<MoveOfferListener> createState() => _MoveOfferListenerState();
}

class _MoveOfferListenerState extends ConsumerState<MoveOfferListener> {
  bool _showing = false;
  Timer? _waiting;

  @override
  void initState() {
    super.initState();
    // The stream says that something changed; what is waiting is read from the
    // offers themselves, which are never a step behind it.
    ref.listenManual(moveOfferProvider, (_, _) => _offer());
  }

  void _offer() {
    if (_showing || !mounted) return;
    final offer = ref.read(moveOffersProvider).next;
    if (offer == null) {
      _stopWaiting();
      return;
    }

    _showing = true;
    // Whether a container is open is read a frame later, when the one that just
    // left has left the navigator.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) async {
        var shown = false;
        try {
          if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
            shown = true;
            _stopWaiting();
            await showSubscriptionMove(context, ref, offer);
          } else {
            _waiting ??= Timer.periodic(_recheckInterval, (_) => _offer());
          }
        } finally {
          _showing = false;
        }
        if (shown && mounted) _offer();
      })
      ..ensureVisualUpdate();
  }

  void _stopWaiting() {
    _waiting?.cancel();
    _waiting = null;
  }

  @override
  void dispose() {
    _stopWaiting();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
