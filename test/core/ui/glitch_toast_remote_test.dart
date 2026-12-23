// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/layout/tv_layout.dart';
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/tv_focus.dart';

import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

// F8's `remote` toast, which K35 draws on the television: the action holds the
// D-pad from the first frame, the toast has no × and no timer, and it leaves
// on OK or on Back.

/// A row that holds the D-pad and raises a toast on OK, the way a settings row
/// does.
class _RaisingRow extends StatelessWidget {
  const _RaisingRow({required this.actions, this.actionLabel = 'Reconnect'});

  final List<String> actions;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) => Focus(
    autofocus: true,
    debugLabel: 'row',
    onKeyEvent: (_, event) {
      if (!isTvSelect(event)) return KeyEventResult.ignored;
      final label = actionLabel;
      final index = actions.length;
      GlitchToastMessenger.maybeOf(context)!.show(
        type: GlitchToastType.warning,
        message: 'Applies on next connection $index',
        actionLabel: label,
        onAction: label == null ? null : () => actions.add('reconnect $index'),
      );
      return KeyEventResult.handled;
    },
    child: const SizedBox.expand(),
  );
}

const _select = LogicalKeyboardKey.select;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;

Future<void> _pumpRow(
  WidgetTester tester,
  List<String> actions, {
  String? actionLabel = 'Reconnect',
}) async {
  await pumpScreen(
    tester,
    _RaisingRow(actions: actions, actionLabel: actionLabel),
    mode: ShellMode.television,
    // The timed toast of the last test counts down on a ticker.
    tickersEnabled: true,
  );
  expect(focusedSpot(), 'row');
}

/// Raises a toast that no press brought, over a page the D-pad is on.
Future<GlitchToastMessenger> _pumpPage(
  WidgetTester tester, {
  Widget page = const Focus(
    autofocus: true,
    debugLabel: 'row',
    child: SizedBox.expand(),
  ),
}) async {
  await pumpScreen(
    tester,
    page,
    mode: ShellMode.television,
    tickersEnabled: true,
  );
  expect(focusedSpot(), 'row');
  return GlitchToastMessenger.maybeOf(tester.element(find.byType(Focus).last))!;
}

void _raiseUnasked(
  GlitchToastMessenger toasts, {
  bool Function() stillTrue = _always,
}) => toasts.show(
  type: GlitchToastType.warning,
  message: 'Applies on next connection',
  actionLabel: 'Reconnect',
  onAction: () {},
  topic: 'change',
  unasked: stillTrue,
);

bool _always() => true;

