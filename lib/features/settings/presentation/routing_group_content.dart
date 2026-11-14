// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/inline_name_field.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../application/profile_files.dart';
import '../application/routing_notifier.dart';
import '../application/server_group_choices.dart';
import 'applies_to.dart';
import 'geo_settings_section.dart';
import 'group_dns_section.dart';
import 'routing_changes.dart';
import 'routing_rules_section.dart';
import 'split_tunneling_panel.dart';
import '../../../core/ui/glitch_focus_group.dart';

/// K16's group content: the head, what the provider's group says about itself,
/// where it applies, its Split tunneling, Geo files and DNS, then its Rules.
/// The page shows the selected group's content beside the list on the desktop
/// and under it on the phone.
class RoutingGroupContent extends ConsumerStatefulWidget {
  const RoutingGroupContent({required this.group, super.key});

  final RoutingGroupView group;

  @override
  ConsumerState<RoutingGroupContent> createState() =>
      _RoutingGroupContentState();
}

class _RoutingGroupContentState extends ConsumerState<RoutingGroupContent> {
  bool _renaming = false;
  bool _geoOpen = false;
  bool _dnsOpen = false;
  bool _appliesOpen = false;

  RoutingGroupView get _group => widget.group;

  @override
  void didUpdateWidget(RoutingGroupContent old) {
    super.didUpdateWidget(old);
    if (old.group.id != widget.group.id) {
      _renaming = false;
      _geoOpen = false;
      _dnsOpen = false;
      _appliesOpen = false;
    }
  }

  Future<void> _rename(String name) async {
    final report = repositoryFailureReporter(context);
    final defaultTitle = context.t.settings.routing.userRules;
    setState(() => _renaming = false);
    if (name.trim() == _group.label) return;
    report(
      await ref
          .read(routingControllerProvider.notifier)
          .renameGroup(_group.id, name, defaultGroupTitle: defaultTitle),
    );
  }

  Future<void> _applyToAllServers() async {
    final result = await ref
        .read(routingControllerProvider.notifier)
        .setGroupAppliesToAllServers(_group.id);
    if (mounted) reportRoutingWrite(context, ref, result);
  }

  Future<void> _applyToServerGroups(Set<int> providerIds) async {
    final result = await ref
        .read(routingControllerProvider.notifier)
        .setGroupAppliesToServerGroups(_group.id, providerIds);
    if (mounted) reportRoutingWrite(context, ref, result);
  }

  Future<void> _toggleServerGroup(int providerId) async {
    final result = await ref
        .read(routingControllerProvider.notifier)
        .toggleGroupServerGroup(_group.id, providerId);
    if (mounted) reportRoutingWrite(context, ref, result);
  }

  /// Writes the group out as the routing profile a provider serves.
  Future<void> _export() async {
    final report = repositoryFailureReporter(context);
    final files = ref.read(profileFilesProvider);
    final name =
        _group.isDefault ? context.t.settings.routing.userRules : _group.label;
    final document = await ref
        .read(ruleRepositoryProvider)
        .exportGroup(_group.id);
    switch (document) {
      case Ok(:final value):
        await files.save(profileFileName(name ?? ''), value);
      case Err():
        report(document);
    }
  }

