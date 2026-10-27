// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_providers.dart';
import '../features/home/presentation/subscription_move.dart';
import 'route_observer.dart';

/// Puts a provider's move to the user over the home as soon as nothing else is
/// open: a drawer never opens another drawer and a sheet replaces the last, so
/// an offer that arrives under an open container waits until the home is back
/// on top. One offer is on screen at a time; the next follows its answer.
class MoveOfferListener extends ConsumerStatefulWidget {
  const MoveOfferListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<MoveOfferListener> createState() => _MoveOfferListenerState();
}

class _MoveOfferListenerState extends ConsumerState<MoveOfferListener>
    with RouteAware {
  bool _showing = false;
  ModalRoute<void>? _route;
  late final RouteObserver<ModalRoute<void>> _observer;

  @override
  void initState() {
    super.initState();
    _observer = ref.read(appRouteObserverProvider);
    // The stream says that something changed; what is waiting is read from the
    // offers themselves, which are never a step behind it.
    ref.listenManual(moveOfferProvider, (_, _) => _offer());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (identical(route, _route)) return;

    _observer.unsubscribe(this);
    _route = route;
    if (route != null) _observer.subscribe(this, route);
  }

  @override
  void didPopNext() => _offer();

  void _offer() {
    if (_showing || !mounted) return;
    if (ref.read(moveOffersProvider).next == null) return;

    _showing = true;
    // Whether a container is open is read a frame later, when the one that just
    // left has left the navigator; an offer that finds one open waits for
    // `didPopNext`.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) async {
        var shown = false;
        try {
          final offer = ref.read(moveOffersProvider).next;
          if (mounted && offer != null && (_route?.isCurrent ?? true)) {
            shown = true;
            await showSubscriptionMove(context, ref, offer);
          }
        } finally {
          _showing = false;
        }
        if (shown && mounted) _offer();
      })
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    _observer.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
