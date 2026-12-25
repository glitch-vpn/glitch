// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../layout/shell_mode.dart';
import '../layout/tv_layout.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glitch_container_motion.dart';
import 'glitch_settings_group.dart';
import 'glitch_status_bar.dart';
import 'glyph_slot.dart';
import 'tv_focus.dart';
import 'tv_screen.dart';

/// K45's screen of its own for a permission asked where it is needed: the
/// mark, the title and the line centred, what the screen is about in [body],
/// what Android asks next, and the two ways at the bottom. Continue is the one
/// consent; Not now, and Back with it, leave without it.
///
/// The tablet keeps the phone's screen in a column of [tabletColumn], and the
/// television's is a screen of its own with the focus on Continue.
class PermissionScreen extends StatelessWidget {
  const PermissionScreen({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.systemNote,
    required this.continueLabel,
    required this.notNowLabel,
    required this.onContinue,
    required this.onNotNow,
    this.tvBackLabel,
    this.body,
    super.key,
  });

  /// The first run's column on the tablet (K44's `TABLET_FIRST_RUN_COLUMN`).
  static const tabletColumn = 480.0;

  final IconData icon;
  final String title;
  final String subtitle;

  /// What Android asks next.
  final String systemNote;
  final String continueLabel;
  final String notNowLabel;
  final VoidCallback onContinue;
  final VoidCallback onNotNow;

  /// The television's band's way back, where Back leads; Home when null.
  final String? tvBackLabel;

  /// What the screen is about, between the line and what comes next.
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    final mode = context.shellMode;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onNotNow();
      },
      child: switch (mode) {
        ShellMode.television => _TvPermission(screen: this),
        ShellMode.tablet ||
        ShellMode.desktopSimple ||
        ShellMode.desktopAdvanced => _ColumnPermission(screen: this),
        ShellMode.mobile => _PhonePermission(screen: this),
      },
    );
  }
}

/// The plate over a title, in the idle blue of Connect.
class PermissionMark extends StatelessWidget {
  const PermissionMark({required this.icon, super.key});

  static const _plate = 56.0;
  static const _glyph = 32.0;

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.accentBgBlue,
        borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
      ),
      child: SizedBox.square(
        dimension: _plate * scale,
        child: Center(
          child: GlyphSlot(
            icon: icon,
            size: _glyph,
            color: tokens.colors.accentBlueFg,
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.screen});

  final PermissionScreen screen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final body = screen.body;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingLg,
      children: [
        Column(
          spacing: metrics.spacingMd,
          children: [
            PermissionMark(icon: screen.icon),
            Column(
              spacing: metrics.spacingXs,
              children: [
                Text(
                  screen.title,
                  textAlign: TextAlign.center,
                  style: tokens.typography.display.copyWith(color: colors.fg),
                ),
                Text(
                  screen.subtitle,
                  textAlign: TextAlign.center,
                  style: tokens.typography.body.copyWith(color: colors.mutedFg),
                ),
              ],
            ),
          ],
        ),
        if (body != null) body,
        Text(
          screen.systemNote,
          textAlign: TextAlign.center,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.screen});

  final PermissionScreen screen;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.tokens.metrics.spacingXs,
    children: [
      GlitchButton.primary(
        label: screen.continueLabel,
        block: true,
        onPressed: screen.onContinue,
      ),
      GlitchButton.secondary(
        label: screen.notNowLabel,
        block: true,
        onPressed: screen.onNotNow,
      ),
    ],
  );
}

class _PhonePermission extends StatelessWidget {
  const _PhonePermission({required this.screen});

