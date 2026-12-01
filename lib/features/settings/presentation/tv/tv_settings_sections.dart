// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/shell/tv_shell.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glyph_slot.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/tv_settings_section.dart';

/// The name of a settings section, as the lead shows it and a level opened from
/// it shows it above its title.
String tvSettingsSectionLabel(Translations t, TvSettingsSection section) {
  final labels = t.settings;
  return switch (section) {
    TvSettingsSection.interface => labels.interfaceSection,
    TvSettingsSection.connection => labels.tab.connection,
    TvSettingsSection.routing => labels.routing.title,
    TvSettingsSection.announcements => labels.announcementsSection,
    TvSettingsSection.about => labels.aboutSection,
  };
}

/// K35's sections in the lead column under the navigation: rows with an icon
/// and the label, in no block. The section shown is
/// `surface3`; the one the D-pad stands on is `surface2` and ringed, and the
/// main column follows it at once. → and OK go into the section's rows; ↑ from
/// the first section goes to the navigation.
class TvSettingsSections extends ConsumerStatefulWidget {
  const TvSettingsSections({super.key});

  @override
  ConsumerState<TvSettingsSections> createState() => _TvSettingsSectionsState();
}

class _TvSettingsSectionsState extends ConsumerState<TvSettingsSections> {
  final _nodes = {
    for (final section in TvSettingsSection.values)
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

  void _onFocusChange(TvSettingsSection section) {
    if (!mounted) return;
    if (_nodes[section]!.hasFocus) {
      ref.read(shownTvSettingsSectionProvider.notifier).show(section);
    }
    setState(() {});
  }

  KeyEventResult _onKeyEvent(
    TvSettingsSection section,
    List<TvSettingsSection> sections,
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
    final sections = ref.watch(tvSettingsSectionsProvider);
    final shown = ref.watch(shownTvSettingsSectionProvider);
    final active = sections.contains(shown) ? shown : sections.first;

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
    required this.onKeyEvent,
  });

  final TvSettingsSection section;
  final FocusNode node;
  final bool active;
  final KeyEventResult Function(KeyEvent event) onKeyEvent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final radius = TvLayout.rowRadius * metrics.scale;

    final label = tvSettingsSectionLabel(context.t, section);
    final icon = switch (section) {
      TvSettingsSection.interface => tokens.icons.interfaceSection,
      TvSettingsSection.connection => tokens.icons.globe,
      TvSettingsSection.routing => tokens.icons.routing,
      TvSettingsSection.announcements => tokens.icons.notifications,
      TvSettingsSection.about => tokens.icons.details,
    };

    return TvFocusBox(
      label: label,
      radius: radius,
      selected: active,
      focusNode: node,
      onKeyEvent: onKeyEvent,
      builder: (context, focused) {
        final tone = focused || active ? colors.fg : colors.strongMuted;

        return Container(
          height: metrics.listRow,
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
          decoration: BoxDecoration(
            color: switch ((focused, active)) {
              (true, _) => colors.surface2,
              (_, true) => colors.surface3,
              _ => null,
            },
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Row(
            spacing: metrics.spacingSm,
            children: [
              GlyphSlot(icon: icon, size: TvLayout.sectionGlyph, color: tone),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.rowTitle.copyWith(color: tone),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
