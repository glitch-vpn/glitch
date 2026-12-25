// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/shell/tv_shell.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/settings_section.dart';
import '../settings_section_row.dart';

/// K35's sections in the lead column under the navigation: rows with an icon
/// and the label, in no block. The section shown is
/// `surface3`; the one the D-pad stands on is `surface2` and ringed, and the
/// main column follows it at once. → and OK go into the section's rows; ↑ from
/// the first section goes to the navigation.
class TvSettingsSections extends ConsumerStatefulWidget {
  const TvSettingsSections({this.unreadNotifications = false, super.key});

  final bool unreadNotifications;

  @override
  ConsumerState<TvSettingsSections> createState() => _TvSettingsSectionsState();
}

class _TvSettingsSectionsState extends ConsumerState<TvSettingsSections> {
  final _nodes = {
    for (final section in SettingsSection.values)
      section: FocusNode(debugLabel: 'tv section $section'),
  };
  ValueNotifier<FocusNode?>? _entry;

  @override
  void initState() {
    super.initState();
    for (final MapEntry(:key, :value) in _nodes.entries) {
      value.addListener(() => _onFocusChange(key));
    }
  }

  @override
  void dispose() {
    final entry = _entry;
    if (entry != null && _nodes.containsValue(entry.value)) entry.value = null;
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _onFocusChange(SettingsSection section) {
    if (!mounted) return;
    if (_nodes[section]!.hasFocus) {
      ref.read(requestedSettingsSectionProvider.notifier).request(section);
    }
    setState(() {});
  }

  KeyEventResult _onKeyEvent(
    SettingsSection section,
    List<SettingsSection> sections,
    KeyEvent event,
  ) {
    final scope = TvPageScope.of(context);
    final index = sections.indexOf(section);
    if (isTvSelect(event)) {
      scope.focusBody();
      return KeyEventResult.handled;
    }
    switch (tvDirectionOf(event)) {
      case TvDirection.up when index > 0:
        _nodes[sections[index - 1]]!.requestFocus();
      case TvDirection.up:
        scope.focusNavigation();
      case TvDirection.down when index < sections.length - 1:
        _nodes[sections[index + 1]]!.requestFocus();
      case TvDirection.right:
        scope.focusBody();
      case TvDirection.down || TvDirection.left:
        break;
      case null:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final sections = ref.watch(settingsSectionsProvider);
    final active = ref.watch(shownSettingsSectionProvider);
    // A toast's button can open another section. The focus stands on the one it
    // opened: on the one before, it would open that again.
    ref.listen(
      shownSettingsSectionProvider,
      (_, opened) => _nodes[opened]!.requestFocus(),
    );

    // ↓ and OK in the navigation, and Back from the rows, land on the section
    // that is shown.
    final scope = TvPageScope.of(context);
    _entry = scope.leadEntry;
    scope.leadEntry.value = _nodes[active];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacing2xs,
      children: [
        for (final section in sections)
          _SectionRow(
            section: section,
            node: _nodes[section]!,
            active: section == active,
            unread:
                widget.unreadNotifications &&
                section == SettingsSection.notifications,
            onKeyEvent: (event) => _onKeyEvent(section, sections, event),
          ),
      ],
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.section,
    required this.node,
    required this.active,
    required this.unread,
    required this.onKeyEvent,
  });

  final SettingsSection section;
  final FocusNode node;
  final bool active;
  final bool unread;
  final KeyEventResult Function(KeyEvent event) onKeyEvent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final radius = TvLayout.rowRadius * metrics.scale;

    final label = settingsSectionLabel(context.t, section);
    return TvFocusBox(
      label: unread ? '$label, ${context.t.notificationCentre.unread}' : label,
      radius: radius,
      selected: active,
      focusNode: node,
      onKeyEvent: onKeyEvent,
      builder: (context, focused) {
        final tone = focused || active ? colors.fg : colors.strongMuted;

        return Container(
          decoration: BoxDecoration(
            color: switch ((focused, active)) {
              (true, _) => colors.surface2,
              (_, true) => colors.surface3,
              _ => null,
            },
            borderRadius: BorderRadius.circular(radius),
          ),
          child: SettingsSectionRow(
            section: section,
            tone: tone,
            unread: unread,
          ),
        );
      },
    );
  }
}
