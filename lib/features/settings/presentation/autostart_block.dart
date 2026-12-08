// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_motion.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/autostart_permissions.dart';
import '../../../i18n/translations.g.dart';
import '../application/autostart_row_found.dart';
import 'autostart_needs.dart';
import 'setting_toggle_row.dart';

/// K51's block (GM1–GM3, GB1): Connect on launch, then Start automatically,
/// and, only while that is on, the permissions a system start needs.
class AutostartBlock extends ConsumerWidget {
  const AutostartBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider).value;
    if (preferences == null) return const SizedBox.shrink();

    final labels = context.t.settings;
    final icons = context.tokens.icons;
    final consent = ShownPermission.from(ref.watch(vpnConsentProvider));
    final battery = ShownPermission.from(ref.watch(batteryStateProvider));
    final notifications = ShownPermission.from(
      ref.watch(notificationPermissionProvider),
    );
    final xiaomi = ShownPermission.from(ref.watch(xiaomiAutostartProvider));
    final on = preferences.startWithSystem;

    return GlitchSettingsGroup(
      children: [
        SettingToggleRow(
          icon: icons.connectOnLaunch,
          label: labels.connectOnLaunch,
          value: preferences.connectOnLaunch,
          write:
              (repository) =>
                  repository.setConnectOnLaunch(!preferences.connectOnLaunch),
        ),
        _StartAutomaticallyRow(on: on),
        if (on && !consent.pending)
          _NeedRow(
            icon: icons.vpnLock,
            label: labels.autostart.vpnAccess.title,
            state: vpnAccessState(
              context.t,
              consent.failed ? null : consent.value,
            ),
            onGrant: () => ref.read(systemConsentsProvider).requestVpnConsent(),
          ),
        if (on && !battery.pending)
          _NeedRow(
            icon: icons.battery,
            label: labels.autostart.batteryUsage.title,
            state: batteryUsageState(
              context.t,
              battery.failed ? null : battery.value,
            ),
            onGrant:
                () =>
                    ref
                        .read(systemConsentsProvider)
                        .requestBatteryUnrestricted(),
          ),
        if (on && !notifications.pending)
          _NeedRow(
            icon: icons.notifications,
            label: labels.autostart.notifications,
            state: notificationsState(
              context.t,
              notifications.failed ? null : notifications.value,
            ),
            onGrant:
                () =>
                    ref.read(systemConsentsProvider).openNotificationSettings(),
          ),
        if (on && !xiaomi.pending && (xiaomi.failed || xiaomi.value != null))
          _NeedRow(
            icon: icons.xiaomiAutostart,
            label: labels.autostart.xiaomiAutostart,
            state: xiaomiAutostartState(
              context.t,
              xiaomi.failed ? XiaomiAutostart.unknown : xiaomi.value!,
            ),
            onGrant: () => ref.read(openXiaomiAutostartProvider)(),
          ),
      ],
    );
  }
}

class _NeedRow extends StatelessWidget {
  const _NeedRow({
    required this.icon,
    required this.label,
    required this.state,
    required this.onGrant,
  });

  final IconData icon;
  final String label;
  final AutostartState state;
  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    final granted = state.granted;
    return GlitchSettingsRow(
      icon: icon,
      label: label,
      description: state.text,
      descriptionColor: granted ? null : context.tokens.colors.warningFg,
      trail: granted ? null : GlitchRowTrail.external,
      onTap: granted ? null : onGrant,
    );
  }
}

/// Start automatically. The whole row toggles. When the update window's link
/// opens this row, it holds the found fill, then fades (F19, GM6).
class _StartAutomaticallyRow extends ConsumerStatefulWidget {
  const _StartAutomaticallyRow({required this.on});

  final bool on;

  @override
  ConsumerState<_StartAutomaticallyRow> createState() =>
      _StartAutomaticallyRowState();
}

