// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/reduce_motion.dart';
import '../../../../app/shell/tv_shell.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_settings_group.dart' show GlitchRowTrail;
import '../../../../core/ui/glitch_toggle.dart';
import '../../../../core/ui/tv_focus.dart';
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
import 'tv_choice_level.dart';
import 'tv_choice_levels.dart';
import 'tv_routing_section.dart';

/// K35's section in the main column, a plain list (`TvList`), each row one stop
/// for the D-pad. The order is by position, not by geometry: ↑ and ↓ walk the
/// rows, ← goes back to the section in the lead, and ↑ from the first row goes
/// to the navigation. A row with › opens what it sets on OK and on →; a choice
/// opens in place of the list (`TvChoiceLevel`), where ← and Back return to the
/// row that opened it and ↑ from the first option goes nowhere.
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
  final _rowNodes = {
    for (final choice in TvSettingsChoice.values) choice: FocusNode(),
  };
  late ValueNotifier<VoidCallback?> _bodyBack;
  TvSettingsChoice? _open;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bodyBack = TvPageScope.of(context).bodyBack;
  }

  @override
  void dispose() {
    // Back is the page's again once the level that took it is gone.
    _bodyBack.value = null;
    _region.dispose();
    for (final node in _rowNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _openChoice(TvSettingsChoice choice) {
    setState(() => _open = choice);
    _bodyBack.value = () => unawaited(_closeChoice());
  }

  Future<void> _closeChoice() {
    final choice = _open;
    if (choice == null) return Future.value();
    setState(() => _open = null);
    _bodyBack.value = null;
    final focused = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _rowNodes[choice]!.requestFocus();
      focused.complete();
    });
    return focused.future;
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final direction = tvDirectionOf(event);
    if (direction == null) return KeyEventResult.ignored;
    final scope = TvPageScope.of(context);
    final rows = _region.traversalDescendants.toList();
    final index = rows.indexOf(FocusManager.instance.primaryFocus!);
    final inChoice = _open != null;

    switch (direction) {
      case TvDirection.up when index > 0:
        rows[index - 1].requestFocus();
      case TvDirection.up when !inChoice:
        scope.focusNavigation();
      case TvDirection.down when index >= 0 && index < rows.length - 1:
        rows[index + 1].requestFocus();
      case TvDirection.left when inChoice:
        unawaited(_closeChoice());
      case TvDirection.left:
        scope.leadEntry.value?.requestFocus();
      case TvDirection.up || TvDirection.down || TvDirection.right:
        break;
    }
    return KeyEventResult.handled;
  }

  Widget _level(TvSettingsChoice choice) => switch (choice) {
    TvSettingsChoice.language => const TvLanguageLevel(),
    TvSettingsChoice.theme => TvThemeLevel(
      current: widget.preferences.themeVariant,
    ),
    TvSettingsChoice.tlsFingerprint => const TvTlsFingerprintLevel(),
    TvSettingsChoice.routingMode => const TvRoutingModeLevel(),
    TvSettingsChoice.dnsServer => const TvDnsServerLevel(),
  };

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    final sections = ref.watch(tvSettingsSectionsProvider);
    final shown = ref.watch(shownTvSettingsSectionProvider);
    final section = sections.contains(shown) ? shown : sections.first;
    final room = TvLayout.focusRoom * scale;
    final choice = _open;

    return TvChoiceHost(
      controller: TvChoiceController(
        context: context,
        ref: ref,
        open: _openChoice,
        close: _closeChoice,
        rowNode: (choice, label) => _rowNodes[choice]!..debugLabel = label,
      ),
      child: Focus(
        focusNode: _region,
        onKeyEvent: _onKeyEvent,
        child:
            choice != null && choice.section == section
                ? _level(choice)
                : TvFocusRoom(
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
                      TvSettingsSection.announcements =>
                        const _AnnouncementsSection(),
                      TvSettingsSection.about => TvAboutSection(
                        onCollectDiagnostics: widget.onCollectDiagnostics,
                      ),
                    },
                  ),
                ),
      ),
    );
  }
}

/// Language and App theme, rows with their value whose choices open in place,
/// and Reduce motion's switch.
class _InterfaceSection extends ConsumerWidget {
  const _InterfaceSection({required this.preferences});

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings;
    final locale = TranslationProvider.of(context).locale;
    final host = TvChoiceHost.of(context);

    return TvList(
      children: [
        TvSettingsRow(
          icon: tokens.icons.language,
          label: labels.language.title,
          value: endonym(context.t, locale),
          trail: GlitchRowTrail.link,
          focusNode: host.rowNode(
            TvSettingsChoice.language,
            labels.language.title,
          ),
          onSelect: () => host.open(TvSettingsChoice.language),
        ),
        TvSettingsRow(
          icon: tokens.icons.themeDark,
          label: labels.theme.title,
          value: ThemePicker.name(context.t, preferences.themeVariant),
          trail: GlitchRowTrail.link,
          focusNode: host.rowNode(TvSettingsChoice.theme, labels.theme.title),
          onSelect: () => host.open(TvSettingsChoice.theme),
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
    final host = TvChoiceHost.of(context);
    final value = tlsFingerprintInForce(
      preferences.engineMode,
      preferences.tlsFingerprint,
    );

    return TvList(
      children: [
        TvSettingsRow(
          icon: tokens.icons.shieldLock,
          label: t.settings.tlsFingerprint.title,
          value: value ?? t.settings.tlsFingerprint.fromServer,
          trail: GlitchRowTrail.link,
          focusNode: host.rowNode(
            TvSettingsChoice.tlsFingerprint,
            t.settings.tlsFingerprint.title,
          ),
          onSelect: () => host.open(TvSettingsChoice.tlsFingerprint),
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

    return TvList(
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
