// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../i18n/translations.g.dart';
import '../utils/timestamp_format.dart';

/// How long a time reads as a distance before it reads as a date.
const _relativeUntil = Duration(days: 7);

/// How long ago an announcement's text arrived: a distance up to a week, a
/// date beyond it. Both moments are local.
String announcementAge(
  DateTime received,
  DateTime now,
  Translations translations,
) {
  final labels = translations.notificationCentre.time;
  final age = now.difference(received);

  if (age >= _relativeUntil) return formatDate(received);
  if (age.inMinutes < 1) return labels.now;
  if (age.inHours < 1) return labels.minutes(n: age.inMinutes);
  if (age.inDays < 1) return labels.hours(n: age.inHours);
  return labels.days(n: age.inDays);
}
