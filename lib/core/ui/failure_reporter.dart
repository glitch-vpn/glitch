// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/connect_cause.dart';
import '../../data/geo/geo_refresh_failure.dart';
import '../../data/repositories/repository_failure.dart';
import '../../data/vpn/vpn_service.dart';
import '../../i18n/translations.g.dart';
import '../l10n/failure_text.dart';
import '../result.dart';
import 'glitch_toast.dart';

typedef FailureReport<F extends Object> =
    void Function(Result<Object?, F> result);

FailureReport<RepositoryFailure> repositoryFailureReporter(
  BuildContext context,
) => _reporter(
  context,
  (failure, translations) => failure.localized(translations),
  (failure) => failure.toastType,
);

/// Toasts what a connect or a change of server came to. Says nothing of a
/// failure that [standingConnectFailureProvider] keeps, by the same name or a
/// closer one: Home tells it for as long as it stands. Nor of one the status
/// stream brings there by itself ([ConnectFailure.toldByStatus]).
FailureReport<ConnectFailure> connectFailureReporter(BuildContext context) {
  final container = ProviderScope.containerOf(context, listen: false);
  final report = _connectFailureToasts(context);
  return (result) {
    if (result case Err(:final failure)
        when failure.toldByStatus ||
            (failure.cause != null &&
                container.read(standingConnectFailureProvider) != null)) {
      return;
    }
    report(result);
  };
}

/// Toasts a failed connect for a person who is not on Home, which says it.
void toastStandingFailure(BuildContext context, ConnectFailure failure) =>
    _connectFailureToasts(context)(Err(failure));

FailureReport<ConnectFailure> _connectFailureToasts(BuildContext context) =>
    _reporter<ConnectFailure>(
      context,
      (failure, translations) => failure.localized(translations),
      (_) => GlitchToastType.error,
      topic: (failure) => failure.endsOnceConnected ? _noSession : null,
    );

/// The toasts that say why there is no session.
const _noSession = 'no session';

/// Takes away the toasts of [connectFailureReporter] that a connected session
/// has made untrue.
void dismissEndedConnectFailures(BuildContext context) =>
    GlitchToastMessenger.maybeOf(context)?.dismissTopic(_noSession);

FailureReport<GeoRefreshFailure> geoRefreshFailureReporter(
  BuildContext context,
) => _reporter(
  context,
  (failure, translations) => failure.localized(translations),
  (_) => GlitchToastType.error,
);

/// Taken before the write is awaited, never after: a toast lives in the root
/// overlay and outlives the widget that asked for it, so by the time a result
/// lands the context it came from may be gone.
FailureReport<F> _reporter<F extends Object>(
  BuildContext context,
  String Function(F failure, Translations translations) localize,
  GlitchToastType Function(F failure) toastType, {
  String? Function(F failure)? topic,
}) {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;

  return (result) {
    switch (result) {
      case Ok():
        return;
      case Err(:final failure):
        toasts?.show(
          type: toastType(failure),
          message: localize(failure, translations),
          topic: topic?.call(failure),
        );
    }
  };
}
