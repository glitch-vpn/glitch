// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import 'applies_to.dart';
import 'geo_settings_section.dart';
import 'group_dns_section.dart';
import 'routing_changes.dart';

/// K16's «Applies to» of a group of the user's own, NP33 and NM41: the choice in
/// a drawer on the desktop and a sheet on the phone. A tap writes at once and
/// the panel stays open, so a set of server groups is ticked in one visit.
Future<void> showAppliesToPanel(
  BuildContext context,
  WidgetRef ref, {
  required int groupId,
}) => _showGroupPanel(
  context,
  groupId: groupId,
  title: (t) => t.settings.routing.appliesTo,
  icon: (tokens) => tokens.icons.vpnLock,
  body: (group) => _AppliesToBody(group: group),
);

/// K17's «Geo files», NP8 and NM43: the two geodats in a panel.
Future<void> showGeoFilesPanel(
  BuildContext context,
  WidgetRef ref, {
  required int groupId,
}) => _showGroupPanel(
  context,
  groupId: groupId,
  title: (t) => t.settings.routing.geo.title,
  icon: (tokens) => tokens.icons.globe,
  body:
      (group) => GeoSettingsSection(
        groupId: group.id,
        geoipUrl: group.group.geoipUrl,
        geositeUrl: group.group.geositeUrl,
        editable: group.isDefault,
      ),
);

/// K19's «DNS» of a group, NP6, NP34, NM10 and NM42: the servers, the domain
/// strategy and the default group's records in a panel.
Future<void> showDnsPanel(
  BuildContext context,
  WidgetRef ref, {
  required int groupId,
}) => _showGroupPanel(
  context,
  groupId: groupId,
  title: (t) => t.settings.routing.dns.title,
  icon: (tokens) => tokens.icons.dns,
  body: (group) => GroupDnsSection(group: group),
);

/// A panel of one group's setting. The body follows the group as the routing
/// state holds it now, so a write shows in the panel that made it. Its fields
/// commit as they lose focus, so there is no footer, and none takes focus
/// before the user does.
Future<void> _showGroupPanel(
  BuildContext context, {
  required int groupId,
  required String Function(Translations t) title,
  required IconData Function(GlitchTokens tokens) icon,
  required Widget Function(RoutingGroupView group) body,
}) {
  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder:
        (panel) => GlitchPanelContent(
          title: title(panel.t),
          icon: icon(panel.tokens),
          focusesField: false,
          body: _LiveGroup(groupId: groupId, builder: body),
        ),
  );
}

class _LiveGroup extends ConsumerWidget {
  const _LiveGroup({required this.groupId, required this.builder});

  final int groupId;
  final Widget Function(RoutingGroupView group) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group =
        ref
            .watch(routingControllerProvider)
            .value
            ?.groups
            .where((candidate) => candidate.id == groupId)
            .firstOrNull;
    return group == null ? const SizedBox.shrink() : builder(group);
  }
}

class _AppliesToBody extends ConsumerWidget {
  const _AppliesToBody({required this.group});

  final RoutingGroupView group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(routingControllerProvider.notifier);

    Future<void> report(
      Future<Result<Object?, RepositoryFailure>> write,
    ) async {
      final result = await write;
      if (context.mounted) reportRoutingWrite(context, ref, result);
    }

    return AppliesToChoice(
      group: group,
      onAllServers:
          () => report(controller.setGroupAppliesToAllServers(group.id)),
      onServerGroups:
          (ids) =>
              report(controller.setGroupAppliesToServerGroups(group.id, ids)),
      onToggleServerGroup:
          (providerId) =>
              report(controller.toggleGroupServerGroup(group.id, providerId)),
    );
  }
}
