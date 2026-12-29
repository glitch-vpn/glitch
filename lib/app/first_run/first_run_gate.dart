// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../core/l10n/failure_text.dart';
import '../../core/layout/shell_mode.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/cause_notice.dart';
import '../../core/ui/glitch_button.dart';
import '../../core/ui/glitch_container_route.dart';
import '../../core/ui/glitch_loader.dart';
import '../../core/ui/glitch_toast.dart';
import '../../core/ui/glyph_slot.dart';
import '../../data/data_providers.dart';
import '../../data/live_session.dart';
import '../../data/repositories/store_failure.dart';
import '../../data/vpn/windows_kill_switch.dart';
import '../../features/home/presentation/no_servers_notice.dart';
import '../../i18n/translations.g.dart';
import '../desktop_window.dart';
import '../shell/glitch_top_bar.dart';
import '../start_with_system.dart';
import 'first_run_import_launch.dart';
import 'first_run_stepper.dart';

/// How long a start keeps its window back for the stored settings, whose key can
/// take up to `databaseKeyReadTimeout` to unseal.
const firstPagePatience = Duration(seconds: 3);

/// Completes once [FirstRunGate] knows its page, or after [firstPagePatience],
/// when it draws that it is loading. Not the provider's `future`: that waits on
/// through the retries of a store that does not answer.
Future<void> firstPageKnown(ProviderContainer container) async {
  final known = Completer<void>();
  final settings = container.listen(preferencesProvider, (_, next) {
    if ((next.hasValue || next.hasError) && !known.isCompleted) {
      known.complete();
    }
  }, fireImmediately: true);
  await known.future.timeout(firstPagePatience, onTimeout: () {});
  settings.close();
}

/// A store that cannot be opened takes precedence over both the first run and
/// Home. A damaged one leaves a running session its Home, for Disconnect.
class FirstRunGate extends ConsumerWidget {
  const FirstRunGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(
    firstRunDoneProvider,
  )) {
    final done? => switch (ref.watch(
      configGroupsProvider.select((groups) => groups.error),
    )) {
      final StoreUnreadable failure when _replacesHome(ref, failure) =>
        _LockedStore(failure: failure, read: configGroupsProvider),
      _ => done ? child : const FirstRunStepper(),
    },
    null when ref.watch(preferencesProvider).hasError => switch (ref
        .watch(preferencesProvider)
        .error) {
      final StoreFailure failure
          when failure is StoreKeyUnavailable ||
              failure is StoreUnreadable && _replacesHome(ref, failure) =>
        _LockedStore(failure: failure, read: preferencesProvider),
      _ => child,
    },
    null
        when context.shellMode.isDesktopScope &&
            !context.shellMode.isTelevision =>
      const _OpeningWindow(child: Center(child: GlitchLoader())),
    null => ColoredBox(color: context.tokens.colors.bg),
  };

  static bool _replacesHome(WidgetRef ref, StoreUnreadable failure) =>
      failure.reset != null &&
      !ref.watch(
        connectionPhaseProvider.select((phase) => phase.carriesSession),
      );
}

class _OpeningWindow extends StatelessWidget {
  const _OpeningWindow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.tokens.colors.bg,
    child: Column(
      children: [
        if (context.shellMode.isDesktopScope && !context.shellMode.isTelevision)
          GlitchTopBar(
            mode: context.shellMode,
            hasRail: false,
            onDragWindow: startWindowDrag,
            onMinimize: minimizeWindow,
            onClose: closeWindow,
          ),
        Expanded(child: child),
      ],
    ),
  );
}

/// OM27–OM29 and OS5–OS7. The question belongs to the store that failed.
class _LockedStore extends ConsumerStatefulWidget {
  const _LockedStore({required this.failure, required this.read});

  final StoreFailure failure;

  /// The read that failed.
  final ProviderListenable<AsyncValue<Object?>> read;
  static const _lockSize = 32.0;
  static const _buttonWidth = 120.0;

  @override
  ConsumerState<_LockedStore> createState() => _LockedStoreState();
}

enum _Action { asking, deleting, reopening, retrying }

class _LockedStoreState extends ConsumerState<_LockedStore> {
  _Action? _action;

