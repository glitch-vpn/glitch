// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/ui/failure_reporter.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart' show RuleGroup;
import '../../../data/db/tables.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/sources/dns_editor_text.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/routing_plan.dart' show allowedResolvers;
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import '../application/rule_support.dart';
import '../application/standard_routing.dart';
import '../../../core/ui/standard_choice_row.dart';
import 'standard_routing_rows.dart';

/// The well-known resolvers Standard offers (K19, `DNS_PRESETS`), their
/// addresses shown at the end of the rows. The names are the resolvers' own.
const standardDnsPresets = [
  (StandardDns.cloudflare, 'Cloudflare', '1.1.1.1'),
  (StandardDns.quad9, 'Quad9', '9.9.9.9'),
  (StandardDns.adguard, 'AdGuard', '94.140.14.14'),
  (StandardDns.google, 'Google', '8.8.8.8'),
];

/// The words of the choice in force, for a row that shows it as its value.
String standardDnsName(Translations translations, StandardDns choice) {
  final t = translations.settings.routing.dnsServer;

  return switch (choice) {
    StandardDns.automatic => t.automatic,
    StandardDns.provider => t.provider,
    StandardDns.custom => t.custom,
    StandardDns.cloudflare ||
    StandardDns.quad9 ||
    StandardDns.adguard ||
    StandardDns.google =>
      standardDnsPresets.firstWhere((preset) => preset.$1 == choice).$2,
  };
}

/// Whether Standard's DNS is Provider and a session takes no server of a
/// provider's, so Automatic's are asked; [why] stands at the end of Provider's
/// row where the app has words for the cause. Neither is told while an engine
/// still to be named could change the answer.
({bool leftOut, String? why}) watchProviderDns(WidgetRef ref) {
  final reach = ref.watch(currentReachProvider);
  final dns = ref.watch(reachPlanProvider(reach))?.dns;
  final preferences = ref.watch(preferencesProvider).value;
  final engine =
      reach?.engine ?? engineFor(preferences?.engineMode ?? EngineMode.auto);
  // The core drops DoT on xray, which the plan hands it all the same.
  bool dropped(String server) =>
      engine == VpnEngine.xray && server.startsWith('tls://');
  if (preferences?.standardDns != StandardDns.provider ||
      reach == null ||
      dns == null ||
      !dns.servers.every(dropped)) {
    return (leftOut: false, why: null);
  }

  // The provider of the session's servers answers for its own DNS; with none,
  // one whose DNS another choice of servers would bring in force.
  List<String> allowed(RuleGroupWithRules group) =>
      allowedResolvers(group, group.group.dnsServers);
  final groupsWithDns = [
    for (final view in ref.watch(routingControllerProvider).value!.groups)
      if (view.isProvider && dnsResolvers(view.group.dnsServers).isNotEmpty)
        view.source,
  ];
  final group =
      groupsWithDns.firstWhereOrNull(
        (group) => group.group.providerId == reach.scope.soleProviderId,
      ) ??
      groupsWithDns.firstWhereOrNull(
        (group) => reach.leavesOut(group) && allowed(group).isNotEmpty,
      ) ??
      groupsWithDns.firstOrNull;
  // The engine still to be named may read one of the provider's resolvers.
  if (engine == null &&
      group != null &&
      group.group.enabled &&
      !reach.leavesOut(group) &&
      allowed(group).any(
        (server) => VpnEngine.values.any(
          (candidate) => supportsResolver(candidate, server),
        ),
      )) {
    return (leftOut: false, why: null);
  }
  final t = ref.context.t;
  final why = t.settings.routing.dnsServer.outOfForce;
  return (
    leftOut: true,
    why: switch (group) {
      null || RuleGroupWithRules(group: RuleGroup(enabled: false)) => null,
      final group when allowed(group).isEmpty =>
        t.routingLink.refused.resolvers,
      final group when reach.leavesOut(group) =>
        reach.everyProviderAuto ? why.everyProviderAuto : why.chosenServers,
      final group when allowed(group).any(dropped) =>
        t.settings.routing.dns.dotNote,
      _ => null,
    },
  );
}

