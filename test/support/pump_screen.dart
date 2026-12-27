// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/connect_look_provider.dart';
import 'package:glitch/app/window_seen.dart';
import 'package:glitch/app/reduce_motion.dart';
import 'package:glitch/app/route_observer.dart';
import 'package:glitch/app/shell/tv_key_map.dart';
import 'package:glitch/app/window_shell.dart';
import 'package:glitch/core/l10n/plural_resolvers.dart';
import 'package:glitch/core/layout/container_regions.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_theme.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/external_input_hold.dart';
import 'package:glitch/core/ui/glitch/glitch_animator.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/overlay_back.dart';
import 'package:glitch/core/ui/svg_raster.dart';
import 'package:glitch/core/utils/off_ui_thread.dart';
import 'package:glitch/data/db/tables.dart' show ConnectLookChoice;
import 'package:glitch/data/data_providers.dart'
    show appDatabaseProvider, appVersionProvider, hotspotServiceProvider;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/updates/app_update.dart'
    show AppUpdate, AppUpdateView, appUpdateProvider, appUpdateViewProvider;
import 'package:glitch/i18n/translations.g.dart';

import 'fake_hotspot_service.dart';
import 'settle_raster.dart';

/// The update state of a screen under test: the shell's listener asks for the
/// daily check at launch, which a test never lets reach the network or the
/// store.
class _QuietAppUpdate extends AppUpdate {
  @override
  Future<void> checkDaily() async {}
}

const goldenShells = <String, ShellMode>{
  'mobile': ShellMode.mobile,
  'simple': ShellMode.desktopSimple,
  'advanced': ShellMode.desktopAdvanced,
};

/// The television's frame, 960x540, is drawn in all four themes, not two: its
/// ring and its fills read differently on each light theme.
const goldenTelevisionVariants = <String, ThemeVariant>{
  'dark': ThemeVariant.dark,
  'neutral': ThemeVariant.lightNeutral,
  'rose': ThemeVariant.lightRose,
  'cyan': ThemeVariant.lightCyan,
};

const goldenVariants = <String, ThemeVariant>{
  'dark': ThemeVariant.dark,
  'light': ThemeVariant.lightNeutral,
};

/// All four themes, for a golden that is asked to show each palette.
const allThemeVariants = <String, ThemeVariant>{
  ...goldenVariants,
  'rose': ThemeVariant.lightRose,
  'cyan': ThemeVariant.lightCyan,
};

/// `flutter test` loads no fonts at all — not the ones declared in pubspec and
/// not the icon fonts Flutter itself bundles. Without this, text renders as
/// boxes and every golden silently compares nothing meaningful.
///
/// Driven by FontManifest.json rather than a hand-written list so icon fonts
/// pulled in by packages are covered too.
Future<void> loadAppFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // A suite proves a slow raster paints the same frame: pass
  // --dart-define=GLITCH_RASTER_DELAY_MS=700. Nothing sets this otherwise.
  const delayMs = String.fromEnvironment('GLITCH_RASTER_DELAY_MS');
  if (delayMs.isNotEmpty) {
    GlitchAnimator.rasterDelay = Duration(milliseconds: int.parse(delayMs));
  }

  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;

  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// The phone's status bar, which `pumpScreen` zeroes out.
const phoneStatusBar = EdgeInsets.only(top: 48);

/// [child] under the phone's status bar.
Widget underStatusBar(Widget child) => Builder(
  builder:
      (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(padding: phoneStatusBar, viewPadding: phoneStatusBar),
        child: child,
      ),
);

const frameKey = Key('frame');

Widget framed(Widget child) => Builder(
  builder:
      (context) => ColoredBox(
        key: frameKey,
        color: context.tokens.colors.bg,
        child: child,
      ),
);

BoxDecoration decorationOf(WidgetTester tester, Type type) => _decorationAt(
  tester,
  find.descendant(
    of: find.byType(type),
    matching: find.byType(AnimatedContainer),
  ),
);

BoxDecoration decorationAroundIcon(WidgetTester tester, IconData icon) =>
    _decorationAt(
      tester,
      find.ancestor(
        of: find.byIcon(icon),
        matching: find.byType(AnimatedContainer),
      ),
    );

BoxDecoration _decorationAt(WidgetTester tester, Finder containers) =>
    tester.widget<AnimatedContainer>(containers.first).decoration!
        as BoxDecoration;

/// [settle] false pumps a bounded number of frames, for a page whose loaders
/// never stop.
Future<TestGesture> hoverOver(
  WidgetTester tester,
  Finder finder, {
  bool settle = true,

  /// A mouse of its own, so that several controls are under a pointer at once.
  int? device,
}) async {
  final gesture =
      device == null
          ? await tester.createGesture(kind: PointerDeviceKind.mouse)
          : TestGesture(
            dispatcher: tester.sendEventToBinding,
            pointer: device,
            device: device,
            kind: PointerDeviceKind.mouse,
          );
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(finder));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await pumpFrames(tester);
  }
  return gesture;
}

