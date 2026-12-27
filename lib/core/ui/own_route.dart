// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';

/// Closes the page, panel or dialog [context] belongs to with [result], and never
/// the one below it: nothing happens once it is on its way out. Its own work, such
/// as a fetch, can outlast it. And it can still take a press: where the app loses
/// the focus before the first frame of the way out, as Android's dialog makes it,
/// the animations stand and it stays whole.
void closeOwnRoute(BuildContext context, [Object? result]) {
  if (isOwnRouteOnTop(context)) Navigator.of(context).pop(result);
}

/// [closeOwnRoute] through the route's own guard, a `PopScope` that can hold it.
/// One with steps closes whole, from any of them.
Future<void> askOwnRouteToClose(BuildContext context) async {
  if (!isOwnRouteOnTop(context)) return;
  if (ModalRoute.of(context) case final SteppedRoute stepped) {
    await stepped.askToClose();
  } else {
    await Navigator.of(context).maybePop();
  }
}

/// A route whose content goes through steps: the system's Back, which is
/// `Navigator.maybePop`, returns to the step before.
abstract interface class SteppedRoute {
  /// Closes the route from any step, through its guard.
  Future<void> askToClose();

  /// Whether the guard would hold [askToClose]. `Route.popDisposition` answers
  /// for Back, which a later step holds too.
  bool get asksBeforeClosing;
}

/// [closeOwnRoute] for a window whose work is done: with something open over it,
/// it goes from underneath, with no guard asked, and what is over it stays.
void endOwnRoute(BuildContext context) {
  if (!context.mounted) return;
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  if (route.isCurrent) {
    Navigator.of(context).pop();
  } else {
    Navigator.of(context).removeRoute(route);
  }
}

bool isOwnRouteOnTop(BuildContext context) =>
    context.mounted && (ModalRoute.of(context)?.isCurrent ?? false);