/// Standard's DNS (K19, NS6, NM6): the last section of Routing, one list of
/// choices. Only Custom opens the server field, which keeps what was typed
/// while another choice is picked.
class StandardDnsSection extends ConsumerStatefulWidget {
  const StandardDnsSection({required this.projection, super.key});

  final StandardProjection projection;

  @override
  ConsumerState<StandardDnsSection> createState() => _StandardDnsSectionState();
}

class _StandardDnsSectionState extends ConsumerState<StandardDnsSection> {
  late final TextEditingController _controller = TextEditingController(
    text: dnsServersText(widget.projection.customDnsServers),
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);
  bool _invalid = false;

  void _onFocusChange() {
    if (!_focus.hasFocus) _commit();
  }

  /// A resolver that does not read is not stored; the text stays for the user
  /// to fix.
  Future<void> _commit() async {
    final text = _controller.text;
    final reads = dnsServersRead(text);
    if (_invalid == reads) setState(() => _invalid = !reads);
    if (!reads) return;
    if (encodeDnsResolvers(text) == widget.projection.customDnsServers) return;

    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(standardRoutingEditorProvider)
        .setCustomDnsServers(widget.projection.defaultGroupId, text);
    report(result);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.settings.routing;
    final selected = ref.watch(
      preferencesProvider.select((value) => value.value?.standardDns),
    );
    final providerSet = widget.projection.providerSetsDns;
    final providerDns = watchProviderDns(ref);

    Future<void> choose(StandardDns choice) async {
      final report = repositoryFailureReporter(context);
      final result = await ref
          .read(settingsRepositoryProvider)
          .setStandardDns(choice);
      report(result);
    }

    return StandardSection(
      title: t.dnsServer.title,
      children: [
        GlitchSettingsGroup(
          children: [
            StandardChoiceRow(
              grouped: true,
              label: t.dnsServer.automatic,
              hint: providerDns.leftOut ? t.dnsServer.outOfForce.instead : null,
              selected: selected == StandardDns.automatic,
              onTap: () => choose(StandardDns.automatic),
            ),
            StandardChoiceRow(
              grouped: true,
              label: t.dnsServer.provider,
              selected: selected == StandardDns.provider,
              enabled: providerSet,
              hint:
                  providerSet ? providerDns.why : t.dnsServer.notSetByProvider,
              onTap: () => choose(StandardDns.provider),
            ),
            for (final (choice, name, address) in standardDnsPresets)
              StandardChoiceRow(
                grouped: true,
                label: name,
                hint: address,
                selected: selected == choice,
                onTap: () => choose(choice),
              ),
            StandardChoiceRow(
              grouped: true,
              label: t.dnsServer.custom,
              selected: selected == StandardDns.custom,
              onTap: () => choose(StandardDns.custom),
            ),
          ],
        ),
        if (selected == StandardDns.custom)
          _ServerField(
            controller: _controller,
            focusNode: _focus,
            invalid: _invalid,
          ),
      ],
    );
  }
}

/// The F2 field of Advanced's resolvers, one server a line: the formats line as
/// its message line, replaced by the error when a line does not read, and the
/// engine tag under it.
class _ServerField extends StatelessWidget {
  const _ServerField({
    required this.controller,
    required this.focusNode,
    required this.invalid,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final t = context.t.settings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        GlitchField(
          type: GlitchFieldType.config,
          controller: controller,
          focusNode: focusNode,
          minLines: 1,
          placeholder: t.dns.serverPlaceholder,
          tone: invalid ? GlitchFieldTone.error : GlitchFieldTone.none,
          message: invalid ? t.routing.invalid.dnsServer : t.dns.serverFormats,
        ),
        Text(
          t.routing.dns.dotNote,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      ],
    );
  }
}