class _StartAutomaticallyRowState extends ConsumerState<_StartAutomaticallyRow>
    with SingleTickerProviderStateMixin {
  /// Leaves the section title above the row the link opened.
  static const _foundAlignment = 0.15;

  final _rowKey = GlobalKey();
  late final AnimationController _foundFade;
  Timer? _foundHold;
  ScrollPosition? _scroll;
  var _foundHoldStarted = false;
  var _bringingIntoView = false;

  @override
  void initState() {
    super.initState();
    _foundFade = AnimationController(
      vsync: this,
      duration: GlitchMotion.foundFade,
    )..addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync(ref.read(autostartRowFoundProvider));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (next == _scroll) return;
    _scroll?.isScrollingNotifier.removeListener(_clearFoundOnUserScroll);
    _scroll = next;
    _scroll?.isScrollingNotifier.addListener(_clearFoundOnUserScroll);
  }

  @override
  void dispose() {
    _scroll?.isScrollingNotifier.removeListener(_clearFoundOnUserScroll);
    _foundHold?.cancel();
    _foundFade.dispose();
    super.dispose();
  }

  /// A drag or a wheel clears the fill. The scroll that brings the row into
  /// view is this row's own, and leaves the fill to run.
  void _clearFoundOnUserScroll() {
    final position = _scroll;
    if (position == null || _bringingIntoView) return;
    if (!position.isScrollingNotifier.value) return;
    final highlight = ref.read(autostartRowFoundProvider);
    if (!highlight.visible || !highlight.animated) return;
    ref.read(autostartRowFoundProvider.notifier).clear();
  }

  void _sync(AutostartRowHighlight highlight) {
    if (!highlight.visible || !highlight.animated) {
      _foundHold?.cancel();
      _foundHoldStarted = false;
      if (_foundFade.value != 0) _foundFade.value = 0;
      return;
    }
    if (_foundHoldStarted) return;
    _foundHoldStarted = true;
    _foundFade.value = 0;
    _reveal();
    _foundHold = Timer(GlitchMotion.foundHold, () async {
      if (!mounted) return;
      await _foundFade.forward();
      if (!mounted) return;
      ref.read(autostartRowFoundProvider.notifier).clear();
    });
  }

  void _reveal() {
    final row = _rowKey.currentContext;
    if (row == null || !row.mounted) return;
    _bringingIntoView = true;
    Scrollable.ensureVisible(row, alignment: _foundAlignment);
    _bringingIntoView = false;
  }

  Color? _spotlight(AutostartRowHighlight highlight) {
    if (!highlight.visible) return null;
    final colors = context.tokens.colors;
    if (!highlight.animated || _foundFade.value == 0) {
      return colors.accentBgBlue;
    }
    return Color.lerp(colors.accentBgBlue, colors.surface, _foundFade.value);
  }

  @override
  Widget build(BuildContext context) {
    final highlight = ref.watch(autostartRowFoundProvider);
    ref.listen(autostartRowFoundProvider, (_, next) => _sync(next));
    final labels = context.t.settings.autostart;

    // A pointer over the found row ends the fill. The row's own hover is the
    // settings row's; this only dismisses the highlight.
    return MouseRegion(
      onEnter: (_) {
        if (highlight.visible && highlight.animated) {
          ref.read(autostartRowFoundProvider.notifier).clear();
        }
      },
      child: GlitchSettingsRow(
        key: _rowKey,
        icon: context.tokens.icons.startWithSystem,
        label: labels.title,
        description: labels.description,
        spotlight: _spotlight(highlight),
        control: GlitchRowToggle(value: widget.on),
        onTap: () async {
          if (highlight.visible) {
            ref.read(autostartRowFoundProvider.notifier).clear();
          }
          final report = repositoryFailureReporter(context);
          report(
            await ref
                .read(settingsRepositoryProvider)
                .setStartWithSystem(!widget.on),
          );
        },
      ),
    );
  }
}
