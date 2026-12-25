// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_loader.dart';
import '../../../../core/ui/glitch_settings_group.dart' show GlitchRowTrail;
import '../../../../core/ui/glitch_toggle.dart';
import '../../../../core/ui/remote_controls.dart';
import '../../../../core/ui/store_failure_card.dart';
import '../../../../core/ui/tv_choice_level.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../core/ui/tv_typing_overlay.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/db/tables.dart';
import '../../../../data/repositories/repository_failure.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/standard_routing.dart';
import '../geo_file_wait_line.dart';
import '../routing_changes.dart';
import '../standard_dns_section.dart';
import '../standard_routing_rows.dart';
import 'tv_choice_host.dart';
import 'tv_split_tunneling_screen.dart';

/// K35's Routing in Standard, a plain list: the routing mode and the DNS server,
/// whose choices open in place, the ads preset, and Split tunneling, which opens
/// its own screen.
class TvRoutingSection extends ConsumerWidget {
  const TvRoutingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standard = ref.watch(standardRoutingProvider);

    return switch (standard) {
      AsyncValue(:final error?) => StoreFailureCard(error: error),
      AsyncValue(value: final projection?) => _Routing(projection: projection),
      _ => const Center(child: GlitchLoader()),
    };
  }
}

String _routingModeName(Translations t, CatchAll mode) {
  final labels = t.settings.routing.mode;
  return mode == CatchAll.directAll ? labels.direct : labels.proxy;
}

class _Routing extends ConsumerWidget {
  const _Routing({required this.projection});

  final StandardProjection projection;

  Future<void> _toggleAds(BuildContext context, WidgetRef ref) async {
    final report = RoutingWriteReporter(context, ref);
    final result = await ref
        .read(standardRoutingEditorProvider)
        .setAdsBlocked(projection, blocked: !projection.adsBlocked);
    report(result);
  }

  void _openSplitTunneling(BuildContext context, WidgetRef ref) =>
      pushTvSplitTunneling(
        context,
        ref,
        groupId: projection.defaultGroupId,
        mode: projection.mode,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final t = context.t.settings.routing;
    final preferences = ref.watch(preferencesProvider).value;
    final host = TvChoiceHost.of(context);
    final adsWait =
        projection.adsAwaitGeoFile
            ? watchGeoFileWait(ref, projection.adsRuleIds)
            : null;

    return TvList(
      children: [
        TvSettingsRow(
          icon: tokens.icons.routing,
          label: t.mode.title,
          value: _routingModeName(context.t, projection.mode),
          trail: GlitchRowTrail.link,
          focusNode: host.rowNode(TvSettingsChoice.routingMode),
          onSelect: () => host.open(TvSettingsChoice.routingMode),
        ),
        TvSettingsRow(
          icon: tokens.icons.blocked,
          label: t.adsPreset,
          detail: switch (adsWait) {
            final wait? => GeoFileWaitLine(wait: wait),
            null when projection.adsMissingInGeoFile => StandardStatusText(
              t.entryLeftOut.geoMissing,
            ),
            null => null,
          },
          control: GlitchRowToggle(value: projection.adsBlocked),
          onSelect: () => _toggleAds(context, ref),
        ),
        TvSettingsRow(
          icon: tokens.icons.selectApp,
          label: t.splitTunneling,
          value: t.appCount(n: projection.appCount),
          trail: GlitchRowTrail.link,
          onSelect: () => _openSplitTunneling(context, ref),
        ),
        TvSettingsRow(
          icon: tokens.icons.dns,
          label: t.dnsServer.title,
          value: standardDnsName(
            context.t,
            watchProviderDns(ref).leftOut
                ? StandardDns.automatic
                : preferences?.standardDns ?? StandardDns.automatic,
          ),
          trail: GlitchRowTrail.link,
          focusNode: host.rowNode(TvSettingsChoice.dnsServer),
          onSelect: () => host.open(TvSettingsChoice.dnsServer),
        ),
      ],
    );
  }
}

/// The routing mode in place (TV107): its two modes, the one in force marked. A
/// pick with the tunnel up returns to the row with K16's toast.
class TvRoutingModeLevel extends ConsumerWidget {
  const TvRoutingModeLevel({super.key});

  static const _modes = [CatchAll.proxyAll, CatchAll.directAll];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = TvChoiceHost.of(context);
    final current = ref.watch(standardRoutingProvider).value?.mode;
    final repository = ref.read(settingsRepositoryProvider);

