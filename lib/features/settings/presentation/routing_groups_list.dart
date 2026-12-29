// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_focus_group.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/routing_plan.dart' show UnknownServers;
import '../../../data/vpn/routing_rules_service.dart' show RuleSupportState;
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import '../application/rule_support.dart';
import '../application/selected_routing_group.dart';
import '../application/server_group_choices.dart';
import 'applies_to.dart';
import 'group_out_of_force.dart';
import 'setting_warning.dart';

/// K16's settings that belong to no group: Catch All and FakeIp. They sit at the
/// top of the groups column, as rows of the column's own padding.
class UngroupedSettings extends ConsumerWidget {
  const UngroupedSettings({required this.preferences, super.key});

  final AppPreferences preferences;

  bool _warnAboutDns(WidgetRef ref) {
    if (preferences.fakeIp || preferences.catchAll != CatchAll.directAll) {
      return false;
    }
    final reach = ref.watch(currentReachProvider);
    if (reach == null && preferences.selection != null) return false;
    // A user can choose apps before choosing their first server.
    const beforeSelection = GroupReach(
      scope: UnknownServers(),
      everyProviderAuto: false,
      engine: null,
    );
    final plan = ref.watch(reachPlanProvider(reach ?? beforeSelection));
    if (plan == null) return false;
    final support = ref.watch(ruleSupportProvider).states;
    bool carries(RuleOutcome outcome) =>
        plan.rules[outcome]?.any(
          (entry) =>
              (entry.rule.kind == RuleKind.app ||
                  entry.rule.kind == RuleKind.process) &&
              support[entry.rule.id] == RuleSupportState.supported,
        ) ??
        false;
    return carries(RuleOutcome.proxy) || carries(RuleOutcome.route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.routing;
    final outcomes = labels.ruleOutcome;
    final warning = _warnAboutDns(ref) ? labels.fakeIp.dnsLeak : null;

    Future<void> setCatchAll(CatchAll value) async {
      final report = repositoryFailureReporter(context);
      report(await ref.read(settingsRepositoryProvider).setCatchAll(value));
    }

    Future<void> setFakeIp() async {
      final report = repositoryFailureReporter(context);
      report(
        await ref
            .read(settingsRepositoryProvider)
            .setFakeIp(!preferences.fakeIp),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: tokens.metrics.listRow),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
            child: Center(
              heightFactor: 1,
              child: OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                spacing: tokens.metrics.spacingSm,
                overflowSpacing: tokens.metrics.spacingXs,
                children: [
                  Text(
                    labels.catchAll.title,
                    style: tokens.typography.rowTitle.copyWith(
                      color: colors.fg,
                    ),
                  ),
                  GlitchOutboundSegmented<CatchAll>(
                    height: tokens.metrics.segment / tokens.metrics.scale,
                    selected: preferences.catchAll,
                    onSelected: setCatchAll,
                    options: [
                      GlitchOutboundOption(
                        value: CatchAll.directAll,
                        label: outcomes.direct,
                        tone: GlitchOutboundTone.direct,
                      ),
                      GlitchOutboundOption(
                        value: CatchAll.proxyAll,
                        label: outcomes.proxy,
                        tone: GlitchOutboundTone.proxy,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        GlitchTapTarget(
          focus: GlitchSurfaceFocus.inside,
          radius: tokens.metrics.roundControl,
          semanticLabel: labels.fakeIp.title,
          semanticHint: [
            labels.fakeIp.description,
            if (warning != null) warning,
          ].join('\n'),
          checked: preferences.fakeIp,
          onTap: setFakeIp,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.metrics.spacingSm,
              vertical: tokens.metrics.spacingXs,
            ),
            child: Row(
              spacing: tokens.metrics.spacingSm,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        labels.fakeIp.title,
                        style: tokens.typography.rowTitle.copyWith(
                          color: colors.fg,
                        ),
                      ),
                      Text(
                        labels.fakeIp.description,
                        style: tokens.typography.bodyS.copyWith(
                          color: colors.mutedFg,
                        ),
                      ),
                    ],
                  ),
                ),
                GlitchCheckbox(value: preferences.fakeIp),
              ],
            ),
          ),
        ),
        if (warning != null)
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.metrics.spacingSm,
                context.shellMode.isDesktopScope
                    ? 0
                    : tokens.metrics.spacing2xs,
                tokens.metrics.spacingSm,
                context.shellMode.isDesktopScope ? 0 : tokens.metrics.spacingSm,
              ),
              child: SettingWarning(text: warning),
            ),
          ),
      ],
    );
  }
}

/// The groups as one ordered list: a handle, the place in the order, the name
/// over where it applies and why it is not in force, the toggler. Dragging the
/// handle reorders; on the
/// phone a long press on the row drags.
class OrderedGroupsList extends ConsumerWidget {
  const OrderedGroupsList({
    required this.groups,
    required this.selectedId,
    super.key,
  });

  final List<RoutingGroupView> groups;
  final int selectedId;

