// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show KeyDownEvent;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/failure_text.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/result.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_checkbox.dart';
import '../../../../core/ui/glitch_loader.dart';
import '../../../../core/ui/glitch_section.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_more_below.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/db/app_database.dart' show RoutingRule;
import '../../../../data/db/tables.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/app_picker_controller.dart';
import '../../application/routing_notifier.dart';
import '../../application/split_tunneling_controller.dart';
import '../app_choice_row.dart';
import '../routing_changes.dart';
import 'tv_choice_row.dart';

/// Opens split tunnelling (TV60) from Routing's row and, on the way back, says
/// once that a changed list applies on the next connection (TV62): a toast on
/// the television takes the focus, so one per tick would cost a Back each.
Future<void> pushTvSplitTunneling(
  BuildContext context,
  WidgetRef ref, {
  required int groupId,
  required CatchAll mode,
}) async {
  var changed = false;
  await pushTvScreen<void>(
    context,
    (_) => TvSplitTunnelingScreen(
      groupId: groupId,
      initialOutcome: openingOutcome(mode),
      onChanged: () => changed = true,
    ),
  );
  if (changed && context.mounted) announceRoutingChange(context, ref);
}

/// The list the routing mode makes the useful one: in All through VPN the apps
/// that bypass it, in Selected only the apps that go through it.
RuleOutcome openingOutcome(CatchAll mode) => switch (mode) {
  CatchAll.proxyAll => RuleOutcome.direct,
  CatchAll.directAll => RuleOutcome.proxy,
};

/// K35's split tunnelling, a screen of its own under Settings (TV60): in the
/// lead «Hide system apps» and the rule type, whose rows ↑ and ↓ walk without
/// choosing, and in main the apps by name in one block, OK ticking a row where
/// it stands.
class TvSplitTunnelingScreen extends ConsumerStatefulWidget {
  const TvSplitTunnelingScreen({
    required this.groupId,
    required this.initialOutcome,
    required this.onChanged,
    super.key,
  });

  final int groupId;
  final RuleOutcome initialOutcome;

  /// Told when a tick wrote the group's rules.
  final VoidCallback onChanged;

  @override
  ConsumerState<TvSplitTunnelingScreen> createState() =>
      _TvSplitTunnelingScreenState();
}

