// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/provider_fact_text.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/theme/glitch_effects.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_radio.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/ui/subscription_tones.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/diagnostics_provider_choice.dart';
import 'check_addresses_section.dart';

/// Makes an element of the wizard a focus target for the television's D-pad: draws
/// what [builder] returns, told whether the remote is on it, and runs
/// [onSelect] on OK. [autofocus] asks for the focus when the screen opens.
typedef RemoteFocusTarget =
    Widget Function({
      required String label,
      required double radius,
      required VoidCallback? onSelect,
      required Widget Function(bool focused) builder,
      bool autofocus,
      FocusNode? focusNode,
    });

/// What a remote needs of a text field in a list: a stop the D-pad passes with
/// no keyboard, where OK starts typing. The stop is [stopNode], the section's,
/// so it can move the focus off a row it drops. [builder] draws the field on
/// [fieldNode], which takes the focus only while typing, and gets [endTyping]
/// for the field's Done. A row [startTyping] opens ready for text. [label] is
/// what a screen reader says, null while the field is empty.
typedef RemoteFieldTarget =
    Widget Function({
      required String? label,
      required FocusNode stopNode,
      required double radius,
      required Widget Function(FocusNode fieldNode, VoidCallback endTyping)
      builder,
      bool startTyping,
    });

/// K26, the body of the diagnostics wizard's first step: the providers as K10's
/// choice rows, then the collapsible check addresses. The panel that
/// hosts it draws the step bars above and [DiagnosticsRunFooter] below.
///
/// [now] is the moment the providers' facts are read against. [focusTarget] makes the
/// rows and the check addresses' head and buttons focus targets for a remote,
/// and [fieldTarget] its fields.
class DiagnosticsProviderStep extends ConsumerWidget {
  const DiagnosticsProviderStep({
    required this.now,
    this.focusTarget,
    this.fieldTarget,
    super.key,
  });

  final DateTime now;
  final RemoteFocusTarget? focusTarget;
  final RemoteFieldTarget? fieldTarget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingLg,
      children: [
        DiagnosticsProviderList(now: now, focusTarget: focusTarget),
        CheckAddressesSection(
          focusTarget: focusTarget,
          fieldTarget: fieldTarget,
        ),
      ],
    );
  }
}

/// One provider is picked, marked by its radio alone. My own servers is a
/// provider like the others; a provider with no servers has nothing to check
/// and is not listed.
class DiagnosticsProviderList extends ConsumerWidget {
  const DiagnosticsProviderList({
    required this.now,
    this.focusTarget,
    super.key,
  });

  final DateTime now;
  final RemoteFocusTarget? focusTarget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(configGroupsProvider);
    if (groups case AsyncValue(:final error?)) {
      return StoreFailureCard(error: error);
    }
    final providers = ref.watch(providersWithServersProvider);
    if (providers == null) return const Center(child: GlitchLoader());

    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final chosen = ref.watch(pickedDiagnosticsProviderProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.listGap,
      children: [
        for (final group in providers)
          _ProviderChoice(
            group: group,
            subscription: subscriptions[group.provider.id],
            now: now,
            focusTarget: focusTarget,
            picked: chosen == group.provider.id,
            onPicked:
                () => ref
                    .read(diagnosticsProviderChoiceProvider.notifier)
                    .choose(group.provider.id),
          ),
      ],
    );
  }
}

class _ProviderChoice extends StatelessWidget {
  const _ProviderChoice({
    required this.group,
    required this.subscription,
    required this.now,
    required this.focusTarget,
    required this.picked,
    required this.onPicked,
  });

  final ProviderWithServers group;
  final SubscriptionWithProvider? subscription;
  final DateTime now;
  final RemoteFocusTarget? focusTarget;
  final bool picked;
  final VoidCallback onPicked;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final name = providerDisplayName(translations, group.provider);
    final fact = providerFactText(
      translations,
      group: group,
      subscription: subscription,
      now: now,
    );

    Widget row({bool lifted = false}) => ChoiceRow(
      lifted: lifted,
      onTap: onPicked,
      children: [
        GlitchRadio(value: picked),
        ChoiceTwoLines(
          title: name,
          subtitle: ChoiceCaption(
            text: fact.text,
            color: deadlineToneColor(tokens.colors, fact.tone),
          ),
        ),
      ],
    );

    if (focusTarget case final focusTarget?) {
      // One node reads the name, the pick and the group, as on the phone: the
      // target's own node takes the label, so the pick is merged into it.
      return MergeSemantics(
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          checked: picked,
          child: focusTarget(
            label: name,
            radius: tokens.metrics.roundCard,
            autofocus: picked,
            onSelect: onPicked,
            builder: (focused) => row(lifted: focused),
          ),
        ),
      );
    }

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: picked,
      label: name,
      child: ExcludeSemantics(child: row()),
    );
  }
}

/// The step's footer: «Run», the one main action. Disabled until a provider is
/// picked and while the check list is empty. The button is inset by its
/// aberration's 3, so the shadow stays in the column.
class DiagnosticsRunFooter extends ConsumerWidget {
  const DiagnosticsRunFooter({
    required this.onRun,
    this.focusTarget,
    super.key,
  });

  final RemoteFocusTarget? focusTarget;

  /// The provider to run over, as the stored groups hold it now.
  final ValueChanged<ProviderWithServers> onRun;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final chosenId = ref.watch(pickedDiagnosticsProviderProvider);
    final chosen =
        [
          for (final group
              in ref.watch(providersWithServersProvider) ?? const [])
            if (group.provider.id == chosenId) group,
        ].firstOrNull;
    final hasAddresses =
        ref.watch(preferencesProvider).value?.checkAddresses.isNotEmpty ??
        false;

    final run = chosen != null && hasAddresses ? () => onRun(chosen) : null;
    Widget button() => GlitchButton.primary(
      label: context.t.diagnostics.run,
      icon: tokens.icons.connect,
      block: true,
      onPressed: run,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: GlitchEffects.buttonPrimaryReach * tokens.metrics.scale,
      ),
      child:
          focusTarget?.call(
            label: context.t.diagnostics.run,
            radius: tokens.metrics.roundControl,
            onSelect: run,
            builder: (focused) => button(),
          ) ??
          button(),
    );
  }
}
