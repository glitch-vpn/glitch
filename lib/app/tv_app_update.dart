// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/layout/tv_layout.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/glitch_button.dart';
import '../core/ui/glitch_qr_code.dart';
import '../core/ui/own_route.dart';
import '../core/ui/tv_focus.dart';
import '../core/ui/tv_screen.dart';
import '../data/updates/app_update.dart';
import '../data/updates/release_manifest.dart';
import '../i18n/translations.g.dart';
import 'app_update_window.dart';
import 'self_update_flow.dart';

/// K47's window on the television (TV140, TV142): a screen of its own over
/// Home, as K45's disclosure stands. Back is Later, the mark of the window
/// stands in the lead column, and the D-pad starts on Update. Resolves true
/// when Update was chosen.
Future<bool> showTvAppUpdate(
  BuildContext context, {
  required ReleaseManifest release,
  required Widget content,
}) async {
  final update = await pushTvScreen<bool>(
    context,
    (_) => _TvAppUpdateScreen(release: release, content: content),
  );
  return update ?? false;
}

/// K47's self-update screen on Android TV (TV141, TV144, TV146, TV147).
Future<void> showTvSelfUpdate(
  BuildContext context, {
  required ReleaseManifest release,
  required String installedVersion,
  required SelfUpdateController controller,
}) => pushTvScreen<void>(
  context,
  (_) => TvSelfUpdateScreen(
    release: release,
    installedVersion: installedVersion,
    controller: controller,
  ),
);

/// Television self-update flow screen: handles the offer (TV141), first-time
/// allow-installs instructions with AOSP path (TV144), downloading with Cancel
/// focused (TV146), install hand-off, and Android refusal with release QR
/// (TV147).
class TvSelfUpdateScreen extends StatefulWidget {
  const TvSelfUpdateScreen({
    required this.release,
    required this.installedVersion,
    required this.controller,
    super.key,
  });

  final ReleaseManifest release;
  final String installedVersion;
  final SelfUpdateController controller;

  @override
  State<TvSelfUpdateScreen> createState() => _TvSelfUpdateScreenState();
}

class _TvSelfUpdateScreenState extends State<TvSelfUpdateScreen> {
  final _verb = FocusNode(debugLabel: 'tv update');
  final _cancel = FocusNode(debugLabel: 'tv update later');
  final _close = FocusNode(debugLabel: 'tv update close');
  late final AppLifecycleListener _lifecycle;
  SelfUpdateStep? _lastStep;

  @override
  void initState() {
    super.initState();
    _lastStep = widget.controller.state.step;
    widget.controller.addListener(_onStateChanged);
    _lifecycle = AppLifecycleListener(onResume: widget.controller.onAppResumed);
  }

