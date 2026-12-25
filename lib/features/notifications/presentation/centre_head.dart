// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_select.dart';
import '../../../core/ui/own_route.dart';
import '../../../i18n/translations.g.dart';
import '../application/notice_centre.dart';
import '../application/notices.dart';
import 'notice_actions.dart';

/// The centre's head: the filter by provider at the start; Mark all as read and
/// the ⋮ menu with Notification settings and Clear all at the end. Mark all as
/// read and Clear all act on the list as the filter shows it.
class CentreHead extends ConsumerWidget {
  const CentreHead({
    required this.shown,
    required this.onClearAll,
    this.onSettings,
    super.key,
  });

  /// The select's width on the desktop and the tablet, and the most the phone's
  /// trigger takes.
  static const filterWidth = 200.0;

  /// How many providers the desktop's list shows before it scrolls.
  static const filterRows = 10;

  final List<NoticeEntry> shown;
  final VoidCallback onClearAll;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final centre = translations.notificationCentre;
    final filter = ref.watch(activeNoticeFilterProvider);
    final choices = ref.watch(noticeProviderChoicesProvider);
    final unread = {
      for (final entry in shown)
        if (entry.unread) entry.noticeId,
    };

    final options = <({int? value, String label})>[
      (value: null, label: translations.serverSelection.auto.allProviders),
      for (final choice in choices)
        (value: choice.providerId, label: choice.name),
    ];
    final notifier = ref.read(noticeFilterProvider.notifier);

    return Row(
      spacing: tokens.metrics.spacingXs,
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: filterWidth * tokens.metrics.scale,
              ),
              child: GlitchSelect<int?>(
                semanticLabel: translations.connectionInfo.provider,
                value: filter,
                options: options,
                onChanged: notifier.to,
                visibleRows: filterRows,
                onOpen:
                    context.shellMode.isWide
                        ? null
                        : () =>
                            _openSheet(context, options, filter, notifier.to),
              ),
            ),
          ),
        ),
        Tooltip(
          message: centre.markAllRead,
          excludeFromSemantics: true,
          child: GlitchButton.icon(
            icon: tokens.icons.markAllAsRead,
            semanticLabel: centre.markAllRead,
            onPressed:
                unread.isEmpty
                    ? null
                    : () => readShownNotices(context, ref, unread),
          ),
        ),
        GlitchOptionsMenu(
          endAligned: true,
          items: [
            if (onSettings case final onSettings?)
              GlitchMenuItem(
                label: centre.settings,
                icon: tokens.icons.notificationSettings,
                onSelected: onSettings,
              ),
            GlitchMenuItem(
              label: centre.clearAll,
              icon: tokens.icons.clearAll,
              onSelected: onClearAll,
            ),
          ],
        ),
      ],
    );
  }

  /// The phone's choices: a sheet over the centre, All providers first, a pick
  /// applying at once.
  Future<void> _openSheet(
    BuildContext context,
    List<({int? value, String label})> options,
    int? selected,
    ValueChanged<int?> pick,
  ) => showGlitchSheet<void>(
    context,
    overDrawer: true,
    builder:
        (sheet) => GlitchPanelContent(
          title: context.t.connectionInfo.provider,
          focusesField: false,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: context.tokens.metrics.spacingXs,
            children: [
              for (final option in options)
                RadioChoiceItem(
                  name: option.label,
                  picked: option.value == selected,
                  onPicked: () {
                    pick(option.value);
                    askOwnRouteToClose(sheet);
                  },
                ),
            ],
          ),
        ),
  );
}
