// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_details.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/home_harness.dart' show CountingRefresh;
import '../../support/no_servers_store.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/subscription_details_fixture.dart';

final _labels = AppLocale.en.translations.addConfig;

final _summary = AddedSubscription(
  providerId: 1,
  name: 'Spellbox VPN',
  serverCount: 15,
  trafficTotal: 100 * 1024 * 1024 * 1024,
  refillAt: DateTime(2026, 9, 12),
  expiresAt: DateTime(2026, 9, 28),
);

Future<void> _openAddedStep(
  WidgetTester tester, {
  ShellMode mode = ShellMode.desktopSimple,
  ValueNotifier<SubscriptionDetails?>? details,
}) async {
  await pumpPanelHost(
    tester,
    mode: mode,
    overrides: [
      if (details == null)
        detailsOverride(spellboxDetails())
      else ...[
        lateDetailsOverride(_summary.providerId, details),
        homeControllerProvider.overrideWith(CountingRefresh.new),
      ],
    ],
  );
  final flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) =>
            fail('no link is replaced'),
    addSubscription: (_, {onCreated, cancelled, letThrough}) async {
      onCreated?.call(_summary.providerId);
      return Ok(FirstFetchLanded(_summary));
    },
    addConfigs:
        (_, {wireguardConfigName}) async => const AddConfigOutcome(
          added: 0,
          duplicates: 0,
          rejected: [],
          unstored: [],
        ),
    deleteSubscription: (_) async => const Ok(null),
    readLink: (text) async => ImportedSubscription(text.trim()),
  );
  final host = tester.element(find.byKey(const Key('panel-host-body')));
  unawaited(showAddConfigPanel(host, flow: flow));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byType(TextField),
    'https://spellbox.io/sub/8f3ac91e2b7d',
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(_labels.submit));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

Finder get _done => find.ancestor(
  of: find.text(_labels.done),
  matching: find.byType(GlitchButton),
);

/// The colour the Done button's box paints.
Color? _doneFill(WidgetTester tester) =>
    surfaceFillAround(tester, find.text(_labels.done));

final _windows = TargetPlatformVariant.only(TargetPlatform.windows);

/// Whether an editor holds the focus, which is what raises the keyboard.
bool get _editorFocused =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<EditableText>() !=
    null;

/// Opens the phone's sheet with a fetch that answers [result] after a while.
Future<void> _openSheet(WidgetTester tester, FirstFetch result) async {
  await pumpPanelHost(
    tester,
    overrides: [
      detailsOverride(spellboxDetails()),
      ...NoServersStore().overrides,
    ],
  );
  final flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) =>
            fail('no link is replaced'),
    addSubscription: (_, {onCreated, cancelled, letThrough}) async {
      await Future<void>.delayed(const Duration(milliseconds: 800));
      return Ok(result);
    },
    addConfigs:
        (_, {wireguardConfigName}) async => const AddConfigOutcome(
          added: 0,
          duplicates: 0,
          rejected: [],
          unstored: [],
        ),
    deleteSubscription: (_) async => const Ok(null),
    readLink: (text) async => ImportedSubscription(text.trim()),
  );
  final host = tester.element(find.byKey(const Key('panel-host-body')));
  unawaited(showAddConfigPanel(host, flow: flow));
  await tester.pumpAndSettle();
}

/// Presses Add and follows the sheet frame by frame until it rests.
Future<void> _expectNoKeyboardAfterAdd(WidgetTester tester) async {
  await tester.tap(find.text(_labels.submit));
  for (var frame = 0; frame < 40; frame++) {
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.testTextInput.isVisible, isFalse, reason: 'frame $frame');
    expect(_editorFocused, isFalse, reason: 'frame $frame');
  }
  await tester.pumpAndSettle();
}

const _address = 'https://spellbox.io/sub/8f3ac91e2b7d';

/// The colour the frame holds at [at], in logical pixels.
Future<Color> _paintedAt(WidgetTester tester, Offset at) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & const Size(900, 730));
    final bytes = (await image.toByteData())!;
    final index = (at.dy.round() * image.width + at.dx.round()) * 4;
    return Color.fromARGB(
      bytes.getUint8(index + 3),
      bytes.getUint8(index),
      bytes.getUint8(index + 1),
      bytes.getUint8(index + 2),
    );
  }))!;
}

