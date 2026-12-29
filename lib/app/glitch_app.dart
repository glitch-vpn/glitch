// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/notification_texts.dart';
import '../core/l10n/stored_locale.dart';
import '../core/layout/container_regions.dart';
import '../core/layout/shell_mode.dart';
import '../core/theme/glitch_theme.dart';
import '../core/ui/glitch_toast.dart';
import '../core/ui/overlay_back.dart';
import '../data/data_providers.dart';
import '../data/live_session.dart';
import '../data/exit_country_learning.dart';
import '../data/pending_removal_sweeper.dart';
import '../features/home/application/home_notifier.dart';
import '../i18n/translations.g.dart';
import 'connect_failure_notice.dart';
import 'background_refresh_host.dart';
import 'first_run/first_run_gate.dart';
import 'home_shell.dart';
import 'hotspot_lifecycle.dart';
import 'kill_switch_not_kept.dart';
import 'os_link_listener.dart';
import 'quick_actions.dart';
import 'route_observer.dart';
import 'refresh_lifecycle.dart';
import 'shell/tv_key_map.dart';
import 'system_bars.dart';
import 'update_route_reset_listener.dart';
import 'window_seen.dart';
import 'window_shell.dart';
import 'window_sizer.dart';

class GlitchApp extends ConsumerStatefulWidget {
  const GlitchApp({super.key});

  @override
  ConsumerState<GlitchApp> createState() => _GlitchAppState();
}

class _GlitchAppState extends ConsumerState<GlitchApp> {
  /// The last code handed to slang, so a rebuild does not re-apply it. A stored
  /// `null` means "follow the device", distinct from the sentinel that means
  /// "nothing applied yet".
  Object? _applied = _nothing;
  static const Object _nothing = Object();

  // The locale is applied off the preferences stream rather than watched into
  // the tree: the theme is a pure value MaterialApp takes, but the locale
  // reaches the tree only by driving slang, which rebuilds the
  // TranslationProvider itself. The tray reads the settings before there is a
  // tree, so the first answer may be there already.
  @override
  void initState() {
    super.initState();
    ref.listenManual(preferencesProvider, (_, next) {
      if (next.value case final preferences?) {
        _applyLocale(preferences.localeCode);
      }
    }, fireImmediately: true);
  }

  void _applyLocale(String? code) {
    if (!identical(_applied, _nothing) && _applied == code) return;
    _applied = code;
    unawaited(
      applyStoredLocale(code).then((_) {
        if (!mounted) return;
        _sendNotificationTexts();
      }),
    );
  }

  void _sendNotificationTexts() {
    if (!ref.read(connectionPhaseProvider).carriesSession) return;
    final proxy = ref.read(runningProxyProvider);
    if (proxy == null && !ref.read(connectedTunnelProvider)) return;
    unawaited(
      ref
          .read(vpnServiceProvider)
          .updateNotificationTexts(notificationTexts(t, proxy: proxy)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watched, not read: a read never rebuilds, so a store retry that replaces
    // the database would leave both running against the closed one.
    ref.watch(refreshLifecycleProvider);
    ref.watch(refreshAndPushHostProvider);
    ref.watch(pendingRemovalSweeperProvider);
    ref.watch(vpnStoredRecordsProvider);
    ref.watch(geoSourceSweeperProvider);
    ref.watch(exitCountryLearningProvider);
    ref.watch(hotspotLifecycleProvider);
    ref.watch(quickActionsProvider);
    ref.watch(connectFailureNoticeProvider);
    ref.watch(silentPoolProvider);

    ref.listen(connectionPhaseProvider, (_, _) => _sendNotificationTexts());
    ref.listen(connectedTunnelProvider, (_, _) => _sendNotificationTexts());
    ref.listen(runningProxyProvider, (_, _) => _sendNotificationTexts());

    // Above MaterialApp, not inside `home:`: a pushed route renders in the
    // Navigator's overlay, which does not inherit from the home widget.
    final device = ref.watch(drawnShellModeProvider);
    final themeVariant = ref.watch(themeVariantProvider);
    final interfaceScale = ref.watch(interfaceScaleProvider);
    final navigatorObserver = ref.watch(appRouteObserverProvider);
    final flutterLocale = TranslationProvider.of(context).flutterLocale;
    return WindowSeenTickers(
      child: WindowShell(
        device: device,
        builder:
            (context, shellMode) => ShellModeScope(
              mode: shellMode,
              child: ContainerRegions(
                child: WindowInFrontScope(
                  child: GlitchToastHost(
                    child: OverlayBackHost(
                      builder:
                          (context, onNavigationNotification) => MaterialApp(
                            onNavigationNotification: onNavigationNotification,
                            title: context.t.appName,
                            theme: glitchTheme(
                              themeVariant,
                              scale: shellMode.scaleFor(interfaceScale),
                              density: shellMode.density,
                            ),
                            locale: flutterLocale,
                            supportedLocales: AppLocaleUtils.supportedLocales,
                            localizationsDelegates:
                                GlobalMaterialLocalizations.delegates,
                            navigatorObservers: [navigatorObserver],
                            builder:
                                (context, navigator) => GlitchNavigationBar(
                                  child: GlitchToastLayer(
                                    child: TvKeyMap(
                                      enabled: shellMode.isTelevision,
                                      child: navigator!,
                                    ),
                                  ),
                                ),
                            home: const OsLinkListener(
                              child: UpdateRouteResetListener(
                                child: KillSwitchNotKeptListener(
                                  child: FirstRunGate(child: HomeShell()),
                                ),
                              ),
                            ),
                          ),
                    ),
                  ),
                ),
              ),
            ),
      ),
    );
  }
}