  void _onStateChanged() {
    final step = widget.controller.state.step;
    if (step == _lastStep) return;
    _lastStep = step;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (step) {
        case SelfUpdateStep.downloading:
          _cancel.requestFocus();
        case SelfUpdateStep.refused:
          _close.requestFocus();
        case SelfUpdateStep.offer ||
            SelfUpdateStep.allow ||
            SelfUpdateStep.install ||
            SelfUpdateStep.network ||
            SelfUpdateStep.damaged:
          _verb.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.controller.removeListener(_onStateChanged);
    _verb.dispose();
    _cancel.dispose();
    _close.dispose();
    super.dispose();
  }

  KeyEventResult _walkWays(KeyEvent event, {required bool verbEnabled}) {
    switch (tvDirectionOf(event)) {
      case TvDirection.right:
        _cancel.requestFocus();
      case TvDirection.left:
        if (verbEnabled) _verb.requestFocus();
      case TvDirection.up || TvDirection.down || null:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _closeScreen() {
    widget.controller.cancel();
    closeOwnRoute(context);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final words = context.t.appUpdate;
    final reach = TvLayout.focusRoom * metrics.scale;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final state = widget.controller.state;

        if (state.step == SelfUpdateStep.allow) {
          return TvScreen(
            backLabel: context.t.navigation.home,
            title: words.allow.title,
            main: false,
            child: TvFocusRoom(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(reach),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: TvLayout.gutter * metrics.scale,
                  children: [
                    _TvLeadMark(
                      icon: tokens.icons.settings,
                      background: colors.surface2,
                      foreground: colors.fg,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: metrics.spacingMd,
                        children: [
                          Text(
                            words.tvAllow.line,
                            style: tokens.typography.title.copyWith(
                              color: colors.fg,
                            ),
                          ),
                          Text(
                            words.tvAllow.steps,
                            style: tokens.typography.body.copyWith(
                              color: colors.strongMuted,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: metrics.spacing2xs,
                            children: [
                              Text(
                                words.tvAllow.where,
                                style: tokens.typography.labelS.copyWith(
                                  color: colors.mutedFg,
                                ),
                              ),
                              Text(
                                words.tvAllow.path,
                                style: tokens.typography.codeS.copyWith(
                                  color: colors.strongMuted,
                                ),
                              ),
                            ],
                          ),
                          TvKeyRelay(
                            onKeyEvent:
                                (event) => _walkWays(event, verbEnabled: true),
                            child: Row(
                              spacing: metrics.spacingSm,
                              children: [
                                GlitchButton.secondary(
                                  label: words.openSettings,
                                  focusNode: _verb,
                                  autofocus: true,
                                  onPressed:
                                      widget.controller.openInstallSettings,
                                ),
                                GlitchButton.secondary(
                                  label: context.t.common.cancel,
                                  focusNode: _cancel,
                                  onPressed: _closeScreen,
                                ),
                              ],
                            ),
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

        final isRefused = state.step == SelfUpdateStep.refused;
        final isDownloading = state.step == SelfUpdateStep.downloading;
        final verbEnabled =
            !isDownloading &&
            !(state.step == SelfUpdateStep.install && state.installing);
        final (verbLabel, cancelLabel, onVerb) = switch (state.step) {
          SelfUpdateStep.offer => (
            words.update,
            words.later,
            widget.controller.start,
          ),
          SelfUpdateStep.downloading => (
            words.update,
            context.t.common.cancel,
            null,
          ),
          SelfUpdateStep.install => (
            words.install,
            words.later,
            state.installing ? null : widget.controller.installDownloaded,
          ),
          SelfUpdateStep.network || SelfUpdateStep.damaged => (
            words.tryAgain,
            words.later,
            widget.controller.start,
          ),
          SelfUpdateStep.refused ||
          SelfUpdateStep.allow => (words.update, words.later, null),
        };

        final security = widget.release.security;
        final releaseUrl = releasePageUrl(widget.release.version);

        return TvScreen(
          backLabel: context.t.navigation.home,
          title: words.title(version: widget.release.version),
          main: false,
          child: TvFocusRoom(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(reach),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TvLayout.gutter * metrics.scale,
                children: [
                  if (isRefused)
                    _TvReleaseQr(url: releaseUrl)
                  else
                    _TvLeadMark(
                      icon:
                          security
                              ? tokens.icons.shieldLock
                              : tokens.icons.download,
                      background:
                          security ? colors.accentBgYellow : colors.surface2,
                      foreground: security ? colors.warningMark : colors.fg,
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: metrics.spacingMd,
                      children: [
                        Consumer(
                          builder:
                              (context, ref, _) => AppUpdateContent(
                                installedVersion: widget.installedVersion,
                                security: security,
                                paragraphs: widget.release.paragraphsIn(
                                  LocaleSettings.currentLocale.languageCode,
                                ),
                                status: selfUpdateStatusWidget(
                                  context,
                                  ref,
                                  state,
                                ),
                              ),
                        ),
                        if (isRefused)
                          Row(
                            children: [
                              GlitchButton.secondary(
                                label: context.t.common.close,
                                focusNode: _close,
                                autofocus: true,
                                onPressed: _closeScreen,
                              ),
                            ],
                          )
                        else
                          TvKeyRelay(
                            onKeyEvent:
                                (event) =>
                                    _walkWays(event, verbEnabled: verbEnabled),
                            child: Row(
                              spacing: metrics.spacingSm,
                              children: [
                                GlitchButton.secondary(
                                  label: verbLabel,
                                  focusNode: _verb,
                                  autofocus: verbEnabled,
                                  onPressed: onVerb,
                                ),
                                GlitchButton.secondary(
                                  label: cancelLabel,
                                  focusNode: _cancel,
                                  autofocus: !verbEnabled,
                                  onPressed: _closeScreen,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TvReleaseQr extends StatelessWidget {
  const _TvReleaseQr({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final displayUrl = url.replaceFirst(RegExp(r'^https?://'), '');

    return SizedBox(
      width: TvLayout.leadWidth * metrics.scale,
      child: Column(
        spacing: metrics.spacingXs,
        children: [
          GlitchQrCode(data: url, side: GlitchQrCode.televisionSide),
          Text(
            context.t.common.scanWithPhone,
            textAlign: TextAlign.center,
            style: tokens.typography.bodyS.copyWith(color: colors.strongMuted),
          ),
          Text(
            displayUrl,
            textAlign: TextAlign.center,
            style: tokens.typography.codeS.copyWith(color: colors.mutedFg),
          ),
        ],
      ),
    );
  }
}

class _TvLeadMark extends StatelessWidget {
  const _TvLeadMark({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  /// The mark K44 and K45 use: a plate 56 holding a 32 glyph.
  static const _markSide = 56.0;
  static const _markGlyph = 32.0;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return SizedBox(
      width: TvLayout.leadWidth * metrics.scale,
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: _markSide * metrics.scale,
          height: _markSide * metrics.scale,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(metrics.roundControl),
          ),
          child: Icon(
            icon,
            size: _markGlyph * metrics.scale,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

class _TvAppUpdateScreen extends StatefulWidget {
  const _TvAppUpdateScreen({required this.release, required this.content});

  final ReleaseManifest release;
  final Widget content;

  @override
  State<_TvAppUpdateScreen> createState() => _TvAppUpdateScreenState();
}

class _TvAppUpdateScreenState extends State<_TvAppUpdateScreen> {
  final _update = FocusNode(debugLabel: 'tv update');
  final _later = FocusNode(debugLabel: 'tv update later');

  @override
  void dispose() {
    _update.dispose();
    _later.dispose();
    super.dispose();
  }

  /// → from Update goes to Later and ← back; at either end the key is taken, so
  /// it never reaches the screen's order, which walks ↑ and ↓.
  KeyEventResult _walkWays(KeyEvent event) {
    switch (tvDirectionOf(event)) {
      case TvDirection.right:
        _later.requestFocus();
      case TvDirection.left:
        _update.requestFocus();
      case TvDirection.up || TvDirection.down || null:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final words = context.t.appUpdate;
    final security = widget.release.security;
    final reach = TvLayout.focusRoom * metrics.scale;

    return TvScreen(
      backLabel: context.t.navigation.home,
      title: words.title(version: widget.release.version),
      main: false,
      child: TvFocusRoom(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(reach),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: TvLayout.gutter * metrics.scale,
            children: [
              _TvLeadMark(
                icon:
                    security ? tokens.icons.shieldLock : tokens.icons.download,
                background: security ? colors.accentBgYellow : colors.surface2,
                foreground: security ? colors.warningMark : colors.fg,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: metrics.spacingMd,
                  children: [
                    widget.content,
                    TvKeyRelay(
                      onKeyEvent: _walkWays,
                      child: Row(
                        spacing: metrics.spacingSm,
                        children: [
                          GlitchButton.secondary(
                            label: words.update,
                            focusNode: _update,
                            autofocus: true,
                            onPressed: () => closeOwnRoute(context, true),
                          ),
                          GlitchButton.secondary(
                            label: words.later,
                            focusNode: _later,
                            onPressed: () => closeOwnRoute(context, false),
                          ),
                        ],
                      ),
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
