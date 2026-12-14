// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/provider_name.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/link_form.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart' show SavedServer;
import '../../../data/db/tables.dart' show ProviderKind;
import '../../../data/net/device_link/config_transfer.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/server_display_name.dart';
import '../../../i18n/translations.g.dart';
import '../application/send_to_tv_flow.dart';
import 'link_state_layout.dart';
import 'share_server.dart' show sharedLinkOf;

/// K38's Send to TV, the body of the step a level under the add stepper's
/// step 1: the address and code, then the configs to choose one from, then
/// what went. A [SendToTvFlow.presetChoice] stands at the top instead, through
/// the form and the TV it will go to, and nothing is listed to choose from.
class SendToTvBody extends ConsumerWidget {
  const SendToTvBody({required this.flow, super.key});

  final SendToTvFlow flow;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (flow.phase) {
    SendToTvPhase.form => _WithPresetChoice(
      flow: flow,
      child: LinkForm(
        controller: flow.form,
        onConnect: () => unawaited(flow.connect()),
        onScan: flow.offersScan ? flow.openScanner : null,
      ),
    ),
    SendToTvPhase.choose =>
      flow.presetChoice == null
          ? CustomScrollView(
            shrinkWrap: true,
            primary: false,
            slivers: [SendToTvChoiceSlivers(flow: flow)],
          )
          : _WithPresetChoice(flow: flow, child: LinkPeerLine.to(flow.peer)),
    SendToTvPhase.sent => SendToTvSent(flow: flow),
  };
}

/// [child] under the config the step was opened for, when it was opened for
/// one.
class _WithPresetChoice extends StatelessWidget {
  const _WithPresetChoice({required this.flow, required this.child});

  final SendToTvFlow flow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final preset = flow.presetChoice;
    if (preset == null) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacingLg,
      children: [_PresetConfig(flow: flow, preset: preset), child],
    );
  }
}

/// The config a step was opened for, as its choice row reads: the name over
/// the subscription's server count or the server's protocol, with no radio.
/// A config that has left the store since the step opened ends the choice.
class _PresetConfig extends ConsumerWidget {
  const _PresetConfig({required this.flow, required this.preset});

  final SendToTvFlow flow;
  final SendChoice preset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final stored = ref.watch(configGroupsProvider).value;
    final groups = stored ?? const <ProviderWithServers>[];
    // A store that has not answered yet holds nothing, which is not the config
    // having gone.
    if (stored != null) {
      final keys = sendChoiceKeys(stored);
      WidgetsBinding.instance.addPostFrameCallback((_) => flow.retain(keys));
    }

    final Widget? caption = switch (preset.key.kind) {
      SendChoiceKind.subscription => switch (_groupOf(groups, preset.key.id)) {
        final group? => _SubscriptionCaption(group: group),
        null => null,
      },
      SendChoiceKind.server => switch (_serverOf(groups, preset.key.id)) {
        final server? => _ServerCaption(server: server),
        null => null,
      },
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.metrics.spacing2xs,
      children: [
        Text(
          preset.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.rowTitle.copyWith(color: tokens.colors.fg),
        ),
        if (caption != null) caption,
      ],
    );
  }

  ProviderWithServers? _groupOf(
    List<ProviderWithServers> groups,
    int providerId,
  ) {
    for (final group in groups) {
      if (group.provider.id == providerId) return group;
    }
    return null;
  }

  SavedServer? _serverOf(List<ProviderWithServers> groups, int serverId) {
    for (final group in groups) {
      for (final server in group.servers) {
        if (server.id == serverId) return server;
      }
    }
    return null;
  }
}

class _SubscriptionCaption extends StatelessWidget {
  const _SubscriptionCaption({required this.group});

  final ProviderWithServers group;

  @override
  Widget build(BuildContext context) => ChoiceCaption(
    text: context.t.serverSelection.serverCount(n: group.servers.length),
  );
}

class _ServerCaption extends StatelessWidget {
  const _ServerCaption({required this.server});

  final SavedServer server;

  @override
  Widget build(BuildContext context) => ProtocolLine(
    protocol: server.protocol,
    rawLink: server.rawLink,
    transport: server.transport,
  );
}

/// K38's choice of what to send to the TV, as slivers so «My own servers»
/// builds only the rows in view.
class SendToTvChoiceSlivers extends ConsumerStatefulWidget {
  const SendToTvChoiceSlivers({required this.flow, super.key});

  final SendToTvFlow flow;

  @override
  ConsumerState<SendToTvChoiceSlivers> createState() =>
      _SendToTvChoiceSliversState();
}

class _SendToTvChoiceSliversState extends ConsumerState<SendToTvChoiceSlivers> {
  List<ProviderWithServers>? _groups;
  List<ProviderWithServers> _subscriptionGroups = const [];
  List<SavedServer> _ownServers = const [];
  Set<SendChoiceKey> _keys = const {};

  void _sync(List<ProviderWithServers> groups) {
    if (identical(_groups, groups)) return;
    final subscriptionGroups = <ProviderWithServers>[];
    final ownServers = <SavedServer>[];
    for (final group in groups) {
      switch (group.provider.kind) {
        case ProviderKind.subscription:
          subscriptionGroups.add(group);
        case ProviderKind.manual:
          ownServers.addAll(group.servers);
      }
    }
    _groups = groups;
    _subscriptionGroups = subscriptionGroups;
    _ownServers = ownServers;
    _keys = sendChoiceKeys(groups);
  }

