// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/inline_name_field.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/address_policy.dart' show storedGeoAddressAllowed;
import '../../../i18n/translations.g.dart';
import '../application/profile_files.dart';
import '../application/routing_notifier.dart';
import 'geo_settings_section.dart';
import 'group_dns_section.dart';
import 'routing_changes.dart';
import 'routing_rules_section.dart';
import 'split_tunneling_panel.dart';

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

  RoutingGroupView get _group => widget.group;

  @override
  void didUpdateWidget(RoutingGroupContent old) {
    super.didUpdateWidget(old);
    if (old.group.id != widget.group.id) {
      _renaming = false;
      _geoOpen = false;
      _dnsOpen = false;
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

  Future<void> _setScope(bool everywhere) async {
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(ruleRepositoryProvider)
          .setAppliesToAllServers(_group.id, everywhere),
    );
    if (mounted) announceRoutingChange(context, ref);
  }

  /// The tap that applies a profile an http subscription parked. Its geo files
  /// are fetched under the rule its subscription's address sets, as a delivery
  /// over https would.
  Future<void> _apply() async {
    final report = repositoryFailureReporter(context);
    final fetcher = ref.read(geoGroupFetcherProvider);
    final providerId = _group.group.providerId;
    final origin = _group.subscriptionOrigin;
    final result = await ref
        .read(ruleRepositoryProvider)
        .applyPendingProfile(_group.id);
    report(result);
    if (result is! Ok) return;
    if (providerId != null) {
      fetcher.scheduleProvider(
        providerId,
        allowed: (url) => storedGeoAddressAllowed(origin, url),
      );
    }
    if (mounted) announceRoutingChange(context, ref);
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

    final notes = <Widget>[
      if (group.isProvider)
        Text(
          labels.group.providerReset,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      if (group.hasPendingProfile) ...[
        Text(
          labels.profile.pending,
          style: tokens.typography.bodyS.copyWith(color: colors.accentYellow),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: GlitchButton.secondary(
            label: labels.profile.apply,
            onPressed: _apply,
          ),
        ),
      ],
      if (group.isProvider && group.leftOutEntries > 0)
        Text(
          labels.profile.leftOut(n: group.leftOutEntries),
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
    ];

    final appliesTo =
        group.isProvider
            ? _AppliesTo(
              providerName: group.providerName ?? '',
              everywhere: group.appliesToAllServers,
              onChanged: _setScope,
            )
            : null;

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
        head,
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
        if (appliesTo != null) appliesTo,
        rows,
        SizedBox(height: tokens.metrics.spacingLg),
        RoutingRulesSection(group: group),
      ],
    );
  }
}

/// «Applies to»: a provider's group on its own servers or on every server.
class _AppliesTo extends StatelessWidget {
  const _AppliesTo({
    required this.providerName,
    required this.everywhere,
    required this.onChanged,
  });

  final String providerName;
  final bool everywhere;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;
    final desktop = context.shellMode.isDesktop;

    final segments = GlitchSegmented<bool>(
      selected: everywhere,
      onSelected: onChanged,
      fill: !desktop,
      plate: !desktop,
      options: [
        GlitchSegment(
          value: false,
          label: labels.scope.provider(provider: providerName),
        ),
        GlitchSegment(value: true, label: labels.scope.all),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(bottom: tokens.metrics.spacingXs),
      child:
          desktop
              ? SizedBox(
                height: tokens.metrics.listRow,
                child: Row(
                  children: [
                    const SizedBox(width: 0),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens.metrics.spacingSm,
                        ),
                        child: Text(
                          labels.appliesTo,
                          style: tokens.typography.rowTitle.copyWith(
                            color: tokens.colors.fg,
                          ),
                        ),
                      ),
                    ),
                    segments,
                  ],
                ),
              )
              : GlitchSettingsGroup(
                children: [
                  GlitchSettingsRow(label: labels.appliesTo, child: segments),
                ],
              ),
    );
  }
}

/// A desktop row that opens elsewhere or expands in place: 40, no fill at rest,
/// hover `surface2`, the glyph 12 at the end.
class _DisclosureRow extends StatelessWidget {
  const _DisclosureRow({
    required this.icon,
    required this.label,
    required this.trail,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final IconData trail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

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
              GlyphSlot(icon: trail, size: 12, color: colors.mutedFg),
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