  Future<bool> Function()? get _reset => switch (widget.failure) {
    StoreKeyUnavailable(:final reset) || StoreUnreadable(:final reset) => reset,
    _ => null,
  };

  Future<void> _act({required bool delete}) async {
    if (_action != null) return;
    // The reset closes the store, so a new one is opened even when this page
    // is gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final reset = delete ? _reset : null;
    var deleted = false;
    if (reset != null) {
      final t = context.t;
      _action = _Action.asking;
      final confirmed = await showGlitchDialog(
        context,
        mode: context.shellMode,
        icon: context.tokens.icons.delete,
        title: t.storeFailure.confirm,
        body: t.storeFailure.loss,
        cancel: t.common.cancel,
        verb: t.storeFailure.deleteData,
      );
      _action = null;
      if (!mounted || !confirmed) return;
      setState(() => _action = _Action.deleting);
      deleted = await reset();
      if (deleted) {
        container.invalidate(retryHoldsProvider);
        container.invalidate(firstRunImportLaunchProvider);
      } else if (mounted) {
        GlitchToastMessenger.maybeOf(context)?.show(
          type: GlitchToastType.error,
          message: t.connectFailure.changeNotApplied,
        );
      }
    }
    if (mounted) {
      setState(() => _action = delete ? _Action.reopening : _Action.retrying);
    }
    container.invalidate(appDatabaseProvider);
    container.read(startWithSystemSyncProvider);
    if (deleted &&
        (container.read(connectionPhaseProvider).carriesSession ||
            container.read(windowsKillSwitchHoldsProvider))) {
      unawaited(container.read(settingsRepositoryProvider).markFirstRunDone());
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(widget.read, (_, next) {
      if ((next is AsyncError || next.retrying) &&
          (_action == _Action.reopening || _action == _Action.retrying)) {
        setState(() => _action = null);
      }
    });
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final mode = context.shellMode;
    final words = context.t.storeFailure;
    final retrying = _action == _Action.retrying;
    final deleting =
        _action == _Action.deleting || _action == _Action.reopening;
    final (:windowsPassword, :canReturn) = switch (widget.failure) {
      StoreKeyUnavailable(:final windowsPassword, :final canReturn) => (
        windowsPassword: windowsPassword,
        canReturn: windowsPassword || canReturn,
      ),
      _ => (windowsPassword: false, canReturn: true),
    };
    final both = canReturn && _reset != null;
    final onlyReset = !both && _reset != null;
    void primary() => _act(delete: onlyReset);
    final width =
        mode.isWide ? NoServersNotice.wideWidth : NoServersNotice.phoneWidth;
    return Scaffold(
      backgroundColor: tokens.colors.bg,
      body: SafeArea(
        child: _OpeningWindow(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(metrics.spacingMd),
              child: SizedBox(
                width: width * metrics.scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlyphSlot(
                      icon: tokens.icons.lock,
                      size: _LockedStore._lockSize,
                      color: tokens.colors.mutedFg,
                    ),
                    SizedBox(height: metrics.spacingMd),
                    CauseTitle(
                      widget.failure.localized(context.t),
                      centred: true,
                    ),
                    if (windowsPassword) ...[
                      SizedBox(height: metrics.spacingSm),
                      Text(
                        words.windowsPassword,
                        textAlign: TextAlign.center,
                        style: tokens.typography.body.copyWith(
                          color: tokens.colors.strongMuted,
                        ),
                      ),
                    ],
                    SizedBox(height: metrics.spacingLg),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: metrics.spacingSm,
                      runSpacing: metrics.spacingSm,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: _LockedStore._buttonWidth * metrics.scale,
                          ),
                          child: GlitchButton.primary(
                            label: onlyReset ? words.startOver : words.retry,
                            block: !mode.isWide,
                            autofocus: mode.isDesktopScope,
                            loading: onlyReset ? deleting : retrying,
                            onPressed: deleting && both ? null : primary,
                          ),
                        ),
                        if (both)
                          GlitchButton.secondary(
                            label: words.startOver,
                            loading: deleting,
                            onPressed:
                                retrying ? null : () => _act(delete: true),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
