// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:intl/intl.dart';

import '../../i18n/translations.g.dart';

/// The names come from `intl`'s date symbols, which the app's material
/// localisation delegates load.
///
/// A month's date head in the notification centre: the month alone for this
/// year, with the year for an earlier one.
String noticeMonthHead(
  DateTime month,
  DateTime now,
  Translations translations,
) {
  final locale = translations.$meta.locale.languageTag;
  final pattern = month.year == now.year ? 'LLLL' : 'LLLL y';
  return DateFormat(pattern, locale).format(month);
}