/// A click of a mouse at [at], which Flutter treats as keyboard-mode input.
Future<void> clickAt(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: at);
  await mouse.down(at);
  await mouse.up();
  await tester.pumpAndSettle();
}

/// The fill of the nearest painted surface around [finder], as a surface
/// control drew it in the state it is in.
Color? surfaceFillAround(WidgetTester tester, Finder finder) =>
    _decorationAt(
      tester,
      find.ancestor(of: finder, matching: find.byType(AnimatedContainer)),
    ).color;

/// Advances a screen pumped with live tickers. Riverpod schedules a widget's
/// rebuild on a ticker, so an async provider needs frames rather than a
/// `pumpAndSettle` the mascot and the sheet would never let finish. A drawer
/// on its way after them gets the frames it needs to stand.
Future<void> pumpFrames(WidgetTester tester, {int frames = 8}) async {
  const frame = Duration(milliseconds: 50);
  for (var pumped = 0; pumped < frames; pumped++) {
    await tester.pump(frame);
  }
  for (var more = 0; more < 8 && _drawerMoves(tester); more++) {
    await tester.pump(frame);
  }
  // A frame pumped above can ask for a raster at the size layout just
  // settled on. Left in flight, it lands during whatever real time is left
  // before the capture, which is not the same on every machine.
  await finishPendingPaints(tester);
}

bool _drawerMoves(WidgetTester tester) => tester
    .widgetList<SlideTransition>(
      find.ancestor(
        of: find.byType(GlitchDrawer),
        matching: find.byType(SlideTransition),
      ),
    )
    .any((slide) => slide.position.value != Offset.zero);

/// Done on the system keyboard.
Future<void> pressKeyboardDone(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await pumpFrames(tester);
}

/// A long press on [finder], released.
Future<void> longPress(WidgetTester tester, Finder finder) async {
  final gesture = await tester.startGesture(tester.getCenter(finder));
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
  await gesture.up();
  await pumpFrames(tester, frames: 6);
}

