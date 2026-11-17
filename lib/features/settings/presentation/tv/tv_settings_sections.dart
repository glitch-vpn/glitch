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
import '../../../../i18n/translations.g.dart';
import '../../application/tv_settings_section.dart';

/// K35's sections in the lead column under the navigation: rows of 40 with a 16
/// icon and the label, 4 apart and in no block. The section shown is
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
    final labels = context.t.settings;
    final focused = node.hasFocus;
    final radius = TvLayout.rowRadius * metrics.scale;

    final (icon, label) = switch (section) {
      TvSettingsSection.interface => (
        tokens.icons.interfaceSection,
        labels.interfaceSection,
      ),
      TvSettingsSection.routing => (tokens.icons.routing, labels.routing.title),
      TvSettingsSection.announcements => (
        tokens.icons.notifications,
        labels.announcementsSection,
      ),
      TvSettingsSection.about => (tokens.icons.details, labels.aboutSection),
    };
    final tone = focused || active ? colors.fg : colors.strongMuted;

    return Semantics(
      container: true,
      button: true,
      selected: active,
      focused: focused,
      label: label,
      child: ExcludeSemantics(
        child: TvFocusFrame(
          node: node,
          ringed: focused,
          radius: radius,
          onKeyEvent: onKeyEvent,
          child: Container(
            height: metrics.listRow,
            padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
            decoration: BoxDecoration(
              color:
                  focused
                      ? colors.surface2
                      : active
                      ? colors.surface3
                      : null,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Row(
              spacing: metrics.spacingSm,
              children: [
                GlyphSlot(icon: icon, size: 16, color: tone),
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
          ),
        ),
      ),
    );
  }
}
