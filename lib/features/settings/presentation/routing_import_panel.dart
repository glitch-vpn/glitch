// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../data/sources/routing_link_import.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_import_flow.dart';
import 'dns_card_body.dart' show domainStrategyLabel;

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
/// nothing to name. A link arriving while one is open is ignored: it can be
/// opened again once the first is closed.
Future<void> openRoutingLink(
  BuildContext context,
  WidgetRef ref,
  String profileJson,
) async {
  final routing = ref.read(openRoutingImportProvider);
  if (routing.open) return;

  routing.open = true;
  try {
    await _readAndShow(context, ref, profileJson);
  } finally {
    routing.open = false;
  }
}

Future<void> _readAndShow(
  BuildContext context,
  WidgetRef ref,
  String profileJson,
) async {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;

  final read = await readRoutingLinkOnWorker(profileJson);
  if (!context.mounted) return;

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
      await showRoutingImport(context, ref, value);
  }
}

/// Shows [link] in its container, asking only for the new group's name. Add
/// writes the group and closes the container; a name another group has stays on
/// the drawer under its field.
Future<void> showRoutingImport(
  BuildContext context,
  WidgetRef ref,
  RoutingLinkImport link,
) {
  final fetcher = ref.read(geoGroupFetcherProvider);
  final rules = ref.read(ruleRepositoryProvider);
  final defaultGroupTitle = context.t.settings.routing.userRules;
  final flow = RoutingImportFlow(
    link: link,
    create:
        (link, name) => rules.createGroupFromRoutingLink(
          link,
          name,
          defaultGroupTitle: defaultGroupTitle,
        ),
  );

  return showRoutingImportPanel(
    context,
    flow: flow,
    onAdded: fetcher.scheduleImportedGroups,
  );
}

/// Shows [flow] in its container. [onAdded] runs once the group exists, and the
/// flow is disposed with the container's footer.
Future<void> showRoutingImportPanel(
  BuildContext context, {
  required RoutingImportFlow flow,
  VoidCallback? onAdded,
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
            onAdded?.call();
            closeGlitchPanel(panelContext);
          case RoutingImportNameTaken():
            break;
          case RoutingImportRefused(:final failure):
            closeGlitchPanel(panelContext);
            report(Err(failure));
        }
      }

      return routingImportContent(panelContext, flow, onAdd: add);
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
            Text(
              labels.name,
              style: tokens.typography.label.copyWith(color: tokens.colors.fg),
            ),
            GlitchField(
              type: GlitchFieldType.appInput,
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
      ],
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
          translations.settings.dns.domainStrategy.label,
          domainStrategyLabel(translations, strategy),
        ),
    ];

    return Container(
      padding: EdgeInsets.all(metrics.spacingSm),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(metrics.roundCard),
        border: Border.all(color: colors.border, width: metrics.scale),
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

  static const height = 24.0;

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return SizedBox(
      height: height * tokens.metrics.scale,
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