  Future<void> _reorder(
    BuildContext context,
    WidgetRef ref,
    int oldIndex,
    int newIndex,
  ) async {
    final ids = [for (final group in groups) group.id];
    final moved = ids.removeAt(oldIndex);
    ids.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, moved);
    final report = repositoryFailureReporter(context);
    report(await ref.read(ruleRepositoryProvider).reorderGroups(ids));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final touch = !context.shellMode.isDesktopScope;

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: groups.length,
      proxyDecorator:
          (child, _, _) =>
              Material(type: MaterialType.transparency, child: child),
      onReorderItem: (from, to) => _reorder(context, ref, from, to + 1),
      itemBuilder: (context, index) {
        final group = groups[index];
        return Padding(
          key: ValueKey(group.id),
          padding: EdgeInsets.only(bottom: tokens.metrics.listGap),
          child: GlitchFocusGroup(
            child: _GroupRow(
              group: group,
              number: index + 1,
              index: index,
              selected: group.id == selectedId,
              dragsOnLongPress: touch,
            ),
          ),
        );
      },
    );
  }
}

class _GroupRow extends ConsumerWidget {
  const _GroupRow({
    required this.group,
    required this.number,
    required this.index,
    required this.selected,
    required this.dragsOnLongPress,
  });

  final RoutingGroupView group;
  final int number;
  final int index;
  final bool selected;
  final bool dragsOnLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final t = context.t;
    final title =
        group.isDefault ? t.settings.routing.userRules : (group.label ?? '');
    final reach = ref.watch(currentReachProvider);
    final leftOut = reach != null && reach.leavesOut(group.source);

    Future<void> toggle() async {
      final report = repositoryFailureReporter(context);
      final result = await ref
          .read(routingControllerProvider.notifier)
          .setGroupEnabled(group.id, enabled: !group.enabled);
      report(result);
    }

    final handle = GlyphSlot(
      icon: tokens.icons.dragHandle,
      size: 16,
      box: 24,
      color: colors.mutedFg,
    );

    final row = GlitchSurface(
      calm: colors.bg,
      hovered: colors.surface,
      pressed: colors.surface2,
      selected: selected,
      onTap:
          () =>
              ref.read(selectedRoutingGroupProvider.notifier).select(group.id),
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
          ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.metrics.listRowTall),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.metrics.spacing2xs,
            leftOut ? tokens.metrics.spacingXs : 0,
            tokens.metrics.spacingSm,
            leftOut ? tokens.metrics.spacingXs : 0,
          ),
          child: Row(
            spacing: tokens.metrics.spacingXs,
            children: [
              if (dragsOnLongPress)
                handle
              else
                ReorderableDragStartListener(index: index, child: handle),
              SizedBox(
                width: 16 * tokens.metrics.scale,
                child: Text(
                  '$number',
                  style: tokens.typography.codeS.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  // The row's box already sets the minimum, so the lines take
                  // only the height they need.
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.rowTitle.copyWith(
                        color: colors.fg,
                      ),
                    ),
                    if (!leftOut || !group.isProvider)
                      Text(
                        groupScopeLabel(
                          t,
                          providerName: group.providerName,
                          isProvider: group.isProvider,
                          serverGroupIds: group.serverGroupIds,
                          choices: ref.watch(serverGroupChoicesProvider),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.bodyS.copyWith(
                          color: colors.mutedFg,
                        ),
                      ),
                    if (leftOut)
                      GroupOutOfForce(group: group.source, reach: reach),
                  ],
                ),
              ),
              GlitchTapTarget(
                focus: GlitchSurfaceFocus.outside,
                radius: tokens.metrics.roundControl,
                semanticLabel: title,
                toggled: group.enabled,
                onTap: toggle,
                child: GlitchRowToggle(value: group.enabled),
              ),
            ],
          ),
        ),
      ),
    );

    return dragsOnLongPress
        ? ReorderableDelayedDragStartListener(index: index, child: row)
        : row;
  }
}

/// The «New group» button and the note under the list.
class NewGroupAction extends StatelessWidget {
  const NewGroupAction({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        GlitchButton.secondary(
          label: labels.group.kNew,
          icon: tokens.icons.add,
          block: true,
          onPressed: onPressed,
        ),
        Text(
          labels.orderNote,
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
        ),
      ],
    );
  }
}

/// «See what applies to a server»: not a setting and not a list button, so a
/// dashed line with no fill, as wide as its column.
class PreviewAction extends StatelessWidget {
  const PreviewAction({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      calm: colors.bg,
      hovered: colors.surface,
      pressed: colors.surface2,
      onTap: onPressed,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
          ),
      child: CustomPaint(
        foregroundPainter: _DashedRing(
          color: colors.strongMuted,
          radius: tokens.metrics.roundControl,
          width: scale,
        ),
        child: SizedBox(
          height: tokens.metrics.control,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: tokens.metrics.spacingXs,
            children: [
              GlyphSlot(
                icon: tokens.icons.addressShown,
                size: 16,
                color: colors.fg,
              ),
              Flexible(
                child: Text(
                  context.t.settings.routing.preview.action,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.labelS.copyWith(color: colors.fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRing extends CustomPainter {
  const _DashedRing({
    required this.color,
    required this.radius,
    required this.width,
  });

  final Color color;
  final double radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final path =
        Path()..addRRect(
          RRect.fromRectAndRadius(
            (Offset(width / 2, width / 2)) &
                Size(size.width - width, size.height - width),
            Radius.circular(radius),
          ),
        );
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width;
    final dash = 4 * width;
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += dash * 2) {
        canvas.drawPath(metric.extractPath(at, at + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRing old) =>
      old.color != color || old.radius != radius || old.width != width;
}