  @override
  Widget build(BuildContext context) {
    final flow = widget.flow;
    final tokens = context.tokens;
    final translations = context.t;
    final groups =
        ref.watch(configGroupsProvider).value ?? const <ProviderWithServers>[];
    final subscriptions = ref.read(subscriptionRepositoryProvider);
    _sync(groups);
    final subscriptionGroups = _subscriptionGroups;
    final ownServers = _ownServers;
    WidgetsBinding.instance.addPostFrameCallback((_) => flow.retain(_keys));

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: LinkPeerLine.to(flow.peer)),
        if (subscriptionGroups.isNotEmpty)
          SliverPadding(
            padding: EdgeInsets.only(top: tokens.metrics.spacingLg),
            sliver: SliverToBoxAdapter(
              child: GlitchSection(
                title: translations.statusBar.subscriptions,
                spacing: tokens.metrics.spacingSm,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: tokens.metrics.listGap,
                    children: [
                      for (final group in subscriptionGroups)
                        _ChoiceOption(
                          choice: subscriptionSendChoice(
                            subscriptions,
                            group.provider.id,
                            providerDisplayName(translations, group.provider),
                          ),
                          flow: flow,
                          subtitle: _SubscriptionCaption(group: group),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        if (ownServers.isNotEmpty) ...[
          GlitchSectionTitleSliver(
            translations.serverSelection.myOwnServers,
            top: tokens.metrics.spacingLg,
          ),
          GlitchLazySliver(
            itemCount: ownServers.length,
            gap: tokens.metrics.listGap,
            itemExtent: tokens.metrics.listRowTall,
            itemKey: (index) => ValueKey(ownServers[index].id),
            itemBuilder: (context, index) {
              final server = ownServers[index];
              return _ChoiceOption(
                choice: serverSendChoice(server),
                flow: flow,
                subtitle: _ServerCaption(server: server),
              );
            },
          ),
        ],
        if (flow.tooLarge)
          SliverPadding(
            padding: EdgeInsets.only(top: tokens.metrics.spacingLg),
            sliver: SliverToBoxAdapter(
              child: Text(
                translations.deviceLink.tooLarge,
                style: tokens.typography.bodyS.copyWith(
                  color: tokens.colors.dangerFg,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A subscription as a config to send: its address, read from the store when
/// it goes.
SendChoice subscriptionSendChoice(
  SubscriptionRepository subscriptions,
  int providerId,
  String name,
) => SendChoice(
  key: (kind: SendChoiceKind.subscription, id: providerId),
  name: name,
  read: () => _readSubscriptionAddress(subscriptions, providerId),
);

/// A server's share link or its config file with a name for the receiving TV.
SendChoice serverSendChoice(SavedServer server) => SendChoice(
  key: (kind: SendChoiceKind.server, id: server.id),
  name: serverDisplayName(server),
  read:
      () async => Ok(
        writeConfigTransfer(sharedLinkOf(server), serverName: server.name),
      ),
);

Future<Result<String, RepositoryFailure>> _readSubscriptionAddress(
  SubscriptionRepository subscriptions,
  int providerId,
) async {
  try {
    return Ok(await subscriptions.subscriptionUrl(providerId));
  } on StoreFailure catch (failure) {
    return Err(StoreUnavailable(failure));
  }
}

/// One config as K16's choice row.
class _ChoiceOption extends StatelessWidget {
  const _ChoiceOption({
    required this.choice,
    required this.flow,
    required this.subtitle,
  });

  final SendChoice choice;
  final SendToTvFlow flow;
  final Widget subtitle;

  @override
  Widget build(BuildContext context) => RadioChoiceRow(
    name: choice.name,
    subtitle: subtitle,
    picked: flow.choice == choice,
    onPicked: () => flow.choose(choice),
  );
}

/// K38's sent state.
class SendToTvSent extends StatelessWidget {
  const SendToTvSent({required this.flow, super.key});

  final SendToTvFlow flow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final labels = context.t.deviceLink;
    final muted = tokens.typography.body.copyWith(color: colors.mutedFg);

    return LinkStateLayout.glyph(
      icon: tokens.icons.sent,
      color: colors.accentGreenFg,
      content: Column(
        spacing: metrics.spacing2xs,
        children: [
          Text(
            labels.sentTo(name: linkPeerName(context.t, flow.peer)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: tokens.typography.title.copyWith(color: colors.fg),
          ),
          Text(
            flow.sentName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
            textAlign: TextAlign.center,
          ),
          Text(labels.pressAddOnTv, style: muted, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// The step's one action: Connect, Send, then Done.
class SendToTvActions extends StatelessWidget {
  const SendToTvActions({required this.flow, required this.onDone, super.key});

  final SendToTvFlow flow;
  final VoidCallback onDone;

  /// The reporter is taken before the store is read: the toast outlives this
  /// button.
  Future<void> _send(BuildContext context) async {
    final report = repositoryFailureReporter(context);
    report(await flow.send());
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.deviceLink;

    return switch (flow.phase) {
      SendToTvPhase.form => LinkConnectButton(
        form: flow.form,
        onConnect: () => unawaited(flow.connect()),
      ),
      SendToTvPhase.choose => GlitchButton.secondary(
        label: labels.send,
        icon: tokens.icons.sendToTv,
        block: true,
        loading: flow.sending,
        onPressed: flow.canSend ? () => _send(context) : null,
      ),
      SendToTvPhase.sent => GlitchButton.secondary(
        label: context.t.addConfig.done,
        icon: tokens.icons.check,
        block: true,
        onPressed: onDone,
      ),
    };
  }
}

/// What Send to TV's step lists: each subscription, and each server of the
/// phone's own.
Set<SendChoiceKey> sendChoiceKeys(List<ProviderWithServers> groups) => {
  for (final group in groups)
    if (group.provider.kind == ProviderKind.subscription)
      (kind: SendChoiceKind.subscription, id: group.provider.id)
    else
      for (final server in group.servers)
        (kind: SendChoiceKind.server, id: server.id),
};
