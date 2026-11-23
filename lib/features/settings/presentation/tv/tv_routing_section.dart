// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/result.dart';
import '../../../../core/ui/glitch_container_route.dart';
import '../../../../core/ui/glitch_loader.dart';
import '../../../../core/ui/glitch_section.dart';
import '../../../../core/ui/glitch_segmented.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/glitch_toggle.dart';
import '../../../../core/ui/remote_controls.dart';
import '../../../../core/ui/store_failure_card.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_typing_overlay.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/db/tables.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/standard_routing.dart';
import '../routing_changes.dart';
import '../split_tunneling_panel.dart';
import '../standard_dns_section.dart';
import '../standard_routing_rows.dart';

/// K35's Routing in Standard: the routing mode, whose segments ← and → walk,
/// the ads preset, Split tunneling and the DNS server, which opens its own
/// screen with the ready resolvers.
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

class _Routing extends ConsumerWidget {
  const _Routing({required this.projection});

  final StandardProjection projection;

  static const _modes = [CatchAll.proxyAll, CatchAll.directAll];

  /// K35's segment of the routing mode, in the page's pixels.
  static const _segmentWidth = 112.0;

  KeyEventResult _walkModes(
    BuildContext context,
    WidgetRef ref,
    KeyEvent event,
  ) => tvStepThrough(
    event,
    current: _modes.indexOf(projection.mode),
    count: _modes.length,
    onStep: (next) => _setMode(context, ref, _modes[next]),
  );

  Future<void> _setMode(
    BuildContext context,
    WidgetRef ref,
    CatchAll mode,
  ) async {
    final result = await ref.read(settingsRepositoryProvider).setCatchAll(mode);
    if (context.mounted) reportRoutingWrite(context, ref, result);
  }

