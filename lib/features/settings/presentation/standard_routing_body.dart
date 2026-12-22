// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/vpn/routing_rules_service.dart' show RuleSupportState;
import '../../../core/l10n/country_names.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';
import '../application/geo_settings_controller.dart';
import '../application/rule_support.dart';
import '../application/standard_routing.dart';
import 'add_rule_wizard.dart';
import 'routing_changes.dart';
import 'standard_dns_section.dart';
import 'standard_routing_rows.dart';

/// Routing in Standard (K16; NS2, NM3): the toolbar, the mode's list, Block,
/// the providers' rules with Priority, the count of what Advanced edits, and
/// the DNS server. Desktop tab and phone screen draw the same column, each list
/// one F19 block; only the toolbar differs.
class StandardRoutingBody extends ConsumerWidget {
  const StandardRoutingBody({required this.onOpenMode, super.key});

  /// Shows the Mode setting.
  final VoidCallback onOpenMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standard = ref.watch(standardRoutingProvider);

    return switch (standard) {
      AsyncValue(:final error?) => StoreFailureCard(error: error),
      AsyncValue(value: final projection?) => _Standard(
        projection: projection,
        onOpenMode: onOpenMode,
      ),
      _ => Padding(
        padding: EdgeInsets.all(context.tokens.metrics.spacingLg),
        child: const Center(child: GlitchLoader()),
      ),
    };
  }
}

class _Standard extends ConsumerWidget {
  const _Standard({required this.projection, required this.onOpenMode});

  final StandardProjection projection;
  final VoidCallback onOpenMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final t = context.t.settings.routing;
    final touch = !context.shellMode.isDesktopScope;
    final listTitle = switch (projection.mode) {
      CatchAll.proxyAll => t.list.bypass,
      CatchAll.directAll => t.list.through,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        _Toolbar(projection: projection, touch: touch),
        StandardSection(
          title: listTitle,
          children: [
            _Rows(
              empty: projection.listed.isEmpty,
              children: [
                for (final entry in projection.listed)
                  _EntryRow(
                    key: ValueKey(entry.key),
                    entry: entry,
                    projection: projection,
                  ),
              ],
            ),
          ],
        ),
        StandardSection(
          title: t.list.block,
          children: [
            _Rows(
              empty: false,
              children: [
                _AdsPresetRow(projection: projection),
                for (final entry in projection.blocked)
                  _EntryRow(
                    key: ValueKey(entry.key),
                    entry: entry,
                    projection: projection,
                  ),
              ],
            ),
          ],
        ),
        if (projection.providers.isNotEmpty)
          StandardSection(
            title: t.providerRules,
            children: [
              for (final group in projection.providers)
                _ProviderGroup(
                  key: ValueKey(group.group.id),
                  group: group,
                  projection: projection,
                  onOpenMode: onOpenMode,
                ),
              _PriorityRow(projection: projection),
            ],
          ),
        if (projection.hiddenRuleCount > 0)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GlitchButton.link(
              label: t.moreRules(n: projection.hiddenRuleCount),
              onPressed: onOpenMode,
            ),
          ),
        StandardDnsSection(projection: projection),
      ],
    );
  }
}

/// «Add rule» and the routing mode. Desktop: one row, the button at the left
/// and the mode at the column's right edge, raised to the button's height.
/// Phone: the button across the column and the mode under it.
class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.projection, required this.touch});

  final StandardProjection projection;
  final bool touch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final t = context.t.settings.routing;

    final add = GlitchButton.secondary(
      label: t.addRule,
      icon: tokens.icons.add,
      block: touch,
      onPressed: () => showAddRuleWizard(context, ref, projection: projection),
    );

    Widget mode({required bool fill}) => GlitchSegmented<CatchAll>(
      options: [
        GlitchSegment(value: CatchAll.proxyAll, label: t.mode.proxy),
        GlitchSegment(value: CatchAll.directAll, label: t.mode.direct),
      ],
      selected: projection.mode,
      onSelected: (mode) async {
        final result = await ref
            .read(settingsRepositoryProvider)
            .setCatchAll(mode);
        if (context.mounted) reportRoutingWrite(context, ref, result);
      },
      fill: fill,
      itemWidth: fill ? 0 : 128,
      height: fill ? null : tokens.metrics.control / tokens.metrics.scale,
    );

    if (touch) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacingXs,
        children: [add, mode(fill: true)],
      );
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.metrics.spacingSm,
      runSpacing: tokens.metrics.spacingXs,
      children: [add, mode(fill: false)],
    );
  }
}

