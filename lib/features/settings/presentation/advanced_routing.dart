// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_focus_group.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../application/routing_notifier.dart';
import '../application/selected_routing_group.dart';
import 'new_group_panel.dart';
import 'routing_group_content.dart';
import 'routing_groups_list.dart';
import 'what_applies_panel.dart';

/// K16's Advanced routing: one ordered list of groups with Catch All and FakeIp
/// over it, and the selected group's content. The desktop draws the list in a
/// 256 column beside the content, each scrolling by itself; the phone, and a
/// window whose interface scale leaves the content under [contentMinimum],
/// stack them in the one page.
class AdvancedRouting extends ConsumerWidget {
  const AdvancedRouting({super.key});

  /// The groups column between the page's insets.
  static const groupsColumn = 256.0;

  /// The least width of the content beside the groups, in design pixels, its
  /// insets included.
  static const contentMinimum = 320.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final routing = ref.watch(routingControllerProvider);
    final preferences = ref.watch(preferencesProvider);

    return Material(
      type: MaterialType.transparency,
      child: switch ((routing, preferences)) {
        (AsyncValue(:final error?), _) => StoreFailureCard(error: error),
        (_, AsyncValue(:final error?)) => StoreFailureCard(error: error),
        (AsyncValue(value: final state?), AsyncValue(value: final prefs?)) =>
          _Loaded(state: state, preferences: prefs),
        _ => Padding(
          padding: EdgeInsets.all(tokens.metrics.spacingLg),
          child: const Center(child: GlitchLoader()),
        ),
      },
    );
  }
}

class _Loaded extends ConsumerWidget {
  const _Loaded({required this.state, required this.preferences});

  final RoutingState state;
  final AppPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final selectedId = ref.watch(selectedRoutingGroupProvider);
    final groups = state.groups;
    final selected =
        groups.where((group) => group.id == selectedId).firstOrNull ??
        state.defaultGroup ??
        groups.firstOrNull;
    final desktopScope = context.shellMode.isDesktopScope;

    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrderedGroupsList(groups: groups, selectedId: selected?.id ?? -1),
        SizedBox(height: tokens.metrics.spacingXs),
        NewGroupAction(onPressed: () => showNewGroup(context, ref)),
        SizedBox(height: tokens.metrics.spacingLg),
        PreviewAction(onPressed: () => showWhatApplies(context)),
      ],
    );

    final content =
        selected == null
            ? const SliverToBoxAdapter(child: SizedBox.shrink())
            : RoutingGroupContent(group: selected);

    Widget stacked(EdgeInsets insets) {
      return GlitchFocusGroup(
        child: GlitchRevealKeyboardFocus(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: insets,
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: GlitchFocusGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: tokens.metrics.spacingLg,
                          children: [
                            GlitchSettingsGroup(
                              children: [
                                UngroupedSettings(preferences: preferences),
                              ],
                            ),
                            list,
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.only(top: tokens.metrics.spacingLg),
                      sliver: content,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!desktopScope) return stacked(RoutingPageInset.of(context));

    final column = groupsColumnWidth(tokens.metrics);
    final columns = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: column,
          child: GlitchFocusGroup(
            child: GlitchRevealKeyboardFocus(
              child: SingleChildScrollView(
                padding: _columnPadding(tokens.metrics),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    UngroupedSettings(preferences: preferences),
                    SizedBox(height: tokens.metrics.spacingSm),
                    Divider(
                      height: tokens.metrics.scale,
                      thickness: tokens.metrics.scale,
                      color: tokens.colors.border,
                    ),
                    SizedBox(height: tokens.metrics.spacingSm),
                    list,
                  ],
                ),
              ),
            ),
          ),
        ),
        VerticalDivider(
          width: tokens.metrics.scale,
          thickness: tokens.metrics.scale,
          color: tokens.colors.border,
        ),
        Expanded(
          child: GlitchFocusGroup(
            child: GlitchRevealKeyboardFocus(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: _columnPadding(tokens.metrics),
                    sliver: content,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder:
          (context, constraints) =>
              constraints.maxWidth - column <
                      AdvancedRouting.contentMinimum * tokens.metrics.scale
                  ? stacked(_columnPadding(tokens.metrics))
                  : columns,
    );
  }

  /// Both columns stand 24 under the tab strip and 16 from their sides (K2).
  static EdgeInsets _columnPadding(GlitchMetrics metrics) =>
      EdgeInsets.symmetric(
        horizontal: metrics.spacingMd,
        vertical: metrics.spacingLg,
      );

  static double groupsColumnWidth(GlitchMetrics metrics) =>
      AdvancedRouting.groupsColumn * metrics.scale + 2 * metrics.spacingMd;
}

/// Padding the phone's routing screen puts inside the page scroll.
class RoutingPageInset extends InheritedWidget {
  const RoutingPageInset({
    required this.padding,
    required super.child,
    super.key,
  });

  final EdgeInsets padding;

  static EdgeInsets of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoutingPageInset>()?.padding ??
      EdgeInsets.zero;

  @override
  bool updateShouldNotify(RoutingPageInset old) => padding != old.padding;
}
