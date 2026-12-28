// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_content_warning.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_segmented.dart' show GlitchOutboundTone;
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/own_route.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/db/tables.dart';
import '../../../data/data_providers.dart';
import '../../../data/sources/routing_link_import.dart';
import '../../../data/sources/rule_content.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_import_flow.dart';
import 'rule_labels.dart';

/// Whether a routing import is being read or shown, so a second link finds the
/// first one still open and does not replace what the user is typing into it.
class OpenRoutingImport {
  bool open = false;
}

final openRoutingImportProvider = Provider<OpenRoutingImport>(
  (ref) => OpenRoutingImport(),
);

/// Reads the profile a routing link carried and opens «Import routing profile»
/// (AS9, AP8, AM11) over it: a drawer on the desktop, a sheet on the phone. A
/// profile the app would refuse is a toast and no container, since there is
/// nothing to name. False where the link was left out: while one is open, or
/// where [mayOpen] says no once the profile is read.
Future<bool> openRoutingLink(
  BuildContext context,
  WidgetRef ref,
  String profileJson, {
  bool Function()? mayOpen,
}) async {
  final routing = ref.read(openRoutingImportProvider);
  if (routing.open) return false;

  routing.open = true;
  try {
    return await _readAndShow(context, ref, profileJson, mayOpen);
  } finally {
    routing.open = false;
  }
}

Future<bool> _readAndShow(
  BuildContext context,
  WidgetRef ref,
  String profileJson,
  bool Function()? mayOpen,
) async {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;

  final read = await readRoutingLinkOnWorker(profileJson);
  if (!context.mounted) return true;

  switch (read) {
    case null:
      toasts?.show(
        type: GlitchToastType.warning,
        message: translations.routingLink.refused.profile,
      );
    case Err(:final failure):
      toasts?.show(
        type: GlitchToastType.warning,
        message: failure.localized(translations),
      );
    case Ok(:final value):
      if (!(mayOpen?.call() ?? true)) return false;
      await showRoutingImport(context, ref, value);
  }
  return true;
}

/// Shows [link] in its container, asking only for the new group's name. Add
/// writes the group and closes the container; a name another group has stays on
/// the drawer under its field.
Future<void> showRoutingImport(
  BuildContext context,
  WidgetRef ref,
  RoutingLinkImport link,
) {
  final rules = ref.read(ruleRepositoryProvider);
  final report = repositoryFailureReporter(context);
  final defaultGroupTitle = context.t.settings.routing.userRules;
  final flow = RoutingImportFlow(
    link: link,
    create: (link, name) async {
      final created = await rules.createGroupFromRoutingLink(
        link,
        name,
        defaultGroupTitle: defaultGroupTitle,
      );
      // The panel tells a failure itself.
      if (created is Ok) report(created);
      return created;
    },
  );

  return showRoutingImportPanel(context, flow: flow..holdInput());
}

/// Shows [flow] in its container, whose footer disposes it.
Future<void> showRoutingImportPanel(
  BuildContext context, {
  required RoutingImportFlow flow,
}) {
  final report = repositoryFailureReporter(context);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: flow,
    builder: (panelContext) {
      Future<void> add() async {
        switch (await flow.submit()) {
          case RoutingImportAdded():
            closeOwnRoute(panelContext);
          case RoutingImportNameTaken():
            break;
          case RoutingImportRefused(:final failure):
            closeOwnRoute(panelContext);
            report(Err(failure));
        }
      }

      return routingImportContent(panelContext, flow, onAdd: add).withInputHeld(
        flow.inputHeld,
        onTransitionEnded: flow.endInputTransition,
      );
    },
  );
}

/// The container's content for [flow]: the name, what the group will hold, and
/// Add.
GlitchPanelContent routingImportContent(
  BuildContext context,
  RoutingImportFlow flow, {
  required VoidCallback onAdd,
}) {
  final tokens = context.tokens;
  final labels = context.t.routingImport;

  return GlitchPanelContent(
    title: labels.title,
    icon: tokens.icons.routing,
    // It waits for Add, as a link's confirmation does.
    holdsChoice: true,
    body: RoutingImportBody(flow: flow, onAdd: onAdd),
    // The footer outlives the body's exit, so the flow is held there.
    footer: _FlowOwner(
      flow: flow,
      child: GlitchButton.secondary(
        label: context.t.addConfig.submit,
        icon: tokens.icons.add,
        block: true,
        loading: flow.adding,
        onPressed: flow.canAdd ? onAdd : null,
      ),
    ),
  );
}

class _FlowOwner extends StatefulWidget {
  const _FlowOwner({required this.flow, required this.child});

  final RoutingImportFlow flow;
  final Widget child;

  @override
  State<_FlowOwner> createState() => _FlowOwnerState();
}

class _FlowOwnerState extends State<_FlowOwner> {
  @override
  void dispose() {
    widget.flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class RoutingImportBody extends StatelessWidget {
  const RoutingImportBody({required this.flow, required this.onAdd, super.key});

  final RoutingImportFlow flow;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.routingImport;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.spacingXs,
          children: [
            ExcludeSemantics(
              child: Text(
                labels.name,
                style: tokens.typography.label.copyWith(
                  color: tokens.colors.fg,
                ),
              ),
            ),
            GlitchField(
              type: GlitchFieldType.appInput,
              semanticLabel: labels.name,
              controller: flow.name,
              autofocus: true,
              tone:
                  flow.nameTaken ? GlitchFieldTone.error : GlitchFieldTone.none,
              message: flow.nameTaken ? labels.nameTaken : null,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (flow.canAdd) onAdd();
              },
            ),
          ],
        ),
        _ProfileSummary(link: flow.link),
        _RuleList(rules: flow.link.rules),
      ],
    );
  }
}

