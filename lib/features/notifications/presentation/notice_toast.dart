// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/format/notice_markup.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../i18n/translations.g.dart';

String updateFailureTopic(int providerId) => 'subscription-update-$providerId';

/// K46's push toast for a notice that arrives while the app is on screen: the
/// system notification is not posted then. The item's [title] over its text,
/// which keeps bold and italic, shows a link as its text and ends in an
/// ellipsis after two lines, since the links live in the centre; a press opens
/// the centre through [openCentre]. An app notice carries its kind's [icon]; an
/// announcement none; [actionLabel] and [onAction] are its action, Renew where
/// there is a page to go to. [type] is the frame. The toast reads nothing: the notice stays unread until
/// the centre is open.
void showNoticeToast(
  BuildContext context, {
  String? topic,
  required GlitchToastType type,
  required String title,
  required String text,
  required VoidCallback openCentre,
  IconData? icon,
  Color? iconColor,
  String? actionLabel,
  VoidCallback? onAction,
}) => GlitchToastMessenger.maybeOf(context)?.showPushed(
  topic: topic,
  type: type,
  title: title,
  body: parseNoticeMarkup(text),
  icon: icon,
  iconColor: iconColor,
  actionLabel: actionLabel,
  onAction: onAction,
  onTap: openCentre,
);

/// The toast for several notices that arrived in one update: how many, with the
/// providers' names as its text. Notices of the app's own have no provider, and
/// with no name to say the toast has no text line.
void showSeveralNoticesToast(
  BuildContext context, {
  required List<String> providerNames,
  required int count,
  required VoidCallback openCentre,
}) {
  final names = providerNames.map(displayedText).toSet().join(', ');
  GlitchToastMessenger.maybeOf(context)?.showPushed(
    // Several at once say that there is news; the centre says which of it is
    // trouble.
    type: GlitchToastType.info,
    title: context.t.notificationCentre.several(n: count),
    body: [if (names.isNotEmpty) NoticeSpan(names)],
    onTap: openCentre,
  );
}