/// A list's rows as one F19 block. An empty list says «No rules».
class _Rows extends StatelessWidget {
  const _Rows({required this.empty, required this.children});

  final bool empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    if (empty) {
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: 16 * tokens.metrics.scale),
        child: Text(
          context.t.settings.routing.noRules,
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
        ),
      );
    }
    return GlitchSettingsGroup(children: children);
  }
}

class _AdsPresetRow extends ConsumerWidget {
  const _AdsPresetRow({required this.projection});

  final StandardProjection projection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;

    return StandardRow(
      grouped: true,
      lead: GlyphSlot(
        icon: tokens.icons.blocked,
        size: 16,
        color: tokens.colors.fg,
      ),
      onTap: () async {
        final result = await ref
            .read(standardRoutingEditorProvider)
            .setAdsBlocked(projection, blocked: !projection.adsBlocked);
        if (context.mounted) reportRoutingWrite(context, ref, result);
      },
      content: [
        Text(
          context.t.settings.routing.adsPreset,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.rowTitle.copyWith(color: tokens.colors.fg),
        ),
      ],
      trailing: GlitchRowToggle(value: projection.adsBlocked),
    );
  }
}

/// The installed app's artwork for an `app` entry; null for any other kind and
/// until the icon has been read.
Uint8List? _appIcon(WidgetRef ref, StandardEntry entry) =>
    entry.kind == StandardEntryKind.app
        ? ref.watch(installedAppIconProvider(entry.value)).value
        : null;

class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.entry, required this.projection, super.key});

  final StandardEntry entry;
  final StandardProjection projection;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final report = repositoryFailureReporter(context);
    final editor = ref.read(standardRoutingEditorProvider);

    final removed = await editor.remove(entry);
    if (removed case Err()) {
      report(removed);
      return;
    }
    if (!context.mounted) return;
    announceRemoved(
      context,
      () async => report(
        await editor.add(
          kind: entry.kind,
          value: entry.value,
          outcome: entry.outcome,
        ),
      ),
    );
    announceRoutingChange(context, ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final download =
        entry.awaitingGeoFile
            ? ref.watch(
              geoSettingsControllerProvider(
                groupId: projection.defaultGroupId,
                geoipUrl: projection.geoipUrl,
                geositeUrl: projection.geositeUrl,
              ).select((state) => state.value?.geoip.download),
            )
            : null;

    final name = switch (entry.kind) {
      StandardEntryKind.app =>
        ref.watch(installedAppLabelProvider(entry.value)).value ?? entry.value,
      StandardEntryKind.country => countryName(
        entry.value,
        t.$meta.locale.flutterLocale,
      ),
      _ => entry.value,
    };
    final overridden =
        projection.overrides[StandardProjection.overrideKeyOf(entry)];
    final leftOut = _appRuleLeftOut(ref, t, entry);

    final Widget? status = switch (entry) {
      StandardEntry(geoFileMissing: true) => _StatusText(
        t.settings.routing.entryLeftOut.geoMissing,
      ),
      _ when leftOut != null => _StatusText(leftOut),
      StandardEntry(awaitingGeoFile: true) when download != null =>
        _DownloadStatus(download: download),
      StandardEntry(ipOnly: true, kind: StandardEntryKind.country) =>
        _StatusText(t.settings.routing.entryStatus.ipOnly, warning: true),
      _ when overridden != null => _StatusText(
        t.settings.routing.entryStatus.overrides(provider: overridden),
        warning: true,
      ),
      _ => null,
    };

    return StandardRow(
      grouped: true,
      tall: status != null,
      lead: Opacity(
        opacity: entry.geoFileMissing ? 0.4 : 1,
        child: EntryMark(
          kind: entry.kind,
          code: entry.kind == StandardEntryKind.country ? entry.value : null,
          icon: _appIcon(ref, entry),
        ),
      ),
      trailing: RemoveSlot(onRemove: () => _remove(context, ref)),
      content: [
        StandardValueLine(
          value: name,
          tag: entryKindLabel(t, entry.kind),
          dimmed: entry.geoFileMissing,
        ),
        if (status != null) status,
      ],
    );
  }
}