Future<void> pumpScreen(
  WidgetTester tester,
  Widget child, {
  ShellMode mode = ShellMode.mobile,

  /// A component's own frame, or a screen drawn taller than its shell to hold
  /// all of it; left out, the frame is the shell's.
  Size? size,
  ThemeVariant variant = ThemeVariant.dark,
  double scale = 1,
  AppLocale locale = AppLocale.en,
  List<Override> overrides = const [],

  /// The hotspot service the screen reads. Windows has a hotspot and the
  /// machine a test runs on may be one, so a screen draws none unless its test
  /// gives a supported one.
  FakeHotspotService? hotspot,

  /// What About's update row draws; the row reads the release notices and the
  /// stored switch, which sit behind drift streams that would outlive the tree.
  AppUpdateView appUpdate = const AppUpdateView(),

  /// What `appVersionProvider` answers: the version is read once at the
  /// composition root, and a screen that shows it (the phone's ABOUT) needs one.
  /// A test overrides the provider through [overrides] no more than this does.
  String appVersion = '1.0.1',

  /// False for screens holding an indefinite animation such as a progress
  /// spinner, which never lets `pumpAndSettle` finish.
  bool settle = true,

  /// False leaves the vector that stands in for the wordmark and the mascot
  /// until their raster arrives. A golden of that vector passes false.
  bool raster = true,

  /// True for a test that drives an interaction and needs the implicit
  /// animation behind it to land: muted tickers freeze it where it started.
  bool tickersEnabled = false,

  /// The look Reduce motion is held at. The wordmark in every header reads it,
  /// and the stored choice sits behind a drift stream that would outlive the
  /// tree; null leaves the provider to the preferences the test overrides.
  bool? reduceMotion = false,

  /// The look Connect wears (K43); null leaves the provider to the preferences
  /// the test overrides and the shell's default.
  ConnectLookChoice? connectLook,

  /// Puts a `WindowShell` for this device above the app, as production does, so
  /// the shell follows the window; [mode] is then only what the window's size
  /// defaults from.
  ShellMode? windowDevice,
}) async {
  // The platform answers the hold's round trip on a device; a test has none.
  tester.binding.defaultBinaryMessenger.setMockMessageHandler(
    ExternalInputHold.barrierChannel,
    (_) async => null,
  );
  tester.view
    ..physicalSize = size ?? mode.frame
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  // Every locale but the base one is a deferred library, so the switch only
  // lands if it is given a real event loop to load on.
  await tester.runAsync(() async {
    await applyPluralResolvers();
    await LocaleSettings.setLocale(locale);
  });

  final previousLoad = GlitchAnimator.loadRasters;
  GlitchAnimator.loadRasters = raster;
  try {
    await tester.pumpWidget(
      _BlurredShadows(
        child: ProviderScope(
          overrides: [
            // Logs reads the automatic-start table. A screen that names no
            // database gets an empty one, so that read does not open the
            // encrypted file.
            if (!_overrides(overrides, appDatabaseProvider))
              appDatabaseProvider.overrideWith((ref) {
                final database = AppDatabase.inMemory();
                ref.onDispose(database.close);
                return database;
              }),
            appVersionProvider.overrideWithValue(appVersion),
            if (reduceMotion case final look?)
              reduceMotionProvider.overrideWithValue(look),
            if (connectLook case final choice?)
              connectLookChoiceProvider.overrideWithValue(choice),
            hotspotServiceProvider.overrideWith(
              (ref) => hotspot ?? FakeHotspotService(),
            ),
            appUpdateViewProvider.overrideWithValue(appUpdate),
            appUpdateProvider.overrideWith(_QuietAppUpdate.new),
            if (!_overrides(overrides, offUiThreadProvider))
              offUiThreadProvider.overrideWithValue(
                <T>(FutureOr<T> Function() computation) async =>
                    await computation(),
              ),
            ...overrides,
          ],
          child: TranslationProvider(
            child: _WindowedApp(
              device: windowDevice,
              mode: mode,
              builder:
                  (shellMode) => ShellModeScope(
                    mode: shellMode,
                    child: ContainerRegions(
                      child: WindowInFrontScope(
                        child: GlitchToastHost(
                          child: OverlayBackHost(
                            builder:
                                (context, onNavigationNotification) => Consumer(
                                  builder:
                                      (context, ref, _) => MaterialApp(
                                        onNavigationNotification:
                                            onNavigationNotification,

                                        navigatorObservers: [
                                          ref.watch(appRouteObserverProvider),
                                        ],
                                        debugShowCheckedModeBanner: false,
                                        // A desktop shell runs on a desktop platform: a text field
                                        // there draws no touch selection handle under its caret.
                                        // The television runs on Android, where the scroll
                                        // behaviour adds no scrollbar.
                                        theme: glitchTheme(
                                          variant,
                                          scale: shellMode.scaleFor(scale),
                                          density: shellMode.density,
                                        ).copyWith(
                                          platform:
                                              shellMode.isDesktopScope &&
                                                      !shellMode.isTelevision
                                                  ? TargetPlatform.windows
                                                  : TargetPlatform.android,
                                        ),
                                        locale: locale.flutterLocale,
                                        builder:
                                            (context, navigator) =>
                                                GlitchToastLayer(
                                                  child: TvKeyMap(
                                                    enabled:
                                                        shellMode.isTelevision,
                                                    child: navigator!,
                                                  ),
                                                ),
                                        // Muting motion holds seeded artwork at a reproducible frame.
                                        home: TickerMode(
                                          enabled: tickersEnabled,
                                          child: child,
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
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else if (raster && pendingRasterLoads.isNotEmpty) {
      // The first frame already asked for a raster. Install it before any
      // time passes, and do not paint yet: a pump here would start a ticker
      // in time to take the steps below, which a quick decode never does.
      await awaitPendingRasters(
        tester,
        finishedBefore: finishedRasterLoads,
        paint: false,
      );
    }
    if (!settle) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final finishedBefore = finishedRasterLoads;
    final loaded =
        raster
            ? await awaitPendingRasters(tester, finishedBefore: finishedBefore)
            : false;
    // A stepping glitch never goes idle, so precache must not settle while
    // its clock is running.
    final clockRunning =
        loaded && tickersEnabled && _glitchKeepsStepping(tester);
    await precacheVisibleImages(tester, settle: settle && !clockRunning);
  } finally {
    GlitchAnimator.loadRasters = previousLoad;
  }
}

/// True when a visible glitch keeps scheduling frames once its raster is
/// drawn. A held frame and `animate: false` do not.
bool _glitchKeepsStepping(WidgetTester tester) => tester
    .widgetList<GlitchAnimator>(find.byType(GlitchAnimator))
    .any((animator) => animator.animate && animator.heldFrame == null);

/// Decodes the flags of [countryCodes] into the image cache, so a frame that
/// shows them draws them whichever test of the file runs first.
Future<void> preloadFlags(Iterable<String> countryCodes) async {
  for (final code in countryCodes) {
    final decoded = Completer<void>();
    final stream = AssetImage(
      '${CountryFlag.assetDirectory}/$code.png',
    ).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    void finish() {
      if (!decoded.isCompleted) decoded.complete();
      stream.removeListener(listener);
    }

    listener = ImageStreamListener(
      (_, _) => finish(),
      onError: (_, _) => finish(),
    );
    stream.addListener(listener);
    await decoded.future;
  }
}

/// Widget tests never finish decoding an [Image] on their own, so anything
/// backed by an asset golden-renders as its error placeholder without this.
///
/// Resolved through the provider rather than `precacheImage`, which keeps a
/// reference to the element that requested it and asserts once the tree has
/// rebuilt underneath it.
///
/// A wordmark or mascot raster asked for after the screen's first pump — a
/// panel that grew, a rebuild at another size — is awaited here too. Left to
/// the decode's real-time window, it would land on one machine and not on
/// another, and the same golden would draw two ways.
Future<void> precacheVisibleImages(
  WidgetTester tester, {
  required bool settle,
}) async {
  for (var pass = 0; pass < 5; pass++) {
    final finishedBefore = finishedRasterLoads;
    final decoded = await _decodeVisibleImages(tester);
    final rastered = await awaitPendingRasters(
      tester,
      finishedBefore: finishedBefore,
    );
    if (!decoded && !rastered) return;
    if (settle && pendingRasterLoads.isEmpty) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
    if (pendingRasterLoads.isEmpty) return;
  }
}

/// Paints a raster that is still in flight, then any further one that paint
/// asks for. When nothing is in flight this leaves the frame as it stands.
/// Asset images stay with [precacheVisibleImages]. Joining a widget's own
/// image stream here would paint an icon the capture leaves as its placeholder.
Future<void> finishPendingPaints(WidgetTester tester) async {
  for (var pass = 0; pass < 5; pass++) {
    final finishedBefore = finishedRasterLoads;
    final rastered = await awaitPendingRasters(
      tester,
      finishedBefore: finishedBefore,
    );
    if (!rastered || pendingRasterLoads.isEmpty) return;
  }
}

/// Decodes every visible [Image] under an empty configuration, so the decode
/// does not join the stream the widget itself is waiting on. Joining that
/// stream paints an icon the capture leaves as its placeholder. Returns
/// whether any image was found.
Future<bool> _decodeVisibleImages(WidgetTester tester) async {
  final providers =
      find
          .byType(Image)
          .evaluate()
          .map((element) => (element.widget as Image).image)
          .toList();
  if (providers.isEmpty) return false;

  await tester.runAsync(() async {
    for (final provider in providers) {
      final decoded = Completer<void>();
      final stream = provider.resolve(ImageConfiguration.empty);
      late final ImageStreamListener listener;
      void finish() {
        if (!decoded.isCompleted) decoded.complete();
        stream.removeListener(listener);
      }

      listener = ImageStreamListener(
        (_, _) => finish(),
        onError: (_, _) => finish(),
      );
      stream.addListener(listener);
      await decoded.future;
    }
  });
  return true;
}

/// Draws the subtree with real, blurred shadows. The binding turns them off
/// for determinism, and an unblurred shadow is a hard slab the design never
/// draws (F8's toast, the navigation pill). The binding checks the flag is
/// back to its default after the test body, then unmounts the tree: the flag
/// is restored on that unmount, which runs before the check.
class _BlurredShadows extends StatefulWidget {
  const _BlurredShadows({required this.child});

  final Widget child;

  @override
  State<_BlurredShadows> createState() => _BlurredShadowsState();
}

class _BlurredShadowsState extends State<_BlurredShadows> {
  @override
  void initState() {
    super.initState();
    debugDisableShadows = false;
  }

  @override
  void dispose() {
    debugDisableShadows = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The app under a `WindowShell` for [device], as `GlitchApp` stands it, or
/// under [mode] alone where no device is given.
class _WindowedApp extends StatelessWidget {
  const _WindowedApp({
    required this.device,
    required this.mode,
    required this.builder,
  });

  final ShellMode? device;
  final ShellMode mode;
  final Widget Function(ShellMode shellMode) builder;

  @override
  Widget build(BuildContext context) => switch (device) {
    final ShellMode device => WindowShell(
      device: device,
      builder: (context, shellMode) => builder(shellMode),
    ),
    null => builder(mode),
  };
}

bool _overrides(List<Override> overrides, Object provider) {
  for (final override in overrides) {
    if (override.origin == provider) return true;
  }
  return false;
}

/// Pins Connect to [choice] whatever the shell's default.
Override connectLookOverride(ConnectLookChoice choice) =>
    connectLookChoiceProvider.overrideWithValue(choice);

/// Pins Connect to Power Comet whatever the shell's default, for a test of its
/// frames to pass among the overrides.
final powerCometChoice = connectLookChoiceProvider.overrideWithValue(
  ConnectLookChoice.powerComet,
);

/// Pumps while work on an isolate comes back, such as a subscription's answer
/// being read: the test's own clock does not run it.
Future<void> pumpThroughWorkers(WidgetTester tester) async {
  for (var turn = 0; turn < 10; turn++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await pumpFrames(tester, frames: 3);
  }
}
