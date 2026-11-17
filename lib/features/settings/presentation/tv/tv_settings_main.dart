// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/shell/tv_shell.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/glitch_toggle.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/announcement_switches.dart';
import '../../application/tv_settings_section.dart';
import '../settings_controls.dart';
import 'tv_about_section.dart';
import 'tv_language_screen.dart';
import 'tv_routing_section.dart';

/// K35's section in the main column, as the F19 blocks every other shell draws,
/// each row one stop for the D-pad. The order is by position, not by
/// geometry: ↑ and ↓ walk the rows, ← goes back to the section in the lead, and
/// ↑ from the first row goes to the navigation. A row whose control takes ← and
/// → keeps them.
class TvSettingsMain extends ConsumerStatefulWidget {
  const TvSettingsMain({
    required this.preferences,
    this.onCollectDiagnostics,
    super.key,
  });

  final AppPreferences preferences;

  /// Opens the diagnostics wizard; without it About has no Support row.
  final VoidCallback? onCollectDiagnostics;

  @override
  ConsumerState<TvSettingsMain> createState() => _TvSettingsMainState();
}

class _TvSettingsMainState extends ConsumerState<TvSettingsMain> {
  final _region = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
    debugLabel: 'tv settings main',
  );
  @override
  void dispose() {
    _region.dispose();
    super.dispose();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final direction = tvDirectionOf(event);
    if (direction == null) return KeyEventResult.ignored;
    final scope = TvPageScope.of(context);
    final rows = _region.traversalDescendants.toList();
    final index = rows.indexOf(FocusManager.instance.primaryFocus!);

    switch (direction) {
      case TvDirection.up when index > 0:
        rows[index - 1].requestFocus();
      case TvDirection.up:
        scope.focusNavigation();
      case TvDirection.down when index >= 0 && index < rows.length - 1:
        rows[index + 1].requestFocus();
      case TvDirection.left:
        scope.leadEntry.value?.requestFocus();
      case TvDirection.down || TvDirection.right:
        break;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    final sections = ref.watch(tvSettingsSectionsProvider);
    final shown = ref.watch(shownTvSettingsSectionProvider);
    final section = sections.contains(shown) ? shown : sections.first;

    final room = TvLayout.focusRoom * scale;

    return Focus(
      focusNode: _region,
      onKeyEvent: _onKeyEvent,
      child: TvFocusRoom(
        child: SingleChildScrollView(
          key: ValueKey(section),
          padding: EdgeInsets.all(room),
          child: switch (section) {
            TvSettingsSection.interface => _InterfaceSection(
              preferences: widget.preferences,
            ),
            TvSettingsSection.routing => const TvRoutingSection(),
            TvSettingsSection.announcements => const _AnnouncementsSection(),
            TvSettingsSection.about => TvAboutSection(
              onCollectDiagnostics: widget.onCollectDiagnostics,
            ),
          },
        ),
      ),
    );
  }
}

/// Language, which opens its own screen, and the theme, whose swatches ← and →
/// walk, each one applying as it is reached.
class _InterfaceSection extends ConsumerWidget {
  const _InterfaceSection({required this.preferences});

  final AppPreferences preferences;

  KeyEventResult _walkThemes(
    BuildContext context,
    WidgetRef ref,
    KeyEvent event,
  ) {
    final step = switch (tvDirectionOf(event)) {
      TvDirection.left => -1,
      TvDirection.right => 1,
      _ => 0,
    };
    if (step == 0) return KeyEventResult.ignored;
    const variants = ThemePicker.variants;
    final next = variants.indexOf(preferences.themeVariant) + step;
    // ← from the first swatch is not taken: it goes back to the sections.
    if (next < 0) return KeyEventResult.ignored;
    if (next < variants.length) {
      selectThemeVariant(context, ref, variants[next]);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings;
    final locale = TranslationProvider.of(context).locale;

    return TvSettingsGroup(
      children: [
        TvSettingsRow(
          icon: tokens.icons.language,
          label: labels.language.title,
          value: endonym(context.t, locale),
          trail: GlitchRowTrail.link,
          onSelect:
              () =>
                  pushTvScreen<void>(context, (_) => const TvLanguageScreen()),
        ),
        TvSettingsRow(
          icon: tokens.icons.themeDark,
          label: labels.theme.title,
          control: IgnorePointer(
            child: ThemePicker(selected: preferences.themeVariant),
          ),
          onKeyEvent: (event) => _walkThemes(context, ref, event),
        ),
      ],
    );
  }
}

/// K30's switches: a row for each provider with a subscription, OK toggling it.
class _AnnouncementsSection extends ConsumerWidget {
  const _AnnouncementsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(announcementSwitchesProvider);

    Future<void> toggle(AnnouncementSwitch provider) async {
      final report = repositoryFailureReporter(context);
      report(
        await ref
            .read(subscriptionRepositoryProvider)
            .setAnnounceEnabled(
              provider.providerId,
              enabled: !provider.enabled,
            ),
      );
    }

    return TvSettingsGroup(
      children: [
        for (final provider in providers)
          TvSettingsRow(
            key: ValueKey(provider.providerId),
            label: provider.providerName,
            control: GlitchRowToggle(value: provider.enabled),
            onSelect: () => toggle(provider),
          ),
      ],
    );
  }
}
