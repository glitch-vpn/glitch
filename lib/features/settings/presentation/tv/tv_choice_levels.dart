// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/connect_look_provider.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/theme/theme_variant.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/thumbnails/connect_look_thumbnail.dart';
import '../../../../core/ui/tv_choice_level.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/db/tables.dart';
import '../../../../data/vpn/engine_support.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/announcement_switches.dart';
import '../home_style_rows.dart' show connectLookName;
import '../notifications_section.dart';
import '../settings_controls.dart';
import 'tv_choice_host.dart';

/// The six languages by their own names; the language in force is the one the
/// app is drawn in.
class TvLanguageLevel extends ConsumerWidget {
  const TvLanguageLevel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = TvChoiceHost.of(context);
    final report = repositoryFailureReporter(context);
    final repository = ref.read(settingsRepositoryProvider);
    final current = TranslationProvider.of(context).locale;

    return TvChoiceLevel(
      above: context.t.settings.interfaceSection,
      title: context.t.settings.language.title,
      options: [
        for (final locale in localeOrder)
          TvChoiceOption(
            label: endonym(context.t, locale),
            selected: locale == current,
            onSelect: () async {
              if (locale != current) {
                report(await repository.setLocaleCode(locale.languageCode));
              }
              await host.close();
            },
          ),
      ],
    );
  }
}

/// The four themes, each led by its swatch; a pick applies at once.
class TvThemeLevel extends ConsumerWidget {
  const TvThemeLevel({required this.current, super.key});

  final ThemeVariant current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = TvChoiceHost.of(context);
    final tokens = context.tokens;

    return TvChoiceLevel(
      above: context.t.settings.interfaceSection,
      title: context.t.settings.theme.title,
      options: [
        for (final variant in ThemePicker.variants)
          TvChoiceOption(
            label: ThemePicker.name(context.t, variant),
            selected: variant == current,
            lead: DecoratedBox(
              decoration: BoxDecoration(
                color: ThemePicker.swatch(variant),
                borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
              ),
              child: const SizedBox.expand(),
            ),
            onSelect: () async {
              if (variant != current) {
                final report = repositoryFailureReporter(context);
                report(
                  await selectThemeVariant(
                    ref.read(settingsRepositoryProvider),
                    variant,
                  ),
                );
              }
              await host.close();
            },
          ),
      ],
    );
  }
}

/// TV120: the Connect looks in place, each led by its thumbnail; a pick
/// applies and returns to the row.
class TvConnectLookLevel extends ConsumerWidget {
  const TvConnectLookLevel({super.key});

  /// K43's TV tile: half the 56 plate, wider than the 24 lead column it
  /// centres in.
  static const _thumbnailSize = 28.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = context.tokens.metrics.scale;
    final host = TvChoiceHost.of(context);
    final report = repositoryFailureReporter(context);
    final repository = ref.read(settingsRepositoryProvider);
    final current = ref.watch(connectLookChoiceProvider);

    return TvChoiceLevel(
      above: context.t.settings.interfaceSection,
      title: context.t.settings.connectButton.title,
      options: [
        for (final look in ConnectLookChoice.values)
          TvChoiceOption(
            label: connectLookName(context.t, look),
            selected: look == current,
            lead: OverflowBox(
              maxWidth: _thumbnailSize * scale,
              maxHeight: _thumbnailSize * scale,
              child: SizedBox.square(
                dimension: _thumbnailSize * scale,
                child: FittedBox(child: ConnectLookThumbnail(look: look)),
              ),
            ),
            onSelect: () async {
              if (look != current) {
                report(await repository.setConnectLook(look));
              }
              await host.close();
            },
          ),
      ],
    );
  }
}

/// TV66: «From the server», then the names the engine setting offers.
class TvTlsFingerprintLevel extends ConsumerWidget {
  const TvTlsFingerprintLevel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = TvChoiceHost.of(context);
    final preferences = ref.watch(preferencesProvider).value;
    final repository = ref.read(settingsRepositoryProvider);
    final mode = preferences?.engineMode ?? EngineMode.auto;
    final current = tlsFingerprintInForce(mode, preferences?.tlsFingerprint);

    return TvChoiceLevel(
      above: context.t.settings.tab.connection,
      title: context.t.settings.tlsFingerprint.title,
      options: [
        for (final option in tlsFingerprintOptions(mode, context.t))
          TvChoiceOption(
            label: option.label,
            selected: option.value == current,
            onSelect: () async {
              if (option.value != current) {
                final report = repositoryFailureReporter(context);
                report(await repository.setTlsFingerprint(option.value));
              }
              await host.close();
            },
          ),
      ],
    );
  }
}

/// UM14's list on the television (TV132): All providers, with the D-pad on it,
/// over a switch for each provider. OK flips a switch and the level stays open;
/// with All providers off the providers' rows are skipped.
class TvAnnouncementsLevel extends ConsumerWidget {
  const TvAnnouncementsLevel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(announcementsSummaryProvider).allProviders;

    return TvChoiceLevel(
      above: context.t.notificationCentre.settings,
      title: context.t.settings.announcementsSection,
      options: [
        TvChoiceOption(
          label: context.t.serverSelection.auto.allProviders,
          selected: false,
          focused: true,
          switchedOn: all,
          setApart: true,
          onSelect: () => toggleAllAnnouncements(context, ref),
        ),
        for (final provider in ref.watch(announcementSwitchesProvider))
          TvChoiceOption(
            label: provider.providerName,
            selected: false,
            enabled: all,
            switchedOn: provider.enabled,
            onSelect: () => toggleAnnouncement(context, ref, provider),
          ),
      ],
    );
  }
}