class _TvSplitTunnelingScreenState
    extends ConsumerState<TvSplitTunnelingScreen> {
  final _hideNode = FocusNode();
  final _bypassNode = FocusNode();
  final _throughNode = FocusNode();
  final _firstAppNode = FocusNode();
  final _backNode = FocusNode();
  final _scroll = ScrollController();

  late RuleOutcome _outcome = widget.initialOutcome;

  /// The lead row the D-pad left last, which ← returns to.
  late FocusNode _leadReturn =
      _outcome == RuleOutcome.direct ? _bypassNode : _throughNode;

  /// A key or OK has been pressed, so the screen no longer moves the D-pad on
  /// its own.
  bool _keyPressed = false;
  bool _openedOnList = false;

  List<FocusNode> get _lead => [_hideNode, _bypassNode, _throughNode];

  @override
  void initState() {
    super.initState();
    for (final node in _lead) {
      node.addListener(() {
        if (node.hasFocus && _keyPressed) _leadReturn = node;
      });
    }
  }

  @override
  void dispose() {
    for (final node in [..._lead, _firstAppNode, _backNode]) {
      node.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) _keyPressed = true;
    final direction = tvDirectionOf(event);
    final focus = FocusManager.instance.primaryFocus;
    // The rule type is the last of the lead, and the list does not follow it
    // by ↓; ↑ from the first app goes to the way back, not to the lead.
    if (direction == TvDirection.down && focus == _throughNode) {
      return KeyEventResult.handled;
    }
    if (direction == TvDirection.up && focus == _firstAppNode) {
      _backNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (direction != TvDirection.left && direction != TvDirection.right) {
      return KeyEventResult.ignored;
    }
    final inLead = focus != null && _lead.contains(focus);
    if (direction == TvDirection.right &&
        inLead &&
        _firstAppNode.context != null) {
      _firstAppNode.requestFocus();
    } else if (direction == TvDirection.left && !inLead) {
      _leadReturn.requestFocus();
    }
    return KeyEventResult.handled;
  }

  /// The listing's first row takes the D-pad once the apps are read, unless the
  /// person has already moved it.
  void _openOnList() {
    if (_openedOnList) return;
    _openedOnList = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_keyPressed && _firstAppNode.context != null) {
        _firstAppNode.requestFocus();
      }
    });
  }

  void _pick(RuleOutcome outcome) {
    _keyPressed = true;
    setState(() => _outcome = outcome);
  }

  Future<void> _toggle(String value, List<RoutingRule> groupRules) async {
    _keyPressed = true;
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(splitTunnelingControllerProvider)
        .toggle(
          groupId: widget.groupId,
          kind: RuleKind.app,
          value: value,
          outcome: _outcome,
          groupRules: groupRules,
        );
    report(result);
    if (result is Ok) widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final labels = t.settings.routing;
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final hideSystemApps = ref.watch(hideSystemAppsProvider);
    final picker = ref.watch(appPickerControllerProvider);
    final groupRules = [
      for (final view
          in ref
                  .watch(routingControllerProvider)
                  .value
                  ?.groupById(widget.groupId)
                  ?.rules ??
              const <RoutingRuleView>[])
        view.rule,
    ];

    // The nodes are the screen's to move the D-pad by; only the tests read
    // their debug labels.
    _backNode.debugLabel = t.navigation.settings;
    _hideNode.debugLabel = labels.appPicker.hideSystemApps;
    _bypassNode.debugLabel = labels.list.bypass;
    _throughNode.debugLabel = labels.list.through;

    final lead = Padding(
      padding: EdgeInsets.only(top: TvLayout.overlineLine * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacingLg,
        children: [
          GlitchSettingsGroup.unclipped(
            children: [
              TvSettingsRow(
                label: labels.appPicker.hideSystemApps,
                control: GlitchCheckbox(value: hideSystemApps),
                focusNode: _hideNode,
                onSelect: () {
                  _keyPressed = true;
                  ref
                      .read(hideSystemAppsProvider.notifier)
                      .set(!hideSystemApps);
                },
              ),
            ],
          ),
          GlitchSection(
            title: labels.wizard.ruleType,
            children: [
              GlitchSettingsGroup.unclipped(
                children: [
                  TvChoiceRow(
                    label: labels.list.bypass,
                    selected: _outcome == RuleOutcome.direct,
                    focusNode: _bypassNode,
                    onSelect: () => _pick(RuleOutcome.direct),
                  ),
                  TvChoiceRow(
                    label: labels.list.through,
                    selected: _outcome == RuleOutcome.proxy,
                    focusNode: _throughNode,
                    onSelect: () => _pick(RuleOutcome.proxy),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    final rows = switch (picker) {
      AppPickerLoading() => const SliverToBoxAdapter(
        child: Center(child: GlitchLoader()),
      ),
      AppPickerUnavailable(:final failure) => SliverToBoxAdapter(
        child: _Note(failure.localized(t)),
      ),
      AppPickerReady(:final apps, :final icons) => _apps(
        splitTunnelingRows(
          apps: apps,
          rules: groupRules,
          kind: RuleKind.app,
          outcome: _outcome,
        ),
        icons,
        groupRules,
      ),
    };

    final reach = TvLayout.focusRoom * scale;

    return TvScreen(
      main: false,
      backFocusNode: _backNode,
      backLabel: t.navigation.settings,
      title: labels.splitTunneling,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: TvLayout.gutter * scale,
          children: [
            SizedBox(width: TvLayout.leadWidth * scale, child: lead),
            Expanded(
              child: TvFocusRoom(
                child: Stack(
                  children: [
                    CustomScrollView(
                      controller: _scroll,
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.all(reach).copyWith(
                            bottom: reach + TvLayout.moreBelowFade * scale,
                          ),
                          sliver: SliverMainAxisGroup(
                            slivers: [
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    bottom: tokens.metrics.spacingSm,
                                  ),
                                  child: GlitchSectionTitle(labels.chooseApps),
                                ),
                              ),
                              rows,
                            ],
                          ),
                        ),
                      ],
                    ),
                    TvMoreBelow(scroll: _scroll),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The apps as one F19 block built row by row, so a long listing costs the
  /// rows in view and not every package on the device.
  Widget _apps(
    List<SplitTunnelingRow> rows,
    Map<String, Uint8List> icons,
    List<RoutingRule> groupRules,
  ) {
    if (rows.isEmpty) {
      return SliverToBoxAdapter(
        child: _Note(context.t.settings.routing.appPicker.empty),
      );
    }
    _openOnList();
    _firstAppNode.debugLabel = rows.first.app.label;
    final scale = context.tokens.metrics.scale;
    final radius = context.tokens.metrics.roundCard;

    return GlitchSettingsGroupSliver.unclipped(
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        return TvFocusBox(
          key: ValueKey(row.app.value),
          label: row.app.label,
          radius: radius,
          // The scroll view reaches the ring's room below the fade's box.
          clearBelow: (TvLayout.moreBelowFade + TvLayout.focusRoom) * scale,
          focusNode: index == 0 ? _firstAppNode : null,
          onSelect: () => _toggle(row.app.value, groupRules),
          builder:
              (context, focused) => ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: AppChoiceRow(
                  app: row.app,
                  icon: icons[row.app.iconKey],
                  checked: row.placement is AppPlacedHere,
                  movesFrom: switch (row.placement) {
                    AppPlacedElsewhere(:final outcome) => outcome,
                    _ => null,
                  },
                  grouped: true,
                  lifted: focused,
                  onTap: () => _toggle(row.app.value, groupRules),
                ),
              ),
        );
      },
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.metrics.spacingMd),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
      ),
    );
  }
}