    return TvChoiceLevel(
      above: context.t.settings.routing.title,
      title: context.t.settings.routing.mode.title,
      options: [
        for (final mode in _modes)
          TvChoiceOption(
            label: _routingModeName(context.t, mode),
            selected: mode == current,
            onSelect: () async {
              if (mode == current) return host.close();
              final report = RoutingWriteReporter(context, ref);
              final written = await repository.setCatchAll(mode);
              await host.close(report: () => report(written));
            },
          ),
      ],
    );
  }
}

/// K35's DNS server in place (TV39): the ready resolvers as choice rows, the
/// radio alone marking the one in force, and Custom last, whose own address is
/// typed in K34's overlay. A pick applies and returns to the row; Back returns
/// with nothing changed.
class TvDnsServerLevel extends ConsumerWidget {
  const TvDnsServerLevel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = TvChoiceHost.of(context);
    final t = context.t.settings.routing;
    final selected = ref.watch(
      preferencesProvider.select((value) => value.value?.standardDns),
    );
    final routing = ref.watch(standardRoutingProvider).value;
    final providerSet = routing?.providerSetsDns ?? false;
    final providerDns = watchProviderDns(ref);
    final customServers = dnsServersText(routing?.customDnsServers);
    final settings = ref.read(settingsRepositoryProvider);

    Future<void> choose(StandardDns choice) async {
      if (choice == selected) return host.close();
      final report = RoutingWriteReporter(context, ref);
      final written = await settings.setStandardDns(choice);
      await host.close(report: () => report(written));
    }

    // An address that reads is stored and chosen together; one that does not
    // keeps the overlay open, and an empty one clears the stored address, as
    // the phone's field does, leaving the choice as it was. What the write
    // answers is reported once the overlay is gone, and for a pick once the
    // level has closed on its row, so the toast never stands over either.
    Future<void> typeCustom() async {
      if (routing == null) return;
      final report = RoutingWriteReporter(context, ref);
      final editor = ref.read(standardRoutingEditorProvider);
      final failure = t.invalid.dnsServer;
      final writes = <Result<Object?, RepositoryFailure>>[];
      var chosen = false;
      await showTvTypingOverlay(
        context,
        label: t.dnsServer.title,
        initialText: customServers,
        placeholder: context.t.settings.dns.serverPlaceholder,
        message: context.t.settings.dns.serverFormats,
        multiline: customServers.contains('\n'),
        commit: (text) async {
          if (!dnsServersRead(text)) return RemoteTypingRefused(failure);
          final stored = await editor.setCustomDnsServers(
            routing.defaultGroupId,
            text,
          );
          writes.add(stored);
          if (stored is Ok && text.trim().isNotEmpty) {
            chosen = true;
            writes.add(await settings.setStandardDns(StandardDns.custom));
          }
          return const RemoteTypingWritten();
        },
      );
      if (writes.isEmpty) return;
      chosen
          ? await host.close(report: () => report.all(writes))
          : report.all(writes);
    }

    // The level opens on the choice in force; on a provider's DNS it does not
    // set, on the first.
    final opening =
        selected == StandardDns.provider && !providerSet
            ? StandardDns.automatic
            : selected;

    return TvChoiceLevel(
      above: context.t.settings.routing.title,
      title: t.dnsServer.title,
      options: [
        TvChoiceOption(
          label: t.dnsServer.automatic,
          hint: providerDns.leftOut ? t.dnsServer.outOfForce.instead : null,
          selected: selected == StandardDns.automatic,
          focused: opening == StandardDns.automatic,
          onSelect: () => choose(StandardDns.automatic),
        ),
        TvChoiceOption(
          label: t.dnsServer.provider,
          selected: selected == StandardDns.provider,
          focused: opening == StandardDns.provider,
          enabled: providerSet,
          hint: providerSet ? providerDns.why : t.dnsServer.notSetByProvider,
          onSelect: () => choose(StandardDns.provider),
        ),
        for (final (choice, name, address) in standardDnsPresets)
          TvChoiceOption(
            label: name,
            hint: address,
            selected: selected == choice,
            focused: opening == choice,
            onSelect: () => choose(choice),
          ),
        TvChoiceOption(
          label: t.dnsServer.custom,
          description: customServers.isEmpty ? null : customServers,
          selected: selected == StandardDns.custom,
          focused: opening == StandardDns.custom,
          onSelect: typeCustom,
        ),
      ],
    );
  }
}
