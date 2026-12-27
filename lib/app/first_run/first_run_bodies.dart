// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/provider_name.dart';
import '../../core/layout/shell_mode.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_button.dart';
import '../../core/ui/glitch_settings_group.dart';
import '../../core/ui/glyph_slot.dart';
import '../../core/ui/permission_screen.dart';
import '../../core/ui/thumbnails/home_style_thumbnail.dart';
import '../../core/ui/thumbnails/thumbnail_tile.dart';
import '../../data/data_providers.dart';
import '../../data/db/app_database.dart';
import '../../data/db/tables.dart';
import '../../data/live_session.dart';
import '../../features/home/application/qr_scanner.dart';
import '../../features/home/presentation/add_config_panel.dart';
import '../../features/home/presentation/home_connect.dart';
import '../../features/home/presentation/no_servers_notice.dart';
import '../../features/home/presentation/server_actions.dart';
import '../../features/settings/presentation/asked_choice.dart';
import '../../features/settings/presentation/home_style_rows.dart';
import '../../core/ui/standard_choice_row.dart';
import '../../i18n/translations.g.dart';
import '../home_style.dart';
import '../qr_scanner_panel.dart';
import 'first_run_step.dart';

double _thumbnailMagnification(ShellMode mode) =>
    mode.isDesktopScope ? 1.75 : 2;

/// One step's content (K44): the picture over the first step or the mark over
/// the last, the head, and the body.
class FirstRunStepContent extends StatelessWidget {
  const FirstRunStepContent({
    required this.step,
    required this.advanced,
    required this.onAdvancedChosen,
    this.mascotWidth = 0,
    super.key,
  });

  final FirstRunStep step;

  /// Settings mode's choice so far, which the stepper writes on leaving.
  final bool advanced;
  final ValueChanged<bool> onAdvancedChosen;

  /// The width of the mascot over Add servers, or 0 where the page is too
  /// narrow to hold it.
  final double mascotWidth;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final (title, line) = switch (step) {
      FirstRunStep.add => (
        t.onboarding.addServers.title,
        t.home.empty.description,
      ),
      FirstRunStep.look => (
        t.settings.homeStyle.title,
        t.onboarding.changeLater,
      ),
      FirstRunStep.mode => (t.onboarding.mode.title, t.onboarding.changeLater),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacingLg,
      children: [
        if (step == FirstRunStep.add && mascotWidth > 0)
          Center(
            child: HomeConnect(
              phase: ConnectionPhase.disconnected,
              dimmed: true,
              slotWidth: mascotWidth,
            ),
          ),
        if (step == FirstRunStep.mode) const _ModeMark(),
        _FirstRunHead(title: title, line: line),
        switch (step) {
          FirstRunStep.add => const _AddServersBody(),
          FirstRunStep.look => const _HomeLookBody(),
          FirstRunStep.mode => _SettingsModeBody(
            advanced: advanced,
            onChosen: onAdvancedChosen,
          ),
        },
      ],
    );
  }
}

/// A step's head, centred over the column: the title, and under it one line.
class _FirstRunHead extends StatelessWidget {
  const _FirstRunHead({required this.title, required this.line});

  static const _lineWidth = 320.0;

  final String title;
  final String? line;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: tokens.typography.display.copyWith(color: tokens.colors.fg),
        ),
        if (line case final text?)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: _lineWidth * tokens.metrics.scale,
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: tokens.typography.body.copyWith(
                color: tokens.colors.mutedFg,
              ),
            ),
          ),
      ],
    );
  }
}

/// The mark over Settings mode: the step's glyph on the permission screens'
/// plate.
class _ModeMark extends StatelessWidget {
  const _ModeMark();

  @override
  Widget build(BuildContext context) {
    return Center(child: PermissionMark(icon: context.tokens.icons.mode));
  }
}

/// Add servers: what was added stands above the ways in, in a block of its own
/// with the green check of a done thing; the ways stay for a second provider.
/// Both open what the top bar's «Add configuration» and «Scan QR code» open.
class _AddServersBody extends ConsumerWidget {
  const _AddServersBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final tokens = context.tokens;
    final groups = ref.watch(listedProvidersProvider) ?? const [];
    final hasCamera = context.shellMode.hasCamera;

