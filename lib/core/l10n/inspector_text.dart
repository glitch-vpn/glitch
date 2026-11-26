// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:intl/intl.dart';

import '../../i18n/translations.g.dart';

/// The Routing Inspector's counts, with the digits grouped as the locale
/// writes them.
extension InspectorLabels on Translations {
  /// «1,284 routes»: the plural follows the number, the grouping follows the
  /// locale.
  String routeCountText(int count) => inspector.routeCount(
    n: count,
    count: NumberFormat.decimalPattern($meta.locale.languageTag).format(count),
  );
}