  Future<void> _delete() async {
    final t = context.t;
    final report = repositoryFailureReporter(context);
    final confirmed = await showGlitchDialog(
      context,
      title: t.settings.routing.group.deleteTitle(name: _group.label ?? ''),
      body: t.settings.routing.group.deleteBody,
      cancel: t.common.cancel,
      verb: t.common.delete,
      icon: context.tokens.icons.delete,
      mode: context.shellMode,
    );
    if (!confirmed || !mounted) return;
    report(
      await ref.read(routingControllerProvider.notifier).deleteGroup(_group.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final t = context.t;
    final labels = t.settings.routing;
    final desktop = context.shellMode.isDesktop;
    final group = _group;
    final title = group.isDefault ? labels.userRules : (group.label ?? '');

    final head = Row(
      spacing: tokens.metrics.spacingXs,
      children: [
        Expanded(
          child:
              _renaming
                  ? InlineNameField(
                    initialValue: title,
                    onSubmitted: _rename,
                    onCancelled: () => setState(() => _renaming = false),
                  )
                  : Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.title.copyWith(color: colors.fg),
                  ),
        ),
        GlitchOptionsMenu(
          items: [
            if (group.isOwn)
              GlitchMenuItem(
                icon: tokens.icons.rename,
                label: labels.group.rename,
                onSelected: () => setState(() => _renaming = true),
              ),
            GlitchMenuItem(
              icon: desktop ? tokens.icons.download : tokens.icons.share,
              label: labels.group.export,
              onSelected: _export,
            ),
            if (group.isOwn)
              GlitchMenuItem(
                icon: tokens.icons.delete,
                label: labels.group.delete,
                danger: true,
                onSelected: _delete,
              ),
          ],
        ),
      ],
    );

    final choices = ref.watch(serverGroupChoicesProvider);
    final scopeValue = groupScopeLabel(
      t,
      providerName: group.providerName,
      isProvider: group.isProvider,
      serverGroupIds: group.serverGroupIds,
      choices: choices,
    );
    final appliesChoice = AppliesToChoice(
      group: group,
      onAllServers: _applyToAllServers,
      onServerGroups: _applyToServerGroups,
      onToggleServerGroup: _toggleServerGroup,
    );

    final notes = <Widget>[
      if (group.appliesNowhere)
        Text(
          labels.scope.appliesToNone,
          style: tokens.typography.bodyS.copyWith(color: colors.accentYellow),
        ),
      if (group.isProvider)
        Text(
          labels.group.providerReset,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      if (group.isProvider && group.leftOutEntries > 0)
        Text(
          labels.profile.leftOut(n: group.leftOutEntries),
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
    ];

    final geo = GeoSettingsSection(
      groupId: group.id,
      geoipUrl: group.group.geoipUrl,
      geositeUrl: group.group.geositeUrl,
      editable: group.isDefault,
    );

    final rows =
        desktop
            ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (group.isProvider)
                  _DisclosureRow(
                    icon: tokens.icons.vpnLock,
                    label: labels.appliesTo,
                    control: LockedField(value: scopeValue),
                  )
                else
                  _DisclosureRow(
                    icon: tokens.icons.vpnLock,
                    label: labels.appliesTo,
                    value: _appliesOpen ? null : scopeValue,
                    trail:
                        _appliesOpen
                            ? tokens.icons.chevronUp
                            : tokens.icons.chevronDown,
                    onTap: () => setState(() => _appliesOpen = !_appliesOpen),
                  ),
                if (_appliesOpen && !group.isProvider)
                  _Indented(child: appliesChoice),
                _DisclosureRow(
                  icon: tokens.icons.routing,
                  label: labels.splitTunneling,
                  trail: tokens.icons.expand,
                  onTap: () => showSplitTunneling(context, ref, group),
                ),
                _DisclosureRow(
                  icon: tokens.icons.globe,
                  label: labels.geo.title,
                  trail:
                      _geoOpen
                          ? tokens.icons.chevronUp
                          : tokens.icons.chevronDown,
                  onTap: () => setState(() => _geoOpen = !_geoOpen),
                ),
                if (_geoOpen) _Indented(child: geo),
                _DisclosureRow(
                  icon: tokens.icons.dns,
                  label: labels.dns.title,
                  trail:
                      _dnsOpen
                          ? tokens.icons.chevronUp
                          : tokens.icons.chevronDown,
                  onTap: () => setState(() => _dnsOpen = !_dnsOpen),
                ),
                if (_dnsOpen) _Indented(child: GroupDnsSection(group: group)),
              ],
            )
            : GlitchSettingsGroup(
              children: [
                if (group.isProvider)
                  GlitchSettingsRow(
                    icon: tokens.icons.vpnLock,
                    label: labels.appliesTo,
                    control: LockedField(value: scopeValue),
                  )
                else
                  GlitchSettingsRow(
                    icon: tokens.icons.vpnLock,
                    label: labels.appliesTo,
                    value: _appliesOpen ? null : scopeValue,
                    trail:
                        _appliesOpen
                            ? GlitchRowTrail.expanded
                            : GlitchRowTrail.collapsed,
                    onTap: () => setState(() => _appliesOpen = !_appliesOpen),
                    childBleeds: true,
                    child: _appliesOpen ? appliesChoice : null,
                  ),
                GlitchSettingsRow(
                  icon: tokens.icons.routing,
                  label: labels.splitTunneling,
                  trail: GlitchRowTrail.link,
                  onTap: () => showSplitTunneling(context, ref, group),
                ),
                GlitchSettingsRow(
                  icon: tokens.icons.globe,
                  label: labels.geo.title,
                  trail:
                      _geoOpen
                          ? GlitchRowTrail.expanded
                          : GlitchRowTrail.collapsed,
                  onTap: () => setState(() => _geoOpen = !_geoOpen),
                  child: _geoOpen ? geo : null,
                ),
                GlitchSettingsRow(
                  icon: tokens.icons.dns,
                  label: labels.dns.title,
                  trail:
                      _dnsOpen
                          ? GlitchRowTrail.expanded
                          : GlitchRowTrail.collapsed,
                  onTap: () => setState(() => _dnsOpen = !_dnsOpen),
                  child: _dnsOpen ? GroupDnsSection(group: group) : null,
                ),
              ],
            );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlitchFocusGroup(child: head),
        if (notes.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: tokens.metrics.spacing2xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.metrics.spacingXs,
              children: notes,
            ),
          ),
        SizedBox(height: tokens.metrics.spacingSm),
        GlitchFocusGroup(child: rows),
        SizedBox(height: tokens.metrics.spacingLg),
        GlitchFocusGroup(child: RoutingRulesSection(group: group)),
      ],
    );
  }
}

