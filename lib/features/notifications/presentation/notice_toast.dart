// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/format/notice_markup.dart';
import '../../../core/l10n/no_servers_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/db/tables.dart' show RefusalReason;
import '../../../i18n/translations.g.dart';

String updateFailureTopic(int providerId) => 'subscription-update-$providerId';

String updateEntriesTopic(int providerId) => 'subscription-entries-$providerId';

double _textWidth(BuildContext context, {required bool pushed}) {
  final tokens = context.tokens;
  final metrics = tokens.metrics;
  final mode = context.shellMode;
  final column = MediaQuery.sizeOf(context).width - 2 * metrics.spacingMd;
  final width = switch (mode) {
    ShellMode.mobile => column,
    ShellMode.tablet => GlitchToast.tabletWidth * metrics.scale,
    ShellMode.television =>
      (pushed ? GlitchToast.pushedMaxWidth : GlitchToast.televisionMaxWidth) *
          metrics.scale,
    _ =>
      (pushed ? GlitchToast.pushedMaxWidth : GlitchToast.desktopMaxWidth) *
          metrics.scale,
  };
  return math.min(width, column) -
      (GlitchToast.accentWidth + 1) * metrics.scale -
      2 * metrics.spacingSm -
      (mode.isTelevision ? 0 : metrics.iconButton);
}

bool fitsRefusalTitle(BuildContext context, String title) {
  final tokens = context.tokens;
  final room =
      _textWidth(context, pushed: true) -
      GlitchToast.pushedGlyph * tokens.metrics.scale -
      tokens.metrics.spacingXs;
  return measureLineWidth(context, title, tokens.typography.label) <= room;
}

/// Keep a name whole. The count covers the providers that do not fit.
String toastProviderNames(
  BuildContext context,
  Iterable<String> names, {
  bool pushed = false,
  String reserved = '',
}) {
  final tokens = context.tokens;
  final room = _textWidth(context, pushed: pushed);
  if (room <= 0) return '';
  final style = pushed ? tokens.typography.bodyS : tokens.typography.label;
  final limit = pushed ? GlitchToast.pushedMessageLines : GlitchToast.maxLines;
  bool fits(String names) {
    final text = reserved.isEmpty ? names : '$reserved\n$names';
    if (reserved.isEmpty && measureLineWidth(context, text, style) <= room) {
      return true;
    }
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style
            .merge(style)
            .merge(
              MediaQuery.boldTextOf(context)
                  ? const TextStyle(fontWeight: FontWeight.bold)
                  : null,
            ),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: limit,
    )..layout(maxWidth: room);
    final withinLimit = !painter.didExceedMaxLines;
    painter.dispose();
    return withinLimit;
  }

  var list = '';
  var omitted = false;
  final unique = names.map(displayedText).toSet();
  for (final name in unique) {
    final next = list.isEmpty ? name : '$list, $name';
    if (fits(next)) {
      list = next;
    } else {
      omitted = true;
    }
  }
  return omitted && list.isNotEmpty && fits('$list …') ? '$list …' : list;
}

/// K46's push toast for a notice that arrives while the app is on screen: the
/// system notification is not posted then. The item's [title] over its text,
/// which keeps bold and italic, shows a link as its text and ends in an
/// ellipsis after two lines, since the links live in the centre; a press opens
/// the centre through [openCentre]. An app notice carries its kind's [icon]; an
/// announcement none; [actionLabel] and [onAction] are its action, Renew where
/// there is a page to go to. [type] is the frame. The toast reads nothing: the notice stays unread until
/// the centre is open.
ToastContent noticeToast({
  required GlitchToastType type,
  required String title,
  required String text,
  required VoidCallback openCentre,
  IconData? icon,
  Color? iconColor,
  String? actionLabel,
  VoidCallback? onAction,
}) => ToastContent(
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
/// with no name to say the toast has no text line. [reason] is why the only one
/// was refused, whose provider's name is too long for a title.
ToastContent severalNoticesToast(
  BuildContext context, {
  bool refused = false,
  RefusalReason? reason,
  required List<String> providerNames,
  required int count,
  required VoidCallback openCentre,
}) {
  final names = toastProviderNames(context, providerNames, pushed: true);
  return ToastContent(
    type: refused ? GlitchToastType.error : GlitchToastType.info,
    title:
        reason != null
            ? refusedUpdateText(context.t, reason)
            : refused
            ? context.t.serverSelection.updateAllFailed(n: count)
            : context.t.notificationCentre.several(n: count),
    body: [if (names.isNotEmpty) NoticeSpan(names)],
    onTap: openCentre,
  );
}
