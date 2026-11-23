// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/provider_name.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/result.dart';
import '../../../core/utils/isolated_name.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show ProviderKind;
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/server_display_name.dart';
import '../../../i18n/translations.g.dart';
import '../application/send_to_tv_flow.dart';
import 'share_server.dart' show sharedLinkOf;

/// K38's Send to TV, the body of the step a level under the add stepper's
/// step 1: the address and code, then the configs to choose one from, then
/// what went.
class SendToTvBody extends ConsumerWidget {
  const SendToTvBody({required this.flow, super.key});

  final SendToTvFlow flow;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (flow.phase) {
    SendToTvPhase.form => _LinkForm(flow: flow),
    SendToTvPhase.choose => _ConfigChoice(flow: flow),
    SendToTvPhase.sent => SendToTvSent(flow: flow),
  };
}

class _LinkForm extends StatelessWidget {
  const _LinkForm({required this.flow});

  final SendToTvFlow flow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.deviceLink;
    final failure = flow.failure;

    String? messageOn(SendToTvField field) =>
        failure == null || failure.field != field
            ? null
            : switch (failure) {
              WrongCodeFailure(:final triesLeft) => labels.wrongCode(
                n: triesLeft,
              ),
              ExpiredCodeFailure() => labels.codeExpiredHint,
              TvNotReachedFailure() => labels.tvNotReached,
            };
    final networkNote = switch (failure) {
      TvNotReachedFailure() => labels.sameNetwork,
      WrongCodeFailure() || ExpiredCodeFailure() || null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingMd,
      children: [
        Text(
          labels.codeSource,
          style: tokens.typography.body.copyWith(color: tokens.colors.mutedFg),
        ),
        _LabelledField(
          label: labels.address,
          controller: flow.address,
          message: messageOn(SendToTvField.address),
          enabled: !flow.connecting,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
        ),
        _LabelledField(
          label: labels.code,
          controller: flow.code,
          message: messageOn(SendToTvField.code),
          enabled: !flow.connecting,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => flow.connect(),
        ),
        if (networkNote != null)
          Text(
            networkNote,
            style: tokens.typography.body.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
      ],
    );
  }
}

class _LabelledField extends StatelessWidget {
  const _LabelledField({
    required this.label,
    required this.controller,
    required this.message,
    required this.enabled,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? message;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          label,
          style: tokens.typography.label.copyWith(color: tokens.colors.fg),
        ),
        GlitchField(
          type: GlitchFieldType.config,
          singleValue: true,
          minLines: 1,
          controller: controller,
          tone: message == null ? GlitchFieldTone.none : GlitchFieldTone.error,
          message: message,
          enabled: enabled,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
        ),
      ],
    );
  }
}

class _ConfigChoice extends ConsumerWidget {
  const _ConfigChoice({required this.flow});

  final SendToTvFlow flow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final groups =
        ref.watch(configGroupsProvider).value ?? const <ProviderWithServers>[];
    final subscriptions = ref.read(subscriptionRepositoryProvider);

    final subscriptionRows = <Widget>[];
    final ownRows = <Widget>[];
    for (final group in groups) {
      switch (group.provider.kind) {
        case ProviderKind.subscription:
          final name = providerDisplayName(translations, group.provider);
          subscriptionRows.add(
            _ChoiceOption(
              choice: SendChoice(
                key: (kind: SendChoiceKind.subscription, id: group.provider.id),
                name: name,
                read:
                    () => _readSubscriptionAddress(
                      subscriptions,
                      group.provider.id,
                    ),
              ),
              flow: flow,
              subtitle: ChoiceCaption(
                text: translations.serverSelection.serverCount(
                  n: group.servers.length,
                ),
              ),
            ),
          );
        case ProviderKind.manual:
          for (final server in group.servers) {
            ownRows.add(
              _ChoiceOption(
                choice: SendChoice(
                  key: (kind: SendChoiceKind.server, id: server.id),
                  name: serverDisplayName(server),
                  read: () async => Ok(sharedLinkOf(server)),
                ),
                flow: flow,
                subtitle: ProtocolLine(
                  protocol: server.protocol,
                  rawLink: server.rawLink,
                  transport: server.transport,
                ),
              ),
            );
          }
      }
    }

    final keys = <SendChoiceKey>{
      for (final group in groups)
        if (group.provider.kind == ProviderKind.subscription)
          (kind: SendChoiceKind.subscription, id: group.provider.id)
        else
          for (final server in group.servers)
            (kind: SendChoiceKind.server, id: server.id),
    };
    WidgetsBinding.instance.addPostFrameCallback((_) => flow.retain(keys));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        Text(
          translations.deviceLink.to(name: isolatedName(flow.peerName)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.body.copyWith(color: tokens.colors.mutedFg),
        ),
        if (subscriptionRows.isNotEmpty)
          GlitchSection(
            title: translations.statusBar.subscriptions,
            spacing: tokens.metrics.spacingSm,
            children: [_ChoiceList(rows: subscriptionRows)],
          ),
        if (ownRows.isNotEmpty)
          GlitchSection(
            title: translations.serverSelection.myOwnServers,
            spacing: tokens.metrics.spacingSm,
            children: [_ChoiceList(rows: ownRows)],
          ),
        if (flow.tooLarge)
          Text(
            translations.deviceLink.tooLarge,
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.dangerFg,
            ),
          ),
      ],
    );
  }
}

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

class _ChoiceList extends StatelessWidget {
  const _ChoiceList({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.tokens.metrics.listGap,
    children: rows,
  );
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

/// K38's sent state, centred in what is left of the body as K3's empty state
/// is.
class SendToTvSent extends StatelessWidget {
  const SendToTvSent({required this.flow, super.key});

  static const _glyphSize = 32.0;

  final SendToTvFlow flow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final labels = context.t.deviceLink;
    final muted = tokens.typography.body.copyWith(color: colors.mutedFg);

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: metrics.spacing2xl,
        horizontal: metrics.spacingMd,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingSm,
        children: [
          GlyphSlot(
            icon: tokens.icons.sent,
            size: _glyphSize,
            color: colors.accentGreenFg,
          ),
          Column(
            spacing: metrics.spacing2xs,
            children: [
              Text(
                labels.sentTo(name: isolatedName(flow.peerName)),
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
              Text(
                labels.pressAddOnTv,
                style: muted,
                textAlign: TextAlign.center,
              ),
            ],
          ),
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
      SendToTvPhase.form => GlitchButton.secondary(
        label: labels.connect,
        block: true,
        loading: flow.connecting,
        onPressed: flow.canConnect ? flow.connect : null,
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
