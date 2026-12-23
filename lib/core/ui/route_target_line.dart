// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/provider_name.dart';
import '../theme/glitch_tokens.dart';
import 'country_flag.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import '../../data/data_providers.dart';
import '../../data/db/tables.dart';
import '../../data/repositories/config_repository.dart';
import '../../data/repositories/route_target.dart';
import '../../data/repositories/route_target_names.dart';
import '../../data/server_display_name.dart';
import '../../data/sources/link_parser.dart';
import '../../i18n/translations.g.dart';

/// One server or group a route names, as a line writes it.
typedef TargetPart =
    ({String? countryCode, String text, bool isGroup, bool isMissing});

/// The parts of [target]: a server by its flag and live name, a provider's group
/// as `«<Provider> Auto»`, a chain's servers in order. A name a profile gave is
/// drawn as the server it stands for. What was deleted keeps the label it had,
/// without the flag a profile wrote in it, and is marked missing.
List<TargetPart> targetParts(
  Translations t,
  List<ProviderWithServers> providers,
  RouteTarget target, {
  LinkParseResult Function(String) parse = parseLink,
}) {
  ProviderWithServers? providerOf(int? id) =>
      providers.where((entry) => entry.provider.id == id).firstOrNull;

  TargetPart serverPart(int? id, String label) {
    for (final entry in providers) {
      final server = entry.servers.where((s) => s.id == id).firstOrNull;
      if (server != null) {
        return (
          countryCode: server.countryCode,
          text: serverDisplayName(server),
          isGroup: false,
          isMissing: false,
        );
      }
    }
    final unflagged = splitCountryFlag(label).name;
    return (
      countryCode: null,
      text: unflagged.isEmpty ? label : unflagged,
      isGroup: false,
      isMissing: true,
    );
  }

  final named = providerOf(target.providerId)?.servers ?? const [];
  final settled = withNamedServers(target, named, parse: parse);
  switch (settled.kind) {
    case RuleTargetKind.server:
      return [serverPart(settled.serverId, settled.name)];
    case RuleTargetKind.providerName:
      final sharing = serversNamed(settled.name, named, parse: parse);
      return [serverPart(sharing.firstOrNull?.id, settled.name)];
    case RuleTargetKind.group:
      final entry = providerOf(target.providerId);
      return [
        (
          countryCode: null,
          text: t.settings.routing.route.group(
            provider:
                entry == null
                    ? target.name
                    : providerDisplayName(t, entry.provider),
          ),
          isGroup: true,
          isMissing: entry == null,
        ),
      ];
    case RuleTargetKind.chain:
      return [
        for (final hop in settled.hops) serverPart(hop.serverId, hop.label),
      ];
  }
}

/// K16's `TargetLine`: the name of where a rule sends traffic, in `fg`, with its
/// glyph. A group is `vpn_lock` and `«<Provider> Auto»`; a chain is its servers one
/// per line, each after its number. A target that is gone is `danger-fg` with a
/// `warning` in the flag's place.
///
/// [dense] sets it in a table cell: the glyph in the flag's 16 slot, the parts 4
/// apart on one line, and a chain of three as its first and last servers with
/// «…» between.
class RouteTargetLine extends ConsumerWidget {
  const RouteTargetLine({required this.target, this.dense = false, super.key});

  final RouteTarget target;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final providers =
        ref.watch(configGroupsProvider).value ?? const <ProviderWithServers>[];
    final parts = targetParts(
      context.t,
      providers,
      target,
      parse: ref.watch(storedLinkCacheProvider).parse,
    );

    Widget line(TargetPart part, {int? number}) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacing2xs,
      children: [
        if (number != null)
          Text(
            '$number',
            style: tokens.typography.codeS.copyWith(color: colors.mutedFg),
          ),
        if (part.isMissing)
          GlyphSlot(
            icon: tokens.icons.warning,
            size: CountryFlag.rowGlyphSize,
            box: dense ? CountryFlag.rowWidth : null,
            color: colors.dangerFg,
          )
        else if (part.isGroup)
          GlyphSlot(
            icon: tokens.icons.vpnLock,
            size: CountryFlag.rowGlyphSize,
            box: dense ? CountryFlag.rowWidth : null,
            color: colors.fg,
          )
        else
          CountryFlag.row(countryCode: part.countryCode),
        Flexible(
          child: Text(
            part.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.codeS.copyWith(
              color: part.isMissing ? colors.dangerFg : colors.fg,
            ),
          ),
        ),
      ],
    );

    if (target.kind != RuleTargetKind.chain) return line(parts.single);
    if (dense) {
      final shown = [parts.first, if (parts.length > 2) null, parts.last];
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.metrics.spacing2xs,
        children: [
          for (final (index, part) in shown.indexed) ...[
            if (index > 0)
              GlyphSlot(
                icon: tokens.icons.chainNext,
                size: 12,
                color: colors.mutedFg,
              ),
            if (part == null)
              Text(
                '…',
                style: tokens.typography.codeS.copyWith(color: colors.mutedFg),
              )
            else
              Flexible(child: line(part)),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, part) in parts.indexed)
          line(part, number: index + 1),
      ],
    );
  }
}

/// The reason under a rule whose [target] is gone, from the strings the design
/// lists: a chain that lost a server reads differently from a server. Whether it
/// is gone is the caller's to know, since a name is looked up at the connect.
String missingTargetReason(Translations t, RouteTarget target) {
  final reasons = t.settings.routing.route.missing;
  return target.kind == RuleTargetKind.chain ? reasons.chain : reasons.server;
}

/// K16's target beside the «server» outcome: a select box across the rest of the
/// line holding the target, or «Choose a server» while there is none, ending in
/// a chevron. A tap opens the Route to choice.
class RouteTargetField extends StatelessWidget {
  const RouteTargetField({
    required this.target,
    required this.height,
    required this.onTap,
    this.isMissing = false,
    super.key,
  });

  final RouteTarget? target;
  final double height;
  final VoidCallback onTap;
  final bool isMissing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final current = target;

    return GlitchSurface(
      calm: colors.bg,
      hovered: colors.bg,
      pressed: colors.bg,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
            border: Border.all(
              color: isMissing ? colors.danger : colors.strongMuted,
              width: tokens.metrics.scale,
            ),
          ),
      child: SizedBox(
        height: height * tokens.metrics.scale,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
          child: Row(
            spacing: tokens.metrics.spacingXs,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child:
                      current == null
                          ? Text(
                            context.t.settings.routing.route.chooseServer,
                            style: tokens.typography.body.copyWith(
                              color: colors.mutedFg,
                            ),
                          )
                          : RouteTargetLine(target: current),
                ),
              ),
              GlyphSlot(
                icon: tokens.icons.expand,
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
