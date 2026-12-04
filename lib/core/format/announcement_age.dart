// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../i18n/translations.g.dart';
import 'day_and_month_name.dart';

/// How long ago a notice arrived, as K46 draws it: minutes and hours, then
/// Yesterday, then days within the week, then the day and short month, with the
/// year from another year. Both moments are local.
String announcementAge(
  DateTime received,
  DateTime now,
  Translations translations,
) {
  final labels = translations.notificationCentre.time;
  final age = now.difference(received);

  if (age.inMinutes < 1) return labels.now;
  if (age.inHours < 1) return labels.minutes(n: age.inMinutes);

  final calendarDays =
      DateTime(now.year, now.month, now.day)
          .difference(DateTime(received.year, received.month, received.day))
          .inDays;
  if (calendarDays < 1) return labels.hours(n: age.inHours);
  if (calendarDays == 1) return labels.yesterday;
  if (calendarDays < 7) return labels.days(n: calendarDays);
  return formatDayAndShortMonthName(
    received,
    translations,
    withYear: received.year != now.year,
  );
}
