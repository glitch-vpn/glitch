// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/layout/tv_layout.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';
import 'package:glitch_vpn/features/settings/presentation/tv/tv_settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_settings_harness.dart';

void _noop() {}

// US6 and TV112: the app's own toasts in Russian, one under another, the short
// ones first and the longest last. A golden cannot see that no text is cut, so
// the toast tests hold that; this board shows how the lines and the width sit.
// Only one control holds focus, so on the TV the first action is the one with
// its ring.
class _Board extends StatefulWidget {
  const _Board({required this.television});

  final bool television;

  @override
  State<_Board> createState() => _BoardState();
}

class _BoardState extends State<_Board> {
  final _focused = FocusNode(debugLabel: 'first action');
  final _unfocused = FocusNode(debugLabel: 'other action');

  @override
  void initState() {
    super.initState();
    if (widget.television) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focused.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _focused.dispose();
    _unfocused.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final television = widget.television;
    var firstAction = true;
    Widget toast({
      required GlitchToastType type,
      required String title,
      String? actionLabel,
      double progress = 0.6,
    }) {
      final node =
          actionLabel == null ? null : (firstAction ? _focused : _unfocused);
      if (actionLabel != null) firstAction = false;
      return television
          ? GlitchToast.remote(
            type: type,
            title: title,
            actionLabel: actionLabel,
            onAction: actionLabel == null ? null : _noop,
            actionFocusNode: node,
            progress: progress,
          )
          : GlitchToast(
            type: type,
            title: title,
            actionLabel: actionLabel,
            onAction: actionLabel == null ? null : _noop,
            progress: progress,
            onDismiss: _noop,
          );
    }

    return Padding(
      padding: EdgeInsets.only(
        left: television ? TvLayout.safeHorizontal : 16,
        top: television ? TvLayout.safeVertical : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          toast(
            type: GlitchToastType.success,
            title: 'Удалено 12 правил',
            actionLabel: 'Отменить',
          ),
          toast(type: GlitchToastType.success, title: 'Добавлено: 24'),
          toast(
            type: GlitchToastType.warning,
            title: 'Применится при следующем подключении',
            actionLabel: 'Переподключить',
          ),
          toast(
            type: GlitchToastType.warning,
            title: 'Не удалось подготовить гео-базы. Проверьте настройки',
          ),
          toast(
            type: GlitchToastType.error,
            title:
                'Системное хранилище ключей не ответило, поэтому '
                'зашифрованная база данных осталась заблокированной.',
          ),
        ],
      ),
    );
  }
}

void main() {
  setUpAll(loadAppFonts);
  setUp(GlitchFocusVisibility.instance.reset);

  // The phone already wraps its toast and it is unchanged, so it has no board
  // here.
  // Design golden: US6 goldens/toast_wrapped_ru_simple
  // Design golden: TV112 goldens/toast_wrapped_ru_television
  for (final (name, mode, variants) in [
    ('simple', ShellMode.desktopSimple, goldenVariants),
    ('television', ShellMode.television, goldenTelevisionVariants),
  ]) {
    for (final variant in variants.entries) {
      testWidgets('wrapped toasts in Russian $name ${variant.key}', (
        tester,
      ) async {
        if (mode.isTelevision) GlitchFocusVisibility.instance.showAlways();
        await pumpScreen(
          tester,
          framed(_Board(television: mode.isTelevision)),
          mode: mode,
          variant: variant.value,
        );
        await pumpFrames(tester, frames: 3);

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/toast_wrapped_ru_${name}_${variant.key}.png',
          ),
        );
      });
    }
  }

  // TV109: Routing in Russian with a toast that has no action at the foot of
  // the main column, its timer running.
  // Design golden: TV109 goldens/toast_wrapped_tv109
  goldenFrames(
    file: 'toast_wrapped',
    name: 'tv109',
    label: 'a toast with no action over Routing',
    settleDPad: true,
    pump: (tester, variant) async {
      await pumpTvSettings(tester, variant: variant, locale: AppLocale.ru);
      await pressKeys(tester, [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowDown,
      ]);
      GlitchToastMessenger.maybeOf(
        tester.element(find.byType(TvSettingsScreen)),
      )!.show(
        type: GlitchToastType.error,
        title: AppLocale.ru.buildSync().storeFailure.notSaved,
      );
      await pumpFrames(tester, frames: 3);
    },
  );
}