  Future<void> _toggleAds(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(standardRoutingEditorProvider)
        .setAdsBlocked(projection, blocked: !projection.adsBlocked);
    if (context.mounted) reportRoutingWrite(context, ref, result);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final t = context.t.settings.routing;
    final preferences = ref.watch(preferencesProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TvLayout.bandGap * tokens.metrics.scale,
      children: [
        GlitchSettingsGroup.unclipped(
          children: [
            TvSettingsRow(
              icon: tokens.icons.routing,
              label: t.mode.title,
              control: IgnorePointer(
                child: GlitchSegmented<CatchAll>(
                  options: [
                    GlitchSegment(
                      value: CatchAll.proxyAll,
                      label: t.mode.proxy,
                    ),
                    GlitchSegment(
                      value: CatchAll.directAll,
                      label: t.mode.direct,
                    ),
                  ],
                  selected: projection.mode,
                  onSelected: (_) {},
                  itemWidth: _segmentWidth,
                  height: tokens.metrics.control / tokens.metrics.scale,
                ),
              ),
              onKeyEvent: (event) => _walkModes(context, ref, event),
            ),
          ],
        ),
        GlitchSection(
          title: t.list.block,
          children: [
            GlitchSettingsGroup.unclipped(
              children: [
                TvSettingsRow(
                  icon: tokens.icons.blocked,
                  label: t.adsPreset,
                  control: GlitchRowToggle(value: projection.adsBlocked),
                  onSelect: () => _toggleAds(context, ref),
                ),
              ],
            ),
          ],
        ),
        GlitchSettingsGroup.unclipped(
          children: [
            TvSettingsRow(
              icon: tokens.icons.selectApp,
              label: t.splitTunneling,
              value: t.appCount(n: projection.appCount),
              trail: GlitchRowTrail.link,
              onSelect:
                  () => showSplitTunneling(context, projection.defaultGroupId),
            ),
            TvSettingsRow(
              icon: tokens.icons.dns,
              label: t.dnsServer.title,
              value: standardDnsName(
                context.t,
                preferences?.standardDns ?? StandardDns.automatic,
              ),
              trail: GlitchRowTrail.link,
              onSelect:
                  () => pushTvScreen<void>(
                    context,
                    (_) => const TvDnsServerScreen(),
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

/// K35's DNS server (TV39): the ready resolvers as choice rows in one block,
/// the radio alone marking the one in force, and Custom last, whose own address
/// is typed in K34's overlay. OK applies the choice and returns to the row; Back
/// returns with nothing changed.
class TvDnsServerScreen extends ConsumerWidget {
  const TvDnsServerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.routing;
    final selected = ref.watch(
      preferencesProvider.select((value) => value.value?.standardDns),
    );
    final routing = ref.watch(standardRoutingProvider).value;
    final providerSet = routing?.providerSetsDns ?? false;
    final customServers = dnsServersText(routing?.customDnsServers);

    Future<void> choose(StandardDns choice) async {
      final result = await ref
          .read(settingsRepositoryProvider)
          .setStandardDns(choice);
      if (!context.mounted) return;
      reportRoutingWrite(context, ref, result);
      closeGlitchPanel(context);
    }

    // An address that reads is stored and chosen together; one that does not
    // keeps the overlay open, and an empty one acts as Cancel.
    Future<void> typeCustom() async {
      if (routing == null) return;
      final settings = ref.read(settingsRepositoryProvider);
      final editor = ref.read(standardRoutingEditorProvider);
      final failure = t.invalid.dnsServer;
      var applied = false;
      await showTvTypingOverlay(
        context,
        label: t.dnsServer.title,
        initialText: customServers,
        placeholder: context.t.settings.dns.serverPlaceholder,
        message: context.t.settings.dns.serverFormats,
        multiline: customServers.contains('\n'),
        commit: (text) async {
          if (text.trim().isEmpty) return const RemoteTypingLeftAlone();
          if (!dnsServersRead(text)) return RemoteTypingRefused(failure);
          final stored = await editor.setCustomDnsServers(
            routing.defaultGroupId,
            text,
          );
          if (stored is Ok) {
            applied = true;
            final chosen = await settings.setStandardDns(StandardDns.custom);
            if (context.mounted) reportRoutingWrite(context, ref, chosen);
          } else if (context.mounted) {
            reportRoutingWrite(context, ref, stored);
          }
          return const RemoteTypingWritten();
        },
      );
      if (applied && context.mounted) closeGlitchPanel(context);
    }

    final scale = context.tokens.metrics.scale;
    // The screen opens on the choice in force; on a provider's DNS it does not
    // set, on the first.
    final focused =
        selected == StandardDns.provider && !providerSet
            ? StandardDns.automatic
            : selected;

    return TvScreen(
      backLabel: context.t.navigation.settings,
      title: t.dnsServer.title,
      child: TvFocusRoom(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(TvLayout.focusRoom * scale),
          child: GlitchSettingsGroup.unclipped(
            children: [
              _ChoiceRow(
                label: t.dnsServer.automatic,
                selected: selected == StandardDns.automatic,
                autofocus: focused == StandardDns.automatic,
                onSelect: () => choose(StandardDns.automatic),
              ),
              _ChoiceRow(
                label: t.dnsServer.provider,
                selected: selected == StandardDns.provider,
                autofocus: focused == StandardDns.provider,
                enabled: providerSet,
                hint: providerSet ? null : t.dnsServer.notSetByProvider,
                onSelect: () => choose(StandardDns.provider),
              ),
              for (final (choice, name, address) in standardDnsPresets)
                _ChoiceRow(
                  label: name,
                  hint: address,
                  selected: selected == choice,
                  autofocus: focused == choice,
                  onSelect: () => choose(choice),
                ),
              _ChoiceRow(
                label: t.dnsServer.custom,
                description: customServers.isEmpty ? null : customServers,
                selected: selected == StandardDns.custom,
                autofocus: focused == StandardDns.custom,
                onSelect: () => unawaited(typeCustom()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onSelect,
    this.hint,
    this.description,
    this.enabled = true,
    this.autofocus = false,
  });

  final String label;
  final bool selected;
  final String? hint;
  final String? description;
  final bool enabled;
  final bool autofocus;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final radius = context.tokens.metrics.roundCard;

    return TvFocusBox(
      label: label,
      radius: radius,
      enabled: enabled,
      autofocus: autofocus,
      onSelect: onSelect,
      builder:
          (context, focused) => ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: StandardChoiceRow(
              grouped: true,
              lifted: focused,
              label: label,
              hint: hint,
              description: description,
              address: description != null,
              enabled: enabled,
              selected: selected,
              onTap: onSelect,
            ),
          ),
    );
  }
}