/// A desktop row that opens elsewhere or expands in place: 40, no fill at rest,
/// hover `surface2`, the glyph 12 at the end.
class _DisclosureRow extends StatelessWidget {
  const _DisclosureRow({
    required this.icon,
    required this.label,
    this.trail,
    this.value,
    this.control,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final IconData? trail;

  /// What the row holds, in body `muted-fg` before the glyph.
  final String? value;

  /// A control in the glyph's place, for a row that neither opens nor expands.
  final Widget? control;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final valueWidth = 280 * tokens.metrics.scale;

    return GlitchSurface(
      calm: colors.bg,
      hovered: colors.surface2,
      pressed: colors.surface3,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
          ),
      child: SizedBox(
        height: tokens.metrics.listRow,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
          child: Row(
            spacing: tokens.metrics.spacingSm,
            children: [
              GlyphSlot(icon: icon, size: 16, box: 24, color: colors.fg),
              Expanded(
                child: Text(
                  label,
                  style: tokens.typography.rowTitle.copyWith(color: colors.fg),
                ),
              ),
              if (value case final text?)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: valueWidth),
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.body.copyWith(
                      color: colors.mutedFg,
                    ),
                  ),
                ),
              if (control case final widget?)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: valueWidth),
                  child: widget,
                ),
              if (trail case final glyph?)
                GlyphSlot(icon: glyph, size: 12, color: colors.mutedFg),
            ],
          ),
        ),
      ),
    );
  }
}

/// What opens under a desktop row, indented to its label.
class _Indented extends StatelessWidget {
  const _Indented({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        44 * tokens.metrics.scale,
        tokens.metrics.spacingXs,
        0,
        tokens.metrics.spacingSm,
      ),
      child: child,
    );
  }
}