void main() {
  setUpAll(loadAppFonts);

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets(
      'Update changes the added summary with the addresses on ${mode.name}',
      (tester) async {
        CountingRefresh.reset();
        final details = ValueNotifier<SubscriptionDetails?>(
          spellboxDetails(added: _summary),
        );
        await _openAddedStep(tester, mode: mode, details: details);
        expect(find.text('Spellbox VPN'), findsOneWidget);
        expect(find.text('15'), findsOneWidget);
        expect(find.text('100 GB'), findsOneWidget);
        expect(find.text('28.09.2026'), findsOneWidget);

        final update = find.bySemanticsLabel(
          AppLocale.en.translations.accessibility.update,
        );
        await tester.ensureVisible(update);
        await tester.pumpAndSettle();
        await tester.tap(update);
        await tester.pumpAndSettle();
        expect(CountingRefresh.refreshed, [1]);
        details.value = securenetDetails();
        await tester.pumpAndSettle();

        expect(
          find.text('https://sub.securenet.io/routing/profile.json'),
          findsOneWidget,
        );
        expect(find.text('https://sub.securenet.io/********'), findsOneWidget);
        expect(
          find.text('https://sub.securenet.io/geo/geoip.dat'),
          findsOneWidget,
        );
        expect(find.text('tls://dns.securenet.io'), findsOneWidget);
        expect(find.text('SecureNet VPN'), findsOneWidget);
        expect(find.text('30'), findsOneWidget);
        expect(find.text(_labels.facts.trafficLimit), findsNothing);
        expect(find.text(_labels.facts.trafficReset), findsNothing);
        expect(find.text(_labels.facts.expires), findsNothing);

        details.value = spellboxDetails(
          added: AddedSubscription(
            providerId: 1,
            name: 'Spellbox VPN',
            serverCount: 20,
            trafficTotal: _summary.trafficTotal,
            refillAt: DateTime(2027, 1, 2),
            expiresAt: DateTime(2027, 2, 3),
          ),
          hideTraffic: true,
        );
        await tester.pumpAndSettle();
        expect(find.text('02.01.2027'), findsOneWidget);
        expect(find.text('03.02.2027'), findsOneWidget);
        expect(find.text(_labels.facts.trafficLimit), findsNothing);
      },
    );
  }

  group('the keyboard after Add on the phone', () {
    testWidgets('stays down for a pasted link', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async =>
            call.method == 'Clipboard.getData' ? {'text': _address} : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _openSheet(tester, FirstFetchLanded(_summary));
      await tester.tap(
        find.text(AppLocale.en.translations.accessibility.paste),
      );
      await tester.pumpAndSettle();

      await _expectNoKeyboardAfterAdd(tester);
      expect(find.text(_labels.done), findsOneWidget);
    });

    testWidgets('stays down for a link typed with it up', (tester) async {
      await _openSheet(tester, FirstFetchLanded(_summary));
      await tester.showKeyboard(find.byType(TextField));
      await tester.enterText(find.byType(TextField), _address);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue);

      await _expectNoKeyboardAfterAdd(tester);
      expect(find.text(_labels.done), findsOneWidget);
    });

    testWidgets('stays down when the first fetch fails', (tester) async {
      await _openSheet(
        tester,
        const FirstFetchFailed(
          1,
          NoServers(
            NoServersReason.providerDown,
            failure: FetchFailure(
              FetchFailureKind.serverUnavailable,
              status: 503,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), _address);
      await tester.pumpAndSettle();

      await _expectNoKeyboardAfterAdd(tester);
      expect(
        find.text(AppLocale.en.translations.appUpdate.tryAgain),
        findsOneWidget,
      );
    });
  });

  group('the added step in the desktop drawer', () {
    testWidgets('Done paints the kit\'s secondary in each state', (
      tester,
    ) async {
      await _openAddedStep(tester);
      final colors = tester.element(_done).tokens.colors;
      expect(_doneFill(tester)?.a, 0, reason: 'at rest: no fill');

      final pointer = await hoverOver(tester, _done);
      expect(_doneFill(tester), colors.surface, reason: 'hover');
      await pointer.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      final press = await tester.startGesture(tester.getCenter(_done));
      await tester.pumpAndSettle();
      expect(_doneFill(tester), colors.surface2, reason: 'pressed');
      await press.cancel();
      await tester.pumpAndSettle();
    }, variant: _windows);

    testWidgets('Done tints nothing while its hover outline fades in', (
      tester,
    ) async {
      await _openAddedStep(tester);
      final colors = tester.element(_done).tokens.colors;
      final left = tester.getTopLeft(_done);
      final probe = Offset(left.dx + 24, tester.getCenter(_done).dy);

      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: Offset.zero);
      addTearDown(pointer.removePointer);
      await pointer.moveTo(tester.getCenter(_done));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      // Read off the painted frame: the fill is a colour mid-fade, and the
      // outline's shadows once showed through it as a pink wash.
      final painted = await _paintedAt(tester, probe);
      for (final (channel, ceiling) in [
        (painted.r, colors.surface2.r),
        (painted.g, colors.surface2.g),
        (painted.b, colors.surface2.b),
      ]) {
        expect(channel, lessThanOrEqualTo(ceiling + 0.03));
      }
    }, variant: _windows);

    testWidgets('the drawer is the one scroller with one scrollbar', (
      tester,
    ) async {
      await _openAddedStep(tester);

      final scrollables = find.descendant(
        of: find.byType(GlitchDrawer),
        matching: find.byType(Scrollable),
      );
      final scrollbars = find.descendant(
        of: find.byType(GlitchDrawer),
        matching: find.byType(Scrollbar),
      );
      expect(scrollables, findsOneWidget);
      expect(scrollbars, findsOneWidget);
    }, variant: _windows);
  });
}