  final PermissionScreen screen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    return GlitchStatusBar(
      child: Material(
        color: tokens.colors.bg,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder:
                      (context, constraints) => SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: metrics.spacingMd,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Center(child: _Body(screen: screen)),
                        ),
                      ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  metrics.spacingMd,
                  metrics.spacingMd,
                  metrics.spacingMd,
                  metrics.spacingLg,
                ),
                child: _Actions(screen: screen),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColumnPermission extends StatelessWidget {
  const _ColumnPermission({required this.screen});

  final PermissionScreen screen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    return GlitchStatusBar(
      child: Material(
        color: tokens.colors.bg,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: SizedBox(
                width: PermissionScreen.tabletColumn * metrics.scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: metrics.spacingXl,
                  children: [_Body(screen: screen), _Actions(screen: screen)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// TV129: a screen whose band's way back is Not now. The line, the body and
/// what comes next stand in the main column, the two ways under them side by
/// side, and the focus starts on Continue.
class _TvPermission extends StatefulWidget {
  const _TvPermission({required this.screen});

  final PermissionScreen screen;

  @override
  State<_TvPermission> createState() => _TvPermissionState();
}

class _TvPermissionState extends State<_TvPermission> {
  final _continue = FocusNode(debugLabel: 'tv permission continue');
  final _notNow = FocusNode(debugLabel: 'tv permission not now');

  PermissionScreen get screen => widget.screen;

  @override
  void dispose() {
    _continue.dispose();
    _notNow.dispose();
    super.dispose();
  }

  /// → from Continue goes to Not now and ← back; at either end the key is
  /// taken, so it never reaches the screen's order, which walks ↑ and ↓.
  KeyEventResult _walkWays(KeyEvent event) {
    switch (tvDirectionOf(event)) {
      case TvDirection.right:
        _notNow.requestFocus();
      case TvDirection.left:
        _continue.requestFocus();
      case TvDirection.up || TvDirection.down:
        return KeyEventResult.ignored;
      case null:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final reach = TvLayout.focusRoom * metrics.scale;
    final body = screen.body;
    return TvScreen(
      backLabel: screen.tvBackLabel ?? context.t.navigation.home,
      title: screen.title,
      child: TvFocusRoom(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(reach),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.spacingLg,
            children: [
              Text(
                screen.subtitle,
                style: tokens.typography.title.copyWith(
                  color: tokens.colors.fg,
                ),
              ),
              if (body != null) body,
              Text(
                screen.systemNote,
                style: tokens.typography.body.copyWith(
                  color: tokens.colors.mutedFg,
                ),
              ),
              TvKeyRelay(
                onKeyEvent: _walkWays,
                child: Row(
                  spacing: metrics.spacingSm,
                  children: [
                    GlitchButton.primary(
                      label: screen.continueLabel,
                      focusNode: _continue,
                      autofocus: true,
                      onPressed: screen.onContinue,
                    ),
                    GlitchButton.secondary(
                      label: screen.notNowLabel,
                      focusNode: _notNow,
                      onPressed: screen.onNotNow,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens [builder]'s screen over the current one: it fades in as a first-run step does,
/// and a television opens it at once, where Back and the remote have no
/// gesture to follow. Resolves with what the screen popped.
Future<T?> pushPermissionScreen<T>(
  BuildContext context,
  WidgetBuilder builder,
) {
  if (context.shellMode.isTelevision) return pushTvScreen<T>(context, builder);
  final duration =
      MediaQuery.disableAnimationsOf(context)
          ? GlitchMotion.reducedDuration
          : GlitchContainerMotion.step;
  return Navigator.of(context).push<T>(
    PageRouteBuilder<T>(
      pageBuilder: (context, _, _) => builder(context),
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder:
          (context, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: GlitchMotion.stateCurve,
            ),
            child: child,
          ),
    ),
  );
}

/// Closes [context]'s screen with [answer], and never the page below it. Android's
/// dialog can come before the first frame of the way out, and the app's animations
/// stand while it does: the screen is then still whole and takes presses, and one
/// more would close Home.
void answerPermissionScreen(BuildContext context, bool answer) {
  if (ModalRoute.of(context)?.isCurrent ?? false) {
    Navigator.of(context).pop(answer);
  }
}

/// F19's rows for facts a reader takes in one by one: a glyph, a title and a
/// line each.
class PermissionFacts extends StatelessWidget {
  const PermissionFacts({required this.facts, super.key});

  final List<PermissionFact> facts;

  @override
  Widget build(BuildContext context) {
    return GlitchSettingsGroup(
      children: [
        for (final fact in facts)
          GlitchSettingsRow(
            icon: fact.icon,
            label: fact.title,
            description: fact.description,
          ),
      ],
    );
  }
}

class PermissionFact {
  const PermissionFact({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}