    return Column(
      spacing: tokens.metrics.spacingSm,
      children: [
        if (groups.isNotEmpty)
          GlitchSettingsGroup(
            children: [
              for (final group in groups)
                if (group.servers.isEmpty &&
                    group.provider.kind == ProviderKind.subscription)
                  _emptySubscriptionRow(context, ref, group.provider)
                else
                  GlitchSettingsRow(
                    icon: tokens.icons.vpnLock,
                    label: providerDisplayName(t, group.provider),
                    value: t.serverSelection.serverCount(
                      n: group.servers.length,
                    ),
                    control: GlyphSlot(
                      icon: tokens.icons.check,
                      size: GlitchSettingsRow.iconSize,
                      color: tokens.colors.accentGreenFg,
                    ),
                  ),
            ],
          ),
        GlitchSettingsGroup(
          children: [
            GlitchSettingsRow(
              icon: tokens.icons.paste,
              label: t.onboarding.addServers.pasteLink,
              trail: GlitchRowTrail.link,
              onTap: () => showAddConfig(context, ref),
            ),
            if (hasCamera)
              GlitchSettingsRow(
                icon: tokens.icons.scanQr,
                label: t.scanner.title,
                description: t.onboarding.addServers.scanDescription,
                trail: GlitchRowTrail.link,
                onTap: () => showQrScanner(context, ref),
              ),
          ],
        ),
      ],
    );
  }
}

/// An added subscription that brought no servers (OM26, OS4): why, and Update.
/// Next goes on all the same, and Home says it again with every step it takes.
Widget _emptySubscriptionRow(
  BuildContext context,
  WidgetRef ref,
  ConfigProvider provider,
) {
  final t = context.t;
  final status = watchEmptySubscription(ref, provider.id);
  final words = status?.words(t);

  return GlitchSettingsRow(
    icon: context.tokens.icons.vpnLock,
    label: providerDisplayName(t, provider),
    value: status?.inCountPlace(t),
    description: words?.detail,
    control: switch (status) {
      null => null,
      EmptySubscriptionStatus(:final held?) => GlitchButton.secondary(
        label: held.button,
        loading: status.fetching,
        onPressed: () => pressHeldUpdate(context, ref, provider.id, held),
      ),
      _ => GlitchButton.secondary(
        label: t.serverSelection.update,
        icon: context.tokens.icons.refresh,
        loading: status.fetching,
        onPressed:
            () => unawaited(
              refreshProvider(
                context,
                ref,
                provider.id,
                toastsFetchFailure: false,
              ),
            ),
      ),
    },
  );
}

/// Home style: K43's thumbnails drawn larger in tiles that share the column,
/// each with a line telling what the picture does not. The choice is written
/// as it is made.
class _HomeLookBody extends ConsumerStatefulWidget {
  const _HomeLookBody();

  @override
  ConsumerState<_HomeLookBody> createState() => _HomeLookBodyState();
}

class _HomeLookBodyState extends ConsumerState<_HomeLookBody>
    with AskedChoice<HomeStyle, _HomeLookBody> {
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final mode = context.shellMode;
    final chosen = ref.watch(homeStyleProvider);
    shown(chosen);
    final repository = ref.read(settingsRepositoryProvider);
    final magnification = _thumbnailMagnification(mode);

    String caption(HomeStyle style) => switch (style) {
      HomeStyle.button => t.onboarding.homeStyle.captionButton,
      HomeStyle.list => t.onboarding.homeStyle.captionList,
      HomeStyle.table => t.onboarding.homeStyle.captionTable,
    };

    return ThumbnailTiles.filling(
      children: [
        for (final style in homeStylesFor(mode))
          ThumbnailTile.captioned(
            label: homeStyleName(t, style),
            caption: caption(style),
            selected: style == chosen,
            thumbnail:
                mode.isDesktopScope
                    ? HomeStyleThumbnail.window(
                      style: style,
                      magnification: magnification,
                    )
                    : HomeStyleThumbnail.phone(
                      style: style,
                      magnification: magnification,
                    ),
            onTap:
                () => ask(
                  style,
                  inForce: chosen,
                  write: () => repository.setHomeStyle(style),
                ),
          ),
      ],
    );
  }
}

/// Settings mode: K43's Advanced settings switch as two choices in one block.
/// The choice is held by the stepper and written when the first run ends, so
/// the desktop window does not grow in the middle of it.
class _SettingsModeBody extends StatelessWidget {
  const _SettingsModeBody({required this.advanced, required this.onChosen});

  final bool advanced;
  final ValueChanged<bool> onChosen;

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return GlitchSettingsGroup(
      children: [
        StandardChoiceRow(
          grouped: true,
          label: t.onboarding.mode.standard,
          description: t.onboarding.mode.standardDescription,
          selected: !advanced,
          onTap: () => onChosen(false),
        ),
        StandardChoiceRow(
          grouped: true,
          label: t.onboarding.mode.advanced,
          description: t.settings.advancedSettings.description,
          selected: advanced,
          onTap: () => onChosen(true),
        ),
      ],
    );
  }
}
