// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/layout/tv_layout.dart';
import 'package:glitch_vpn/core/ui/glitch_dialog_card.dart';
import 'package:glitch_vpn/core/ui/keyboard_forcer.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/tv_typing_overlay.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  late _FakeWatcher watcher;
  var keyboardShows = 0;

  bool? written;

  Future<void> pumpOverlay(
    WidgetTester tester, {
    String text = '',
    TvTypingCommit? commit,
  }) async {
    written = null;
    keyboardShows = 0;
    watcher = _FakeWatcher();
    await pumpScreen(
      tester,
      Builder(
        builder:
            (context) => TextButton(
              onPressed:
                  () async =>
                      written = await showTvTypingOverlay(
                        context,
                        label: 'Field',
                        initialText: text,
                        commit: commit ?? (_) => const TvTypingWritten(),
                      ),
              child: const Text('open'),
            ),
      ),
      mode: ShellMode.television,
      overrides: [
        keyboardForcerProvider.overrideWithValue(() async {
          keyboardShows++;
        }),
        keyboardWatcherProvider.overrideWithValue(watcher),
      ],
      // The overlay's field keeps a caret blinking, which never settles.
      settle: false,
    );
    await tester.tap(find.text('open'));
    await pumpFrames(tester, frames: 3);
  }

  testWidgets('the system hiding the keyboard shows Cancel and Save', (
    tester,
  ) async {
    await pumpOverlay(tester);
    expect(find.text(_labels.common.save), findsNothing);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await pumpFrames(tester, frames: 2);
    expect(find.text(_labels.common.save), findsNothing);

    tester.view.resetViewInsets();
    await pumpFrames(tester, frames: 2);

    expect(find.text(_labels.common.cancel), findsOneWidget);
    expect(find.text(_labels.common.save), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, _labels.common.save);
  });

  testWidgets('the host telling the keyboard is hidden shows Cancel and Save '
      'though no inset ever moved', (tester) async {
    await pumpOverlay(tester);
    expect(find.text(_labels.common.save), findsNothing);

    watcher.hostSaysHidden();
    await pumpFrames(tester, frames: 2);

    expect(find.text(_labels.common.cancel), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, _labels.common.save);
  });

  testWidgets('the panel stands its gap above the keyboard', (tester) async {
    await pumpOverlay(tester);

    final panel = find.byType(GlitchDialogCard);
    final scale = tester.element(panel).tokens.metrics.scale;
    final stageHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final keyboardTop = stageHeight * (1 - TvLayout.keyboardShare);

    expect(
      tester.getBottomLeft(panel).dy,
      moreOrLessEquals(keyboardTop - TvLayout.typingKeyboardGap * scale),
    );
  });

  testWidgets(
    'showing Cancel and Save tells the host the keyboard is handled',
    (tester) async {
      await pumpOverlay(tester);
      expect(watcher.handled, 0);

      watcher.hostSaysHidden();
      await pumpFrames(tester, frames: 2);

      expect(watcher.handled, 1);
    },
  );

  group('a route over the overlay', () {
    Future<void> coverOverlay(WidgetTester tester) async {
      Navigator.of(tester.element(find.byType(GlitchDialogCard))).push(
        MaterialPageRoute<void>(
          builder:
              (_) => const Material(
                child: Center(
                  child: TextButton(onPressed: null, child: Text('over')),
                ),
              ),
        ),
      );
      await pumpFrames(tester, frames: 3);
    }

    testWidgets('tells the host the keyboard is handled, so its Back is not '
        'taken', (tester) async {
      await pumpOverlay(tester);

      await coverOverlay(tester);

      expect(watcher.handled, 1);
    });

    testWidgets('is not answered by a keyboard hide the host reports', (
      tester,
    ) async {
      await pumpOverlay(tester);
      await coverOverlay(tester);

      watcher.hostSaysHidden();
      await pumpFrames(tester, frames: 2);

      expect(find.text(_labels.common.save), findsNothing);
    });

    testWidgets('asks for the keyboard again once it is current', (
      tester,
    ) async {
      await pumpOverlay(tester);
      final shows = keyboardShows;
      await coverOverlay(tester);

      Navigator.of(tester.element(find.text('over'))).pop();
      await pumpFrames(tester, frames: 3);

      expect(keyboardShows, greaterThan(shows));
    });

    testWidgets('a keyboard that has already gone shows Cancel and Save '
        'without asking for it again', (tester) async {
      await pumpOverlay(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await pumpFrames(tester, frames: 2);
      await coverOverlay(tester);
      tester.view.resetViewInsets();
      await pumpFrames(tester, frames: 2);
      final shows = keyboardShows;

      Navigator.of(tester.element(find.text('over'))).pop();
      await pumpFrames(tester, frames: 3);

      expect(find.text(_labels.common.save), findsOneWidget);
      expect(keyboardShows, shows);
    });
  });

  testWidgets('closing the overlay stops watching the keyboard', (
    tester,
  ) async {
    await pumpOverlay(tester);
    expect(watcher.listening, 1);

    await pressKeyboardDone(tester);

    expect(find.text('Field'), findsNothing);
    expect(watcher.listening, 0);
  });

  // A golden never injects the field's own scrollable, so it cannot see a cut
  // taken from that instead of the panel.
  testWidgets('a scrollable inside the field does not move the cut', (
    tester,
  ) async {
    await pumpOverlay(tester);

    final inner = tester.element(find.byType(EditableText));
    ScrollMetricsNotification(
      metrics: FixedScrollMetrics(
        minScrollExtent: 0,
        maxScrollExtent: 500,
        pixels: 0,
        viewportDimension: 100,
        axisDirection: AxisDirection.right,
        devicePixelRatio: 1,
      ),
      context: inner,
    ).dispatch(inner);
    await pumpFrames(tester, frames: 2);

    final clip = tester.widget<ClipRect>(find.byType(ClipRect).first);
    expect(clip.clipper!.getClip(const Size(100, 100)).top, lessThan(0));
  });

  // A golden never sends two metrics in one layout, so it cannot see an
  // earlier one winning the cut.
  testWidgets('the cut follows the last metrics of a layout', (tester) async {
    await pumpOverlay(tester);

    final clipElement = tester.element(find.byType(ClipRect).first);
    void notify(double extent) {
      ScrollMetricsNotification(
        metrics: FixedScrollMetrics(
          minScrollExtent: 0,
          maxScrollExtent: extent,
          pixels: 0,
          viewportDimension: 100,
          axisDirection: AxisDirection.down,
          devicePixelRatio: 1,
        ),
        context: clipElement,
      ).dispatch(clipElement);
    }

    notify(500);
    notify(0);
    await pumpFrames(tester, frames: 2);

    final clip = tester.widget<ClipRect>(find.byType(ClipRect).first);
    expect(clip.clipper!.getClip(const Size(100, 100)).top, lessThan(0));
  });

  group('a link longer than the panel can hold', () {
    final longText = List.filled(60, 'vless://example.net:443?a=b').join('&');

    testWidgets('grows upward to the safe area, then scrolls to its end', (
      tester,
    ) async {
      await pumpOverlay(tester, text: longText);

      final panel = find.byType(GlitchDialogCard);
      expect(
        tester.getTopLeft(panel).dy,
        moreOrLessEquals(TvLayout.safeVertical),
      );
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
      expect(
        scrollable.position.pixels,
        0,
        reason: 'a reversed view at rest shows its end, where the caret is',
      );
    });

    testWidgets('cuts the top line through its glyphs, with no room for the '
        'ring above', (tester) async {
      await pumpOverlay(tester, text: longText);

      final clip = tester.widget<ClipRect>(find.byType(ClipRect).first);
      final cut = clip.clipper!.getClip(const Size(100, 100));

      expect(cut.top, 0);
      expect(cut.bottom, 100);
    });

    testWidgets('keeps room for the ring while the field fits', (tester) async {
      await pumpOverlay(tester);

      final clip = tester.widget<ClipRect>(find.byType(ClipRect).first);

      expect(clip.clipper!.getClip(const Size(100, 100)).top, lessThan(0));
    });
  });

  group('what a field answers to the text', () {
    testWidgets('written closes the overlay and answers true', (tester) async {
      await pumpOverlay(tester, commit: (_) => const TvTypingWritten());

      await pressKeyboardDone(tester);

      expect(find.text('Field'), findsNothing);
      expect(written, isTrue);
    });

    testWidgets('left alone closes it and answers false', (tester) async {
      await pumpOverlay(tester, commit: (_) => const TvTypingLeftAlone());

      await pressKeyboardDone(tester);

      expect(find.text('Field'), findsNothing);
      expect(written, isFalse);
    });

    testWidgets('refused keeps it open with the message', (tester) async {
      await pumpOverlay(
        tester,
        commit: (_) => const TvTypingRefused('Not a thing'),
      );

      await pressKeyboardDone(tester);

      expect(find.text('Not a thing'), findsOneWidget);
      expect(find.text('Field'), findsOneWidget);
      expect(written, isNull);
    });
  });
}

/// A host that says nothing until a test has it say the keyboard is hidden.
class _FakeWatcher extends KeyboardWatcher {
  final _listeners = <VoidCallback>[];
  var handled = 0;

  int get listening => _listeners.length;

  void hostSaysHidden() {
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }

  @override
  VoidCallback listen(VoidCallback onHidden) {
    _listeners.add(onHidden);
    return () => _listeners.remove(onHidden);
  }

  @override
  void keyboardHandled() => handled++;
}
