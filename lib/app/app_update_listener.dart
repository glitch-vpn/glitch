// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/updates/app_update.dart';
import 'app_update_window.dart';
import 'route_observer.dart';

/// Puts the «new version» window over the home once per version, as soon as
/// nothing else is open, and runs the daily check at launch and whenever the
/// app comes back to the front.
class AppUpdateListener extends ConsumerStatefulWidget {
  const AppUpdateListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppUpdateListener> createState() => _AppUpdateListenerState();
}

class _AppUpdateListenerState extends ConsumerState<AppUpdateListener>
    with RouteAware {
  bool _showing = false;
  ModalRoute<void>? _route;
  late final RouteObserver<ModalRoute<void>> _observer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _observer = ref.read(appRouteObserverProvider);
    ref.listenManual(
      appUpdateProvider.select((state) => state.offer?.version),
      (_, _) => _offer(),
    );
    _lifecycle = AppLifecycleListener(onResume: _checkDaily);
    _checkDaily();
  }

  void _checkDaily() => ref.read(appUpdateProvider.notifier).checkDaily();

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
    if (ref.read(appUpdateProvider).offer == null) return;

    _showing = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) async {
        try {
          final release = ref.read(appUpdateProvider).offer;
          if (mounted && release != null && (_route?.isCurrent ?? true)) {
            await ref
                .read(appUpdateProvider.notifier)
                .windowShown(release.version);
            if (mounted) await showAppUpdateWindow(context, ref, release);
          }
        } finally {
          _showing = false;
        }
      })
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _observer.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
