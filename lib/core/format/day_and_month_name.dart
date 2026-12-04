// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:intl/intl.dart';

import '../../i18n/translations.g.dart';

/// `4 December`, `4 декабря`, `12月4日`: the day and the month's name in the
/// language of [translations], from a local [value]. English puts the day
/// first, as the design writes it. The date symbols come from the app's
/// localizations, which a window loads and the background run loads itself.
String formatDayAndMonthName(DateTime value, Translations translations) {
  final tag = translations.$meta.locale.languageTag;
  return DateFormat.MMMMd(tag == 'en' ? 'en_GB' : tag).format(value);
}

/// `28 Nov`, `28 нояб.`: the day and the month's abbreviated name, with the
/// year (`28 Nov 2025`) when [withYear]. English puts the day first.
String formatDayAndShortMonthName(
  DateTime value,
  Translations translations, {
  bool withYear = false,
}) {
  final tag = translations.$meta.locale.languageTag;
  final locale = tag == 'en' ? 'en_GB' : tag;
  return (withYear ? DateFormat.yMMMd(locale) : DateFormat.MMMd(locale)).format(
    value,
  );
}
