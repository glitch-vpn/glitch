// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import '../application/server_group_choices.dart';
import 'standard_routing_rows.dart';

/// A server group in the words of a checkbox row and of a group's second line.
String serverGroupLabel(Translations t, ServerGroupChoice choice) =>
    choice.isOwn
        ? t.serverSelection.myOwnServers
        : t.settings.routing.scope.provider(provider: choice.name);

/// Where a group applies, in the words of the list's second line and of the
/// «Applies to» value.
String groupScopeLabel(
  Translations t, {
  required String? providerName,
  required bool isProvider,
  required Set<int>? serverGroupIds,
  required List<ServerGroupChoice> choices,
}) {
  final scope = t.settings.routing.scope;
  if (isProvider) return scope.provider(provider: providerName ?? '');
  final ids = serverGroupIds;
  if (ids == null) return scope.all;
  if (ids.isEmpty) return scope.none;
  return [
    for (final choice in choices)
      if (ids.contains(choice.providerId)) serverGroupLabel(t, choice),
  ].join(', ');
}

/// A value the group cannot change, drawn as a locked field (K16
/// `LockedField`): the F2 field's box with its ring a step quieter, the value
/// and a lock at its end. Nothing opens it, so it has no hover or focus.
class LockedField extends StatelessWidget {
  const LockedField({required this.value, super.key});

  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Semantics(
      readOnly: true,
      label: value,
      child: ExcludeSemantics(
        child: Container(
          height: GlitchField.regularHeight * scale,
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
            border: Border.all(color: colors.border, width: scale),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: tokens.metrics.spacingXs,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.body.copyWith(
                    color: colors.strongMuted,
                  ),
                ),
              ),
              GlyphSlot(
                icon: tokens.icons.lock,
                size: 12,
                color: colors.mutedFg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where a group of the user's own applies, open under its row (K16
/// `AppliesToChoice`): «All servers» or «Selected servers» and, under the label
/// of the second, a checkbox row for each server group. Any set may be ticked,
/// and a set left empty applies nowhere rather than everywhere.
class AppliesToChoice extends ConsumerWidget {
  const AppliesToChoice({
    required this.group,
    required this.onAllServers,
    required this.onServerGroups,
    super.key,
  });

  /// The radio and its gap: a checkbox this far in stands under the label.
  static const underChoiceLabel = 28.0;

  final RoutingGroupView group;
  final VoidCallback onAllServers;
  final ValueChanged<Set<int>> onServerGroups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final t = context.t;
    final scope = t.settings.routing.scope;
    final choices = ref.watch(serverGroupChoicesProvider);
    final ticked = group.serverGroupIds;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.listGap,
      children: [
        StandardChoiceRow(
          label: scope.all,
          selected: ticked == null,
          onTap: onAllServers,
        ),
        StandardChoiceRow(
          label: scope.selected,
          selected: ticked != null,
          // Choosing it starts from every server group ticked, so the group
          // reaches what it reached until the user takes one away.
          onTap:
              ticked == null
                  ? () => onServerGroups({
                    for (final choice in choices) choice.providerId,
                  })
                  : () {},
        ),
        if (ticked != null)
          Padding(
            padding: EdgeInsets.only(
              left: underChoiceLabel * tokens.metrics.scale,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.metrics.listGap,
              children: [
                for (final choice in choices)
                  StandardChoiceRow(
                    checkbox: true,
                    label: serverGroupLabel(t, choice),
                    selected: ticked.contains(choice.providerId),
                    onTap:
                        () => onServerGroups({
                          for (final id in ticked)
                            if (id != choice.providerId) id,
                          if (!ticked.contains(choice.providerId))
                            choice.providerId,
                        }),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