/// The note Advanced shows for an app rule a proxy session leaves out.
String? _appRuleLeftOut(WidgetRef ref, Translations t, StandardEntry entry) {
  if (entry.kind != StandardEntryKind.app) return null;
  final states = ref.watch(ruleSupportProvider).states;
  for (final id in entry.ruleIds) {
    if (states[id] == RuleSupportState.requiresTunnel) {
      return t.settings.routing.entryLeftOut.proxy;
    }
  }
  return null;
}

class _StatusText extends StatelessWidget {
  const _StatusText(this.text, {this.warning = false});

  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.bodyS.copyWith(
        color: warning ? tokens.colors.warningFg : tokens.colors.mutedFg,
      ),
    );
  }
}

/// «Downloading…», a 4 bar and the size, while the geo file a country waits for
/// is being fetched. Where the three do not fit one line, the bar and the size
/// go under the words together (K16).
class _DownloadStatus extends StatelessWidget {
  const _DownloadStatus({required this.download});

  static const _barMinWidth = 24.0;
  static const _barMaxWidth = 160.0;
  static const _barHeight = 4.0;
  static const _lineHeight = 16.0;

  final GeoDownload download;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final words = context.t.settings.routing.geo.downloading;
    final wordsStyle = tokens.typography.bodyS.copyWith(color: colors.mutedFg);
    final wordsText = Text(words, style: wordsStyle);
    final total = download.total;
    if (total == null || total <= 0) return wordsText;

    const megabyte = 1024 * 1024;
    final sizeText = context.t.settings.routing.entryStatus.progress(
      done: download.received ~/ megabyte,
      total: total ~/ megabyte,
    );
    final sizeStyle = tokens.typography.codeS.copyWith(color: colors.mutedFg);
    final barAndSize = [
      Flexible(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _barMinWidth * scale,
            maxWidth: _barMaxWidth * scale,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(metrics.roundPill),
            child: LinearProgressIndicator(
              value: (download.received / total).clamp(0, 1),
              minHeight: _barHeight * scale,
              backgroundColor: colors.surface3,
              color: colors.accentGreen,
            ),
          ),
        ),
      ),
      Text(sizeText, style: sizeStyle),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final oneLine =
            measureLineWidth(context, words, wordsStyle) +
                _barMinWidth * scale +
                measureLineWidth(context, sizeText, sizeStyle) +
                2 * metrics.spacingXs <=
            constraints.maxWidth;
        return oneLine
            ? ConstrainedBox(
              constraints: BoxConstraints(minHeight: _lineHeight * scale),
              child: Row(
                spacing: metrics.spacingXs,
                children: [wordsText, ...barAndSize],
              ),
            )
            : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: metrics.spacing2xs,
              children: [
                wordsText,
                Row(spacing: metrics.spacingXs, children: barAndSize),
              ],
            );
      },
    );
  }
}

/// How many of a provider's rules an opened group lists before the link to
/// Advanced.
const _shownProviderRules = 10;

/// A provider's group (K16, `ProviderRuleGroup`): a block of its own with its
/// head a list row — the chevron, the name and where it applies, the toggle —
/// and, opened, its rules read-only.
class _ProviderGroup extends ConsumerStatefulWidget {
  const _ProviderGroup({
    required this.group,
    required this.projection,
    required this.onOpenMode,
    super.key,
  });

  final VoidCallback onOpenMode;

  final RuleGroupWithRules group;
  final StandardProjection projection;

  @override
  ConsumerState<_ProviderGroup> createState() => _ProviderGroupState();
}

