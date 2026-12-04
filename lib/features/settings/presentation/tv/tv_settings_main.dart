// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/connect_look_provider.dart';
import '../../../../app/reduce_motion.dart';
import '../../../../app/shell/tv_shell.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/result.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_settings_group.dart' show GlitchRowTrail;
import '../../../../core/ui/glitch_toggle.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/repositories/repository_failure.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../data/vpn/engine_support.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/announcement_switches.dart';
import '../../application/settings_section.dart';
import '../notifications_section.dart';
import '../home_style_rows.dart' show connectLookName;
import '../reduce_motion_row.dart';
import '../routing_changes.dart';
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

  Future<void> _closeChoice({
    Result<Object?, RepositoryFailure>? routingWrite,
  }) async {
    final choice = _open;
    if (choice == null) return;
    setState(() => _open = null);
    _bodyBack.value = null;
    final focused = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _rowNodes[choice]!.requestFocus();
      focused.complete();
    });
    await focused.future;
    if (routingWrite != null && mounted) {
      reportRoutingWrite(context, ref, routingWrite);
    }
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
    TvSettingsChoice.connectLook => const TvConnectLookLevel(),
    TvSettingsChoice.tlsFingerprint => const TvTlsFingerprintLevel(),
    TvSettingsChoice.routingMode => const TvRoutingModeLevel(),
    TvSettingsChoice.dnsServer => const TvDnsServerLevel(),
    TvSettingsChoice.announcements => const TvAnnouncementsLevel(),
  };

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    final section = ref.watch(shownSettingsSectionProvider);
    final room = TvLayout.focusRoom * scale;
    final choice = _open;

    return TvChoiceHost(
      controller: TvChoiceController(
        open: _openChoice,
        close: _closeChoice,
        rowNode: (choice) => _rowNodes[choice]!,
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
                      SettingsSection.interface => _InterfaceSection(
                        preferences: widget.preferences,
                      ),
                      SettingsSection.connection => _ConnectionSection(
                        preferences: widget.preferences,
                      ),
                      SettingsSection.routing => const TvRoutingSection(),
                      SettingsSection.notifications =>
                        const _NotificationsSection(),
                      SettingsSection.about => TvAboutSection(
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
          focusNode: host.rowNode(TvSettingsChoice.language),
          onSelect: () => host.open(TvSettingsChoice.language),
        ),
        TvSettingsRow(
          icon: tokens.icons.themeDark,
          label: labels.theme.title,
          value: ThemePicker.name(context.t, preferences.themeVariant),
          trail: GlitchRowTrail.link,
          focusNode: host.rowNode(TvSettingsChoice.theme),
          onSelect: () => host.open(TvSettingsChoice.theme),
        ),
        TvSettingsRow(
          icon: tokens.icons.power,
          label: labels.connectButton.title,
          value: connectLookName(
            context.t,
            ref.watch(connectLookChoiceProvider),
          ),
          trail: GlitchRowTrail.link,
          focusNode: host.rowNode(TvSettingsChoice.connectLook),
          onSelect: () => host.open(TvSettingsChoice.connectLook),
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
          focusNode: host.rowNode(TvSettingsChoice.tlsFingerprint),
          onSelect: () => host.open(TvSettingsChoice.tlsFingerprint),
        ),
      ],
    );
  }
}

/// K46's Notifications (TV131): the app's notices as switches, and
/// Announcements as a row whose value opens the providers' level.
class _NotificationsSection extends ConsumerWidget {
  const _NotificationsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final icons = context.tokens.icons;
    final host = TvChoiceHost.of(context);
    final preferences = ref.watch(preferencesProvider).value;
    final appUpdates = preferences?.appUpdateChecks ?? true;
    final ending = preferences?.endingNotices ?? true;
    final summary = ref.watch(announcementsSummaryProvider);

    Future<void> write(
      Future<Result<void, RepositoryFailure>> Function(SettingsRepository)
      change,
    ) async {
      final report = repositoryFailureReporter(context);
      report(await change(ref.read(settingsRepositoryProvider)));
    }

    return TvList(
      children: [
        TvSettingsRow(
          icon: icons.download,
          label: t.notification.channelUpdates,
          control: GlitchRowToggle(value: appUpdates),
          onSelect: () => write((r) => r.setAppUpdateChecks(!appUpdates)),
        ),
        TvSettingsRow(
          icon: icons.sessionTime,
          label: t.notification.channelEnding,
          control: GlitchRowToggle(value: ending),
          onSelect: () => write((r) => r.setEndingNotices(!ending)),
        ),
        if (summary.total > 0)
          TvSettingsRow(
            icon: icons.notifications,
            label: t.settings.announcementsSection,
            value: announcementsValue(t, summary),
            trail: GlitchRowTrail.link,
            focusNode: host.rowNode(TvSettingsChoice.announcements),
            onSelect: () => host.open(TvSettingsChoice.announcements),
          ),
      ],
    );
  }
}
