// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui/glitch_toast.dart';
import '../core/utils/untrusted_input.dart';
import '../data/data_providers.dart';
import '../data/repositories/update_route_resetter.dart';
import '../i18n/translations.g.dart';
import 'route_observer.dart';

/// Tells the user where Download updates went when the server it named is gone
/// (NM21, NM22). The listening starts with the app, since the resets are
/// answered from launch, and a notice that arrives under an open container,
/// Download updates' own sheet included, waits until the screen is back on top.
class UpdateRouteResetListener extends ConsumerStatefulWidget {
  const UpdateRouteResetListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<UpdateRouteResetListener> createState() =>
      _UpdateRouteResetListenerState();
}

class _UpdateRouteResetListenerState
    extends ConsumerState<UpdateRouteResetListener>
    with RouteAware {
  final List<UpdateRouteReset> _waiting = [];
  bool _scheduled = false;
  ModalRoute<void>? _route;
  late final RouteObserver<ModalRoute<void>> _observer;

  @override
  void initState() {
    super.initState();
    _observer = ref.read(appRouteObserverProvider);
    ref.listenManual(updateRouteResetsProvider, (_, next) {
      if (next case AsyncData(:final value)) {
        _waiting.add(value);
        _announce();
      }
    });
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
  void didPopNext() => _announce();

  void _announce() {
    if (_scheduled || _waiting.isEmpty) return;

    _scheduled = true;
    // Whether a container is open is read a frame later, when the one that just
    // left has left the navigator.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _scheduled = false;
        if (!mounted || !(_route?.isCurrent ?? true)) return;
        _show();
      })
      ..ensureVisualUpdate();
  }

  void _show() {
    final toasts = GlitchToastMessenger.maybeOf(context);
    final labels = context.t.settings.updates;

    for (final reset in _waiting) {
      toasts?.show(
        type: GlitchToastType.warning,
        message: switch (reset) {
          ResetToProviderAuto(:final providerName) => labels.providerReset(
            provider: displayedText(providerName),
          ),
          ResetToDirectly() => labels.ownReset,
        },
      );
    }
    _waiting.clear();
  }

  @override
  void dispose() {
    _observer.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