class _ProviderGroupState extends ConsumerState<_ProviderGroup> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final t = context.t;
    final group = widget.group;
    final entries = StandardProjection.entriesOf(
      group.rules,
      widget.projection.appKind,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surface,
        borderRadius: BorderRadius.circular(metrics.roundCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StandardRow(
            endsAtBlockInset: true,
            onTap: () => setState(() => _open = !_open),
            lead: GlyphSlot(
              icon: _open ? tokens.icons.chevronDown : tokens.icons.expand,
              size: 12,
              color: tokens.colors.fg,
            ),
            content: [
              StandardValueLine(
                value: group.label ?? '',
                tag: t.settings.routing.ownServers,
                name: true,
              ),
            ],
            trailing: GlitchTapTarget(
              focus: GlitchSurfaceFocus.outside,
              radius: metrics.roundControl,
              semanticLabel: group.label ?? t.settings.routing.ownServers,
              toggled: group.group.enabled,
              onTap: () async {
                final result = await ref
                    .read(standardRoutingEditorProvider)
                    .setProviderEnabled(
                      group.group.id,
                      enabled: !group.group.enabled,
                    );
                if (context.mounted) reportRoutingWrite(context, ref, result);
              },
              child: GlitchRowToggle(value: group.group.enabled),
            ),
          ),
          if (_open && entries.isNotEmpty)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: metrics.spacingSm,
                end: metrics.spacingXs,
                bottom: metrics.spacingXs,
              ),
              child: Column(
                children: [
                  for (final entry in entries.take(_shownProviderRules))
                    _ProviderRuleLine(entry: entry),
                  if (entries.length > _shownProviderRules)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: GlitchButton.link(
                        label: t.settings.routing.moreRules(
                          n: entries.length - _shownProviderRules,
                        ),
                        onPressed: widget.onOpenMode,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A provider's rule, read-only: the mark, the value and its tag, and the
/// outcome in its outbound's accent at the end.
class _ProviderRuleLine extends ConsumerWidget {
  const _ProviderRuleLine({required this.entry});

  final StandardEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final t = context.t;
    final name = switch (entry.kind) {
      StandardEntryKind.app =>
        ref.watch(installedAppLabelProvider(entry.value)).value ?? entry.value,
      StandardEntryKind.country => countryName(
        entry.value,
        t.$meta.locale.flutterLocale,
      ),
      _ => entry.value,
    };
    final accent = switch (entry.outcome) {
      RuleOutcome.proxy || RuleOutcome.route => colors.accentGreenFg,
      RuleOutcome.direct => colors.accentBlueFg,
      RuleOutcome.reject => colors.accentPinkFg,
    };

    return SizedBox(
      height: 32 * tokens.metrics.scale,
      child: Row(
        spacing: tokens.metrics.spacingSm,
        children: [
          SizedBox.square(
            dimension: 24 * tokens.metrics.scale,
            child: Center(
              child: EntryMark(
                kind: entry.kind,
                code:
                    entry.kind == StandardEntryKind.country
                        ? entry.value
                        : null,
                icon: _appIcon(ref, entry),
              ),
            ),
          ),
          Expanded(
            child: StandardValueLine(
              value: name,
              tag: entryKindLabel(t, entry.kind),
            ),
          ),
          Text(
            outcomeWord(t, entry.outcome),
            maxLines: 1,
            softWrap: false,
            style: tokens.typography.bodyS.copyWith(color: accent),
          ),
        ],
      ),
    );
  }
}

/// «Priority»: where My rules stand among the groups, first or last, a block of
/// its own under the providers' groups. The label and the segments share a
/// line while both fit whole, and the segments drop under the label when they
/// do not: neither is ever cut.
class _PriorityRow extends ConsumerWidget {
  const _PriorityRow({required this.projection});

  final StandardProjection projection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final t = context.t.settings.routing;

    final segments = GlitchSegmented<StandardPriority>(
      options: [
        GlitchSegment(value: StandardPriority.mine, label: t.userRules),
        GlitchSegment(value: StandardPriority.provider, label: t.providerRules),
      ],
      selected: projection.priority,
      onSelected: (priority) async {
        final result = await ref
            .read(standardRoutingEditorProvider)
            .setPriority(projection, priority);
        if (context.mounted) reportRoutingWrite(context, ref, result);
      },
      itemWidth: 96,
      plate: true,
    );

    return GlitchSettingsGroup(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: metrics.listRow),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: metrics.spacingSm,
              vertical: (metrics.listRow - metrics.segment) / 2,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: metrics.spacingSm,
              runSpacing: metrics.spacingXs,
              children: [
                Text(
                  t.priority,
                  maxLines: 1,
                  softWrap: false,
                  style: tokens.typography.rowTitle.copyWith(
                    color: tokens.colors.fg,
                  ),
                ),
                segments,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