final _toast = find.byType(GlitchToast);
final _dismiss = find.byWidgetPredicate(
  (widget) => widget is GlitchButton && widget.dismisses,
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the focus lands on the action at once', (tester) async {
    await underAndroid(() async {
      await _pumpRow(tester, []);
      await pressKeys(tester, [_select]);

      expect(_toast, findsOneWidget);
      expect(focusedSpot(), 'toast action');
    });
  });

  group('a toast that no press brought', () {
    testWidgets('takes the D-pad once the remote has been still for a '
        'second', (tester) async {
      _raiseUnasked(await _pumpPage(tester));

      await tester.pump(const Duration(milliseconds: 900));
      await tester.sendKeyEvent(_down);
      await tester.pump(const Duration(milliseconds: 900));
      expect(_toast, findsNothing);
      expect(focusedSpot(), 'row');

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(_toast, findsOneWidget);
      expect(focusedSpot(), 'toast action');
    });

    testWidgets('waits for what holds it to close', (tester) async {
      final open = ValueNotifier(true);
      addTearDown(open.dispose);
      final toasts = await _pumpPage(
        tester,
        page: Focus(
          autofocus: true,
          debugLabel: 'row',
          child: ValueListenableBuilder(
            valueListenable: open,
            builder:
                (context, isOpen, _) =>
                    isOpen
                        ? const GlitchToastHold(child: SizedBox.expand())
                        : const SizedBox.expand(),
          ),
        ),
      );
      _raiseUnasked(toasts);

      await tester.pump(const Duration(seconds: 30));
      expect(_toast, findsNothing);

      open.value = false;
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(_toast, findsOneWidget);
    });

    testWidgets('does not come once it is no longer true', (tester) async {
      _raiseUnasked(await _pumpPage(tester), stillTrue: () => false);

      await tester.pump(const Duration(seconds: 2));

      expect(_toast, findsNothing);
      expect(focusedSpot(), 'row');
    });

    testWidgets('is taken away with its topic while it waits', (tester) async {
      final toasts = await _pumpPage(tester);
      _raiseUnasked(toasts);
      expect(toasts.holdsTopic('change'), isTrue);

      toasts.dismissTopic('change');
      await tester.pump(const Duration(seconds: 2));

      expect(_toast, findsNothing);
    });
  });

  testWidgets('it has no × and no timer, and nothing ends it', (tester) async {
    await underAndroid(() async {
      await _pumpRow(tester, []);
      await pressKeys(tester, [_select]);

      expect(_dismiss, findsNothing);
      await tester.pump(const Duration(minutes: 5));
      expect(_toast, findsOneWidget);
      expect(focusedSpot(), 'toast action');
    });
  });

  testWidgets('it stands at the foot of the safe area on the main column', (
    tester,
  ) async {
    await underAndroid(() async {
      await _pumpRow(tester, []);
      await pressKeys(tester, [_select]);

      final box = tester.getRect(_toast);
      const scale = ShellMode.televisionScale;
      expect(box.left, TvLayout.safeHorizontal + TvLayout.mainStart * scale);
      expect(
        box.bottom,
        ShellMode.television.frame.height - TvLayout.safeVertical,
      );
      expect(
        box.height,
        GlitchTokens.of(
          ThemeVariant.dark,
          scale: scale,
          density: GlitchDensity.television,
        ).metrics.toast,
      );
    });
  });

  testWidgets('the arrows stay inside it', (tester) async {
    await underAndroid(() async {
      await _pumpRow(tester, []);
      await pressKeys(tester, [_select]);

      await pressKeys(tester, [_down, _left, _down]);

      expect(focusedSpot(), 'toast action');
      expect(_toast, findsOneWidget);
    });
  });

  testWidgets('OK runs the action once and the focus returns to the row', (
    tester,
  ) async {
    await underAndroid(() async {
      final actions = <String>[];
      await _pumpRow(tester, actions);
      await pressKeys(tester, [_select]);

      await pressKeys(tester, [_select]);

      expect(actions, ['reconnect 0']);
      expect(_toast, findsNothing);
      expect(focusedSpot(), 'row');
    });
  });

  testWidgets('Back dismisses it without the action, not the route under it', (
    tester,
  ) async {
    await underAndroid(() async {
      final actions = <String>[];
      await _pumpRow(tester, actions);
      final navigator = Navigator.of(tester.element(find.byType(_RaisingRow)));
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => _RaisingRow(actions: actions),
          ),
        ),
      );
      await pumpFrames(tester, frames: 20);
      expect(navigator.canPop(), isTrue);
      await pressKeys(tester, [_select]);
      expect(focusedSpot(), 'toast action');

      await pressBack(tester);

      expect(_toast, findsNothing);
      expect(actions, isEmpty);
      expect(navigator.canPop(), isTrue);
      expect(focusedSpot(), 'row');

      await pressBack(tester);
      expect(navigator.canPop(), isFalse);
    });
  });

  testWidgets('a toast raised while another holds the focus replaces it', (
    tester,
  ) async {
    await underAndroid(() async {
      final actions = <String>[];
      await _pumpRow(tester, actions);
      await pressKeys(tester, [_select]);
      expect(find.text('Applies on next connection 0'), findsOneWidget);

      // The first still holds the D-pad: the second is raised from outside it.
      GlitchToastMessenger.maybeOf(
        tester.element(find.byType(_RaisingRow)),
      )!.show(
        type: GlitchToastType.warning,
        message: 'Applies on next connection 1',
        actionLabel: 'Reconnect',
        onAction: () => actions.add('reconnect 1'),
      );
      await pumpFrames(tester, frames: 3);

      expect(_toast, findsOneWidget);
      expect(find.text('Applies on next connection 0'), findsNothing);
      expect(find.text('Applies on next connection 1'), findsOneWidget);
      expect(focusedSpot(), 'toast action');

      await pressBack(tester);
      expect(_toast, findsNothing);
      expect(focusedSpot(), 'row');
    });
  });

  testWidgets('a toast with no action has no ×, stands at the foot and times '
      'out', (tester) async {
    await underAndroid(() async {
      await _pumpRow(tester, [], actionLabel: null);
      await pressKeys(tester, [_select]);

      expect(_toast, findsOneWidget);
      expect(_dismiss, findsNothing);
      expect(focusedSpot(), 'row');
      final box = tester.getRect(_toast);
      expect(
        box.left,
        TvLayout.safeHorizontal +
            TvLayout.mainStart * ShellMode.televisionScale,
      );
      expect(
        box.bottom,
        ShellMode.television.frame.height - TvLayout.safeVertical,
      );

      await tester.pump(GlitchToast.duration + const Duration(seconds: 1));
      expect(_toast, findsNothing);
    });
  });

  testWidgets('Back pops the route under a toast with no action', (
    tester,
  ) async {
    await underAndroid(() async {
      await _pumpRow(tester, [], actionLabel: null);
      final navigator = Navigator.of(tester.element(find.byType(_RaisingRow)));
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const _RaisingRow(actions: [], actionLabel: null),
          ),
        ),
      );
      await pumpFrames(tester, frames: 20);
      expect(navigator.canPop(), isTrue);
      await pressKeys(tester, [_select]);
      expect(_toast, findsOneWidget);

      await pressBack(tester);
      await pumpFrames(tester, frames: 20);

      expect(navigator.canPop(), isFalse);
    });
  });

  group('a toast with no action and one that holds the D-pad', () {
    void raise(
      WidgetTester tester,
      String message, {
      bool withAction = false,
    }) => GlitchToastMessenger.maybeOf(
      tester.element(find.byType(_RaisingRow)),
    )!.show(
      type: GlitchToastType.warning,
      message: message,
      actionLabel: withAction ? 'Reconnect' : null,
      onAction: withAction ? () {} : null,
    );

    testWidgets('the one with no action waits and shows when it closes', (
      tester,
    ) async {
      await underAndroid(() async {
        await _pumpRow(tester, []);
        raise(tester, 'holding', withAction: true);
        await pumpFrames(tester, frames: 3);

        raise(tester, 'waiting');
        await pumpFrames(tester, frames: 3);
        expect(find.text('holding'), findsOneWidget);
        expect(find.text('waiting'), findsNothing);
        expect(focusedSpot(), 'toast action');

        await pressBack(tester);
        expect(find.text('holding'), findsNothing);
        expect(find.text('waiting'), findsOneWidget);
        expect(focusedSpot(), 'row');

        await tester.pump(GlitchToast.duration + const Duration(seconds: 1));
        expect(_toast, findsNothing);
      });
    });

    testWidgets('the newest of those that wait replaces an older one', (
      tester,
    ) async {
      await underAndroid(() async {
        await _pumpRow(tester, []);
        raise(tester, 'holding', withAction: true);
        await pumpFrames(tester, frames: 3);

        raise(tester, 'waiting 1');
        raise(tester, 'waiting 2');
        await pressBack(tester);

        expect(find.text('waiting 1'), findsNothing);
        expect(find.text('waiting 2'), findsOneWidget);
      });
    });

    testWidgets('one with an action replaces one with none', (tester) async {
      await underAndroid(() async {
        await _pumpRow(tester, []);
        raise(tester, 'plain');
        await pumpFrames(tester, frames: 3);
        expect(find.text('plain'), findsOneWidget);

        raise(tester, 'holding', withAction: true);
        await pumpFrames(tester, frames: 3);

        expect(find.text('plain'), findsNothing);
        expect(find.text('holding'), findsOneWidget);
        expect(focusedSpot(), 'toast action');
      });
    });
  });
}
