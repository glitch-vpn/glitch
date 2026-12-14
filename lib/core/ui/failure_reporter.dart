// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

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
);

FailureReport<ConnectFailure> connectFailureReporter(BuildContext context) =>
    _reporter(
      context,
      (failure, translations) => failure.localized(translations),
    );

FailureReport<GeoRefreshFailure> geoRefreshFailureReporter(
  BuildContext context,
) => _reporter(
  context,
  (failure, translations) => failure.localized(translations),
);

/// Taken before the write is awaited, never after: a toast lives in the root
/// overlay and outlives the widget that asked for it, so by the time a result
/// lands the context it came from may be gone.
FailureReport<F> _reporter<F extends Object>(
  BuildContext context,
  String Function(F failure, Translations translations) localize,
) {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;

  return (result) {
    switch (result) {
      case Ok():
        return;
      case Err(:final failure):
        toasts?.show(
          type:
              failure is KillSwitchHolding
                  ? GlitchToastType.warning
                  : GlitchToastType.error,
          message: localize(failure, translations),
        );
    }
  };
}
