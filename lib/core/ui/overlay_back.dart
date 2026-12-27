// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Hands the system's Back to what stands open in an overlay of its own. It
/// stands above `MaterialApp`, so it is asked before the app's navigator: a
/// route tells every `PopScope` in it of one Back, and the page's own would act
/// beside the menu's.
class OverlayBackHost extends StatefulWidget {
  const OverlayBackHost({required this.builder, super.key});

  /// Builds the `MaterialApp`, which takes `onNavigationNotification` as its own.
  final Widget Function(
    BuildContext context,
    NotificationListenerCallback<NavigationNotification>
    onNavigationNotification,
  )
  builder;

  @override
  State<OverlayBackHost> createState() => _OverlayBackHostState();
}

class _OverlayBackHostState extends State<OverlayBackHost>
    with WidgetsBindingObserver {
  final _open = <OverlayBack>[];

  /// What the navigator and the page last said of Back, with no menu counted.
  bool _pageTakesBack = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    final taker = _open.reversed.where((open) => open._isInFront).firstOrNull;
    taker?._close();
    return taker != null;
  }

  bool _onNavigationNotification(NavigationNotification notification) {
    _pageTakesBack = notification.canHandlePop;
    _tellAndroid();
    return true;
  }

  /// A predictive Back is sent to the app only where it has said that it takes
  /// one; the page alone may leave it to the system, which closes the app. No
  /// `PopScope` says it: that would also refuse a close the app itself asks for,
  /// as a link that arrives does of the sheet under the menu.
  void _tellAndroid() {
    // As WidgetsApp's own handler, which this one replaces.
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle == null || lifecycle == AppLifecycleState.detached) return;
    unawaited(
      SystemNavigator.setFrameworkHandlesBack(
        _pageTakesBack || _open.isNotEmpty,
      ),
    );
  }

  void _add(OverlayBack open) {
    _open.add(open);
    _tellAndroid();
  }

  void _remove(OverlayBack open) {
    _open.remove(open);
    _tellAndroid();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _onNavigationNotification);
}

/// The system's Back while something stands open over a page in an overlay and
/// not on a route: Back closes that, and nothing behind it.
class OverlayBack {
  OverlayBack(this._close);

  final VoidCallback _close;
  ModalRoute<Object?>? _route;
  _OverlayBackHostState? _host;

  /// A route pushed over the page takes Back itself.
  bool get _isInFront => _route?.isCurrent ?? true;

  /// Takes Back until [release]; [context] is the page's.
  void hold(BuildContext context) {
    if (_host != null) return;
    _route = ModalRoute.of(context);
    _host =
        context.findAncestorStateOfType<_OverlayBackHostState>()?.._add(this);
  }

  void release() {
    _host?._remove(this);
    _host = null;
    _route = null;
  }
}
