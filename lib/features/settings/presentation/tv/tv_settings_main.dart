// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/reduce_motion.dart';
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
import '../../../../data/vpn/engine_support.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/announcement_switches.dart';
import '../../application/tv_settings_section.dart';
import '../announcement_switches_section.dart';
import '../reduce_motion_row.dart';
import '../settings_controls.dart';
import 'tv_about_section.dart';
import 'tv_choice_list_screen.dart';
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
            TvSettingsSection.connection => _ConnectionSection(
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
class _InterfaceSection extends ConsumerStatefulWidget {
  const _InterfaceSection({required this.preferences});

  final AppPreferences preferences;

  @override
  ConsumerState<_InterfaceSection> createState() => _InterfaceSectionState();
}

class _InterfaceSectionState extends ConsumerState<_InterfaceSection> {
  /// The swatch the last key asked for, until its write has landed: a step
  /// counts from it, not from the preferences the write has not reached yet.
  int? _pendingIndex;

  /// The writes in the order the keys came, since a theme is two writes and
  /// two themes' writes would interleave.
  Future<void> _writes = Future.value();

  KeyEventResult _walkThemes(KeyEvent event) => tvStepThrough(
    event,
    current:
        _pendingIndex ??
        ThemePicker.variants.indexOf(widget.preferences.themeVariant),
    count: ThemePicker.variants.length,
    onStep: (next) {
      _pendingIndex = next;
      _writes = _writes
          .then((_) async {
            try {
              if (mounted) {
                await selectThemeVariant(
                  context,
                  ref,
                  ThemePicker.variants[next],
                );
              }
            } finally {
              if (_pendingIndex == next) _pendingIndex = null;
            }
          })
          .catchError((Object _) {});
    },
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings;
    final locale = TranslationProvider.of(context).locale;

    return GlitchSettingsGroup.unclipped(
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
            child: ThemePicker(selected: widget.preferences.themeVariant),
          ),
          onKeyEvent: _walkThemes,
        ),
        TvSettingsRow(
          icon: tokens.icons.reduceMotion,
          label: labels.reduceMotion.title,
          description: labels.reduceMotion.description,
          control: GlitchRowToggle(value: ref.watch(reduceMotionProvider)),
          onSelect: () async {
            final report = repositoryFailureReporter(context);
            report(
              await toggleReduceMotion(
                ref.read(settingsRepositoryProvider),
                inForce: ref.read(reduceMotionProvider),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ConnectionSection extends StatelessWidget {
  const _ConnectionSection({required this.preferences});

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;
    final value = tlsFingerprintInForce(
      preferences.engineMode,
      preferences.tlsFingerprint,
    );

    return GlitchSettingsGroup.unclipped(
      children: [
        TvSettingsRow(
          icon: tokens.icons.shieldLock,
          label: t.settings.tlsFingerprint.title,
          value: value ?? t.settings.tlsFingerprint.fromServer,
          trail: GlitchRowTrail.link,
          onSelect:
              () => pushTvScreen<void>(
                context,
                (_) => const TvTlsFingerprintScreen(),
              ),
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

    return GlitchSettingsGroup.unclipped(
      children: [
        for (final provider in providers)
          TvSettingsRow(
            key: ValueKey(provider.providerId),
            label: provider.providerName,
            control: GlitchRowToggle(value: provider.enabled),
            onSelect: () => toggleAnnouncement(context, ref, provider),
          ),
      ],
    );
  }
}