/// Every rule of the profile, read-only, under a count of the ones that send
/// traffic outside the VPN. The user reads the marked ones before Add, since
/// the group lands switched on.
class _RuleList extends StatelessWidget {
  const _RuleList({required this.rules});

  final List<RuleSpec> rules;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final outside = rules.where((rule) => rule.bypassesVpn).length;
    final rowExtent =
        _ImportRuleRow.heightIn(context) + tokens.metrics.spacingXs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        if (outside > 0)
          GlitchContentWarning(
            text: context.t.routingImport.outsideVpn(n: outside),
          ),
        SizedBox(
          height: min(rules.length, _rowsBeforeScrolling) * rowExtent,
          child: ListView.builder(
            primary: false,
            itemExtent: rowExtent,
            itemCount: rules.length,
            itemBuilder:
                (context, index) => Padding(
                  padding: EdgeInsets.only(bottom: tokens.metrics.spacingXs),
                  child: _ImportRuleRow(rule: rules[index]),
                ),
          ),
        ),
      ],
    );
  }

  /// The rows a profile shows before its list scrolls on its own: a link holds
  /// thousands of rules, and only the ones in view are built.
  static const _rowsBeforeScrolling = 12;
}

/// K16's rule row at the width of a sheet: the kind chip, the value on one line,
/// the outcome in its outbound's accent. A rule that sends traffic outside the
/// VPN has an `accent-yellow` ring and a `warning` before its outcome; the slot
/// stays on every row so the outcomes share one edge.
class _ImportRuleRow extends StatelessWidget {
  const _ImportRuleRow({required this.rule});

  static const _minimumHeight = 32.0;
  static const _kindColumn = 72.0;
  static const _outcomeColumn = 48.0;
  static const _maximumValue = 256;

  /// The row's own height, or its line at a large text size with 4 clear above
  /// and below.
  static double heightIn(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    return heightHoldingLine(
      context,
      tokens.typography.codeS,
      minimum: _minimumHeight * metrics.scale,
      clearance: metrics.spacing2xs,
    );
  }

  final RuleSpec rule;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final marked = rule.bypassesVpn;

    return Container(
      height: heightIn(context),
      padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(metrics.roundCard),
        border:
            marked
                ? Border.all(color: colors.warningMark, width: metrics.scale)
                : null,
      ),
      child: Row(
        spacing: metrics.spacingXs,
        children: [
          SizedBox(
            width: _kindColumn * metrics.scale,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _KindChip(label: ruleKindLabel(translations, rule.kind)),
            ),
          ),
          Expanded(
            child: Text(
              clampedForDisplay(rule.value, maximum: _maximumValue),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.codeS.copyWith(color: colors.fg),
            ),
          ),
          GlyphSlot(
            icon: tokens.icons.warning,
            size: 12,
            color: marked ? colors.warningMark : Colors.transparent,
          ),
          SizedBox(
            width: _outcomeColumn * metrics.scale,
            child: Text(
              ruleOutcomeLabel(translations, rule.outcome),
              maxLines: 1,
              style: tokens.typography.codeS.copyWith(
                color: _tone(rule.outcome).accent(colors),
              ),
            ),
          ),
        ],
      ),
    );
  }

  GlitchOutboundTone _tone(RuleOutcome outcome) => switch (outcome) {
    RuleOutcome.proxy => GlitchOutboundTone.proxy,
    RuleOutcome.direct => GlitchOutboundTone.direct,
    RuleOutcome.reject => GlitchOutboundTone.reject,
    RuleOutcome.route => GlitchOutboundTone.proxy,
  };
}

class _KindChip extends StatelessWidget {
  const _KindChip({required this.label});

  static const _minimumHeight = 24.0;

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Container(
      constraints: BoxConstraints(minHeight: _minimumHeight * metrics.scale),
      padding: EdgeInsets.symmetric(horizontal: metrics.spacingXs),
      decoration: BoxDecoration(
        color: tokens.colors.surface3,
        borderRadius: BorderRadius.circular(metrics.roundControl),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the group will hold, read-only: the rule count, each geo file and
/// resolver by its host alone, the domain strategy.
class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.link});

  final RoutingLinkImport link;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final labels = translations.routingImport;
    final geo = translations.settings.routing.geo;

    final facts = <(String, String)>[
      (labels.rules, '${link.rules.length}'),
      if (link.geoipUrl case final url?) (geo.geoip, addressHost(url)),
      if (link.geositeUrl case final url?) (geo.geosite, addressHost(url)),
      if (_hosts(link.dnsServers) case final hosts when hosts.isNotEmpty)
        (labels.dnsThroughVpn, hosts),
      if (_hosts(link.dnsDirectServers) case final hosts when hosts.isNotEmpty)
        (labels.dnsBypassVpn, hosts),
      if (link.domainStrategy case final strategy?)
        (
          translations.settings.routing.domainStrategy.label,
          domainStrategyLabel(translations, strategy),
        ),
    ];

    return Container(
      padding: EdgeInsets.all(metrics.spacingSm),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(metrics.roundCard),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [for (final (label, value) in facts) _Fact(label, value)],
      ),
    );
  }

  String _hosts(List<String> resolvers) => {
    for (final resolver in resolvers)
      if (addressHost(resolver) case final host when host.isNotEmpty) host,
  }.join(', ');
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  static const minimumHeight = 24.0;

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: minimumHeight * tokens.metrics.scale,
      ),
      child: Row(
        spacing: tokens.metrics.spacingSm,
        children: [
          Text(
            label,
            maxLines: 1,
            style: tokens.typography.labelS.copyWith(color: colors.mutedFg),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: tokens.typography.codeS.copyWith(color: colors.fg),
            ),
          ),
        ],
      ),
    );
  }
}
