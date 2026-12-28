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
import '../../../core/ui/glitch_dialog.dart' show GlitchDialogTone;
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/inline_name_field.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show CatchAll;
import '../../../i18n/translations.g.dart';
import '../../../data/sources/dns_editor_text.dart';
import '../application/geo_settings_controller.dart';
import '../application/profile_files.dart';
import '../application/routing_notifier.dart';
import '../application/server_group_choices.dart';
import 'applies_to.dart';
import 'geo_settings_section.dart';
import 'group_setting_panels.dart';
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

  RoutingGroupView get _group => widget.group;

  @override
  void didUpdateWidget(RoutingGroupContent old) {
    super.didUpdateWidget(old);
    if (old.group.id != widget.group.id) _renaming = false;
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

  /// Writes the group out as the routing profile a provider serves, once the
  /// user has agreed to leave out the rules a file does not hold.
  Future<void> _export() async {
    final t = context.t;
    final labels = t.settings.routing;
    final report = repositoryFailureReporter(context);
    final toasts = GlitchToastMessenger.maybeOf(context);
    final files = ref.read(profileFilesProvider);
    final name = _group.isDefault ? labels.userRules : _group.label;
    final document = await ref
        .read(ruleRepositoryProvider)
        .exportGroup(_group.id);
    switch (document) {
      case Ok(value: (document: null, :final rulesToServers)):
        toasts?.show(
          type: GlitchToastType.warning,
          message: rulesToServers > 0 ? labels.group.notInFile : labels.noRules,
        );
      case Ok(value: (:final document?, :final rulesToServers)):
        if (rulesToServers > 0) {
          if (!mounted) return;
          final confirmed = await showGlitchDialog(
            context,
            title: labels.group.exportWithout(n: rulesToServers),
            body: labels.group.notInFile,
            cancel: t.common.cancel,
            verb: labels.group.export,
            icon: context.tokens.icons.warning,
            mode: context.shellMode,
            tone: GlitchDialogTone.neutral,
          );
          if (!confirmed) return;
        }
        await files.save(profileFileName(name ?? ''), document);
      case Err():
        report(document);
    }
  }

  Future<void> _delete() async {
    final t = context.t;
    // Taken before the question: the page can go from under it.
    final report = repositoryFailureReporter(context);
    final rules = ref.read(ruleRepositoryProvider);
    final groupId = _group.id;
    final confirmed = await showGlitchDialog(
      context,
      title: t.settings.routing.group.deleteTitle(name: _group.label ?? ''),
      body: t.settings.routing.group.deleteBody,
      cancel: t.common.cancel,
      verb: t.common.delete,
      icon: context.tokens.icons.delete,
      mode: context.shellMode,
    );
    if (confirmed) report(await rules.deleteGroup(groupId));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final t = context.t;
    final labels = t.settings.routing;
    final desktopScope = context.shellMode.isDesktopScope;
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
              icon: desktopScope ? tokens.icons.download : tokens.icons.share,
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

    final routingMode =
        ref.watch(
          preferencesProvider.select(
            (preferences) => preferences.value?.catchAll,
          ),
        ) ??
        CatchAll.proxyAll;
    final choices = ref.watch(serverGroupChoicesProvider);
    final scopeValue = groupScopeLabel(
      t,
      providerName: group.providerName,
      isProvider: group.isProvider,
      serverGroupIds: group.serverGroupIds,
      choices: choices,
    );
    final notes = <Widget>[
      if (group.appliesNowhere)
        Text(
          labels.scope.appliesToNone,
          style: tokens.typography.bodyS.copyWith(color: colors.warningFg),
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

    final dnsServers = dnsResolvers(group.group.dnsServers).join(', ');
    final geoSummary =
        ref
            .watch(
              geoSettingsControllerProvider(
                groupId: group.id,
                geoipUrl: group.group.geoipUrl,
                geositeUrl: group.group.geositeUrl,
              ),
            )
            .whenData((state) => geoFilesSummary(t, state))
            .value;

    final appliesTo =
        group.isProvider
            ? _SettingRow(
              icon: tokens.icons.vpnLock,
              label: labels.appliesTo,
              control: LockedField(value: scopeValue),
            )
            : _SettingRow(
              icon: tokens.icons.vpnLock,
              label: labels.appliesTo,
              value: scopeValue,
              onTap: () => showAppliesToPanel(context, groupId: group.id),
            );

    final rows = _SettingRows(
      children: [
        appliesTo,
        _SettingRow(
          icon: tokens.icons.routing,
          label: labels.splitTunneling,
          onTap:
              () => showSplitTunneling(
                context,
                groupId: group.id,
                mode: routingMode,
              ),
        ),
        _SettingRow(
          icon: tokens.icons.globe,
          label: labels.geo.title,
          value: geoSummary,
          onTap: () => showGeoFilesPanel(context, groupId: group.id),
        ),
        _SettingRow(
          icon: tokens.icons.dns,
          label: labels.dns.title,
          value: dnsServers.isEmpty ? null : dnsServers,
          onTap: () => showDnsPanel(context, groupId: group.id),
        ),
      ],
    );

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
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
            ],
          ),
        ),
        RoutingRulesSection(group: group),
      ],
    );
  }
}

class _SettingRows extends StatelessWidget {
  const _SettingRows({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (!context.shellMode.isDesktopScope) {
      return GlitchSettingsGroup(children: children);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

/// A row of the group's settings that opens its panel: the label, what it
/// holds as [value], and the glyph that says it opens. A row with a [control]
/// opens nothing.
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.label,
    this.value,
    this.control,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? control;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (!context.shellMode.isDesktopScope) {
      return GlitchSettingsRow(
        icon: icon,
        label: label,
        value: value,
        control: control,
        trail: control == null ? GlitchRowTrail.link : null,
        onTap: onTap,
      );
    }
    return _DisclosureRow(
      icon: icon,
      label: label,
      value: value,
      control: control,
      trail: control == null ? tokens.icons.expand : null,
      onTap: onTap,
    );
  }
}

/// A desktop row that opens a panel: 40, no fill at rest,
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
