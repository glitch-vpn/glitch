// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../layout/container_regions.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_body_swaps.dart';
import 'glitch_container_header.dart';
import 'glitch_container_motion.dart';
import 'glitch_dialog.dart';
import 'glitch_drawer.dart';
import 'glitch_field.dart' show EditedField;
import 'glitch_sheet.dart';
import 'held_key_filter.dart';
import 'keyboard_settle_guard.dart';
import '../../i18n/translations.g.dart';
import 'own_route.dart';

/// What a sheet and a drawer both hold, so a caller describes its content once
/// and the shell decides the container.
class GlitchPanelContent {
  const GlitchPanelContent({
    required this.title,
    required Widget this.body,
    this.icon,
    this.iconColor,
    this.onBack,
    this.holdsChoice,
    this.footer,
    this.footerWhenShort,
    this.bodyKey,
    this.focusesField = true,
    this.onRefresh,
    this.actions,
    this.inputHeld = false,
    this.onInputTransitionEnded,
  }) : slivers = null;

  /// A panel whose body builds lazily, such as a long list: [slivers] scroll
  /// as the container's one scroll, so only the rows in view are built.
  const GlitchPanelContent.slivers({
    required this.title,
    required List<Widget> this.slivers,
    this.icon,
    this.iconColor,
    this.onBack,
    this.holdsChoice,
    this.footer,
    this.bodyKey,
    this.focusesField = true,
    this.onRefresh,
    this.actions,
    this.inputHeld = false,
    this.onInputTransitionEnded,
  }) : body = null,
       footerWhenShort = null;

  final String title;

  /// Exactly one of [body] and [slivers] is set.
  final Widget? body;
  final List<Widget>? slivers;

  /// A sheet's own glyph; a drawer has none.
  final IconData? icon;
  final Color? iconColor;

  /// Returns to the step before: ← in the header, and the system's Back. Null on
  /// a first step, where Back closes the panel. The scrim, a swipe, × and Esc
  /// close the whole from any step.
  final VoidCallback? onBack;

  /// Whether closing the panel now would lose an answer or a choice of the
  /// person's: one typed, made on an earlier step, or picked and not applied yet.
  /// A step that is only a place one walked to, such as one provider's servers,
  /// says false. Null leaves it to the panel's close guard and the fields edited
  /// in it; under [onBack] null counts as holding one.
  final bool? holdsChoice;
  final Widget? footer;

  /// What ends the body's scroll on a sheet too short to pin its header, and
  /// takes the pinned [footer]'s place there; null leaves the footer pinned. For
  /// a body whose field needs that room more than the actions do (K7).
  final Widget? footerWhenShort;

  /// A sheet crossfades when this changes; a drawer swaps at once. Either
  /// starts the new body's scroll over, and returns to an earlier one where it
  /// was left, so each step of a panel has a key of its own.
  final Object? bodyKey;

  /// Whether focus starts on the body's first field. False for a panel whose
  /// frames draw its search at rest, which takes focus only when tapped.
  final bool focusesField;

  /// What a pull down from the top of a sheet's body does; the drawer is
  /// not pulled, and a panel with no such action leaves this null.
  final Future<void> Function()? onRefresh;

  /// Icon buttons the content puts in the header, before the close button.
  final Widget? actions;

  /// The panel takes no pointer or key input: what it shows arrived from
  /// outside a moment ago (`ExternalInputHold`). A key still down when this ends
  /// does nothing until it is pressed again.
  final bool inputHeld;

  /// Runs once the container's transition has ended while [inputHeld], or at
  /// once when none is running, so the hold can count its guard from there.
  final VoidCallback? onInputTransitionEnded;

  GlitchPanelContent withInputHeld(
    bool held, {
    required VoidCallback onTransitionEnded,
  }) =>
      body != null
          ? GlitchPanelContent(
            title: title,
            body: body!,
            icon: icon,
            iconColor: iconColor,
            onBack: onBack,
            holdsChoice: holdsChoice,
            footer: footer,
            footerWhenShort: footerWhenShort,
            bodyKey: bodyKey,
            focusesField: focusesField,
            onRefresh: onRefresh,
            actions: actions,
            inputHeld: held,
            onInputTransitionEnded: onTransitionEnded,
          )
          : GlitchPanelContent.slivers(
            title: title,
            slivers: slivers!,
            icon: icon,
            iconColor: iconColor,
            onBack: onBack,
            holdsChoice: holdsChoice,
            footer: footer,
            bodyKey: bodyKey,
            focusesField: focusesField,
            onRefresh: onRefresh,
            actions: actions,
            inputHeld: held,
            onInputTransitionEnded: onTransitionEnded,
          );
}

typedef GlitchPanelBuilder = GlitchPanelContent Function(BuildContext context);

/// Shows a sheet on the phone and a drawer on the desktop, the container the
/// shell draws for reading, a form, a choice and steps. [mode] is the shell's:
/// `core/ui` never reads it.
///
/// A panel whose title, body or footer follow state of the caller's own, such as
/// a stepper, passes it as [rebuildOn]: the builder runs again whenever it
/// notifies.
///
/// [onOpened] runs only once the panel has replaced its predecessor, before
/// the first frame. A request waiting for Discard may never get that far.
/// A panel's content stays on screen while the route animates out, so what it
/// holds goes in two steps. [onClosed] runs when the panel closes, or at once
/// when it never opened: it ends what must not outlast the close, such as an
/// open link. [onGone] runs after [onClosed], once the route has finished
/// leaving: it frees what the content was still drawing.
Future<T?> showGlitchPanel<T>(
  BuildContext context, {
  required ShellMode mode,
  required GlitchPanelBuilder builder,
  Listenable? rebuildOn,
  VoidCallback? onOpened,
  VoidCallback? onClosed,
  VoidCallback? onGone,
}) =>
    mode.isWide
        ? showGlitchDrawer<T>(
          context,
          builder: builder,
          rebuildOn: rebuildOn,
          onOpened: onOpened,
          onClosed: onClosed,
          onGone: onGone,
        )
        : showGlitchSheet<T>(
          context,
          builder: builder,
          rebuildOn: rebuildOn,
          onOpened: onOpened,
          onClosed: onClosed,
          onGone: onGone,
        );

/// F6. A phone's sheet has no ×: it closes by swipe, back or the scrim.
/// [overDrawer] lets it rise over an open drawer instead of closing it: the one
/// exception to a panel at a time, for a choice that belongs to that drawer, as
/// the notification centre's filter does. A sheet that is open is still closed.
Future<T?> showGlitchSheet<T>(
  BuildContext context, {
  required GlitchPanelBuilder builder,
  bool showClose = false,
  bool overDrawer = false,
  Listenable? rebuildOn,
  VoidCallback? onOpened,
  VoidCallback? onClosed,
  VoidCallback? onGone,
}) => _pushPanel(
  context,
  _SheetRoute<T>(
    builder: builder,
    rebuildOn: rebuildOn,
    showClose: showClose,
    reducedMotion: MediaQuery.disableAnimationsOf(context),
  ),
  onOpened: onOpened,
  onClosed: onClosed,
  onGone: onGone,
  keepsDrawerOpen: overDrawer,
);

/// F12. [fullWidth] lets the panel take the whole region's width instead of
/// the drawer's own, for the phone's notification centre under its top bar.
Future<T?> showGlitchDrawer<T>(
  BuildContext context, {
  required GlitchPanelBuilder builder,
  bool fullWidth = false,
  Listenable? rebuildOn,
  VoidCallback? onOpened,
  VoidCallback? onClosed,
  VoidCallback? onGone,
}) => _pushPanel(
  context,
  _DrawerRoute<T>(
    builder: builder,
    fullWidth: fullWidth,
    rebuildOn: rebuildOn,
    reducedMotion: MediaQuery.disableAnimationsOf(context),
    regions: ContainerRegions.maybeOf(context),
  ),
  onOpened: onOpened,
  onClosed: onClosed,
  onGone: onGone,
);

/// F13: resolves true when the verb was chosen, false for Cancel, Esc and back.
/// A tap on the scrim does nothing, except for a dialog that [scrimCancels]:
/// news that asks nothing, where leaving is the same as Later.
Future<bool> showGlitchDialog(
  BuildContext context, {
  required String title,
  required String cancel,
  required String verb,
  required ShellMode mode,
  IconData? icon,
  String? body,
  GlitchDialogScope? scope,
  Widget? content,
  bool scrimCancels = false,
  GlitchDialogTone tone = GlitchDialogTone.destructive,
}) async {
  final confirmed = await showGlitchDialogWidget<bool>(
    context,
    mode: mode,
    scrimCancels: scrimCancels,
    child: GlitchDialog(
      title: title,
      cancel: cancel,
      verb: verb,
      icon: icon,
      body: body,
      scope: scope,
      content: content,
      tone: tone,
      desktop: mode.isDesktopScope,
      tablet: mode == ShellMode.tablet,
    ),
  );
  return confirmed ?? false;
}

/// F13 route hosting a stateful dialog widget (such as the multi-step
/// self-update window) with the standard scrim, Esc handling and motion.
Future<T?> showGlitchDialogWidget<T>(
  BuildContext context, {
  required Widget child,
  required ShellMode mode,
  bool scrimCancels = false,
}) => Navigator.of(context).push<T>(
  _DialogRoute<T>(
    card: child,
    desktop: mode.isDesktopScope,
    scrimCancels: scrimCancels,
    regions: ContainerRegions.maybeOf(context),
    reducedMotion: MediaQuery.disableAnimationsOf(context),
  ),
);

/// Asks an open sheet or drawer to close, through its own guard, and answers
/// whether none is left.
Future<bool> closeOpenPanel(BuildContext context) async {
  final panel = _openPanel(Navigator.of(context));
  if (panel == null) return true;
  return panel.closeForReplacement();
}

_PanelRoute<dynamic>? _openPanel(NavigatorState navigator) {
  final top = topRoute(navigator);
  if (top is _PanelRoute<dynamic>) return top;
  // A close question covers the panel while more requests can arrive.
  if (top is! _DialogRoute<dynamic>) return null;
  return _openContainers
      .whereType<_PanelRoute<dynamic>>()
      .where((panel) => panel.navigator == navigator && panel._closing != null)
      .lastOrNull;
}

/// Answers whether the app's first page is what the person sees, for something
/// tapped outside it. A panel with nothing of theirs in it closes. Whatever else
/// stands over the page is never asked to, since that would answer, stop or
/// discard for them: it is waited for, up to [limit]. False once the time is out,
/// or where something else opened in its place. [isInUse] tells of work a panel
/// does not show.
Future<bool> waitForFirstPage(
  BuildContext context, {
  required bool Function() isInUse,
  required Duration limit,
}) async {
  final navigator = Navigator.of(context);
  final openAtTheTap = {..._openContainers};
  final expired = Completer<void>();
  final expiry = Timer(limit, expired.complete);
  try {
    var waited = false;
    while (true) {
      final top = topRoute(navigator);
      if (top == null || top.isFirst) {
        if (!waited) return true;
        // What closed it may open the next container in the same turn.
        await WidgetsBinding.instance.endOfFrame;
        return navigator.mounted && (topRoute(navigator)?.isFirst ?? false);
      }
      if (waited &&
          top is _ContainerRoute<dynamic> &&
          !openAtTheTap.contains(top)) {
        return false;
      }
      if (!waited &&
          top is _PanelRoute<dynamic> &&
          !top.holdsInput &&
          !isInUse()) {
        navigator.pop();
        continue;
      }
      waited = true;
      await Future.any([top.popped, expired.future]);
      if (expired.isCompleted || !navigator.mounted) return false;
    }
  } finally {
    expiry.cancel();
  }
}

/// What the person has begun in what stands over the app's first page. [stands]:
/// an answer or a choice in a panel, a question that waits, a screen that runs
/// or asks before it closes. [choice]: a panel says that it holds one. [text]: a
/// field holds another text than the one it opened with.
({bool stands, bool choice, bool text}) workBegun(BuildContext context) {
  final navigator = Navigator.of(context);
  final top = topRoute(navigator);
  final open = [
    for (final container in _openContainers)
      if (container.isActive && container.navigator == navigator) container,
  ];
  final page =
      top is ModalRoute<dynamic> &&
              top is! _ContainerRoute<dynamic> &&
              !top.isFirst
          ? top
          : null;
  final text =
      open.any(_holdsEditedText) || (page != null && _holdsEditedText(page));
  return (
    stands:
        text ||
        open.any((container) => container.holdsInput) ||
        page?.popDisposition == RoutePopDisposition.doNotPop,
    choice: open.whereType<_PanelRoute<dynamic>>().any(
      (panel) => panel._shown?.holdsChoice ?? false,
    ),
    text: text,
  );
}

/// Whether a field of [route] holds another text than the one it opened with.
bool _holdsEditedText(ModalRoute<dynamic> route) {
  var holds = false;
  void visit(Element element) {
    if (holds) return;
    if (element case StatefulElement(state: final EditedField field)) {
      holds = field.isEdited;
    }
    element.visitChildElements(visit);
  }

  route.subtreeContext?.visitChildElements(visit);
  return holds;
}

/// What is shown over everything else in [navigator].
Route<dynamic>? topRoute(NavigatorState navigator) {
  Route<dynamic>? top;
  navigator.popUntil((candidate) {
    top = candidate;
    return true;
  });
  return top;
}

/// One sheet or drawer at a time: opening one while another is up asks the
/// first to close, through its own guard, and goes ahead only when it does. A
/// drawer that closes for another one stays drawn until that one covers it,
/// whether it closes here or the caller has just closed it.
/// Resolves null when the first one stays, after [onClosed] and [onGone] have
/// run for a panel that never opened.
Future<T?> _pushPanel<T>(
  BuildContext context,
  _PanelRoute<T> route, {
  VoidCallback? onOpened,
  VoidCallback? onClosed,
  VoidCallback? onGone,
  bool keepsDrawerOpen = false,
}) async {
  final navigator = Navigator.of(context);
  final open = _openPanel(navigator);
  if (open != null && !(keepsDrawerOpen && open is _DrawerRoute<dynamic>)) {
    if (!await open.closeForReplacement() || !navigator.mounted) {
      onClosed?.call();
      onGone?.call();
      return null;
    }
  }
  if (route is _DrawerRoute<T>) route._openOverClosed(navigator);
  final closed = navigator.push<T>(route).whenComplete(() => onClosed?.call());
  onOpened?.call();
  if (onGone != null) {
    unawaited(Future.wait<T?>([closed, route.completed]).whenComplete(onGone));
  }
  return closed;
}

// The containers that are up, so that a tap shield stands down for a container
// the pick opened, such as a confirmation over a closing sheet.
final _openContainers = <_ContainerRoute<Object?>>{};

abstract class _ContainerRoute<T> extends PopupRoute<T> {
  _ContainerRoute({required this.reducedMotion});

  final bool reducedMotion;

  /// Whether closing it would ask first or lose something.
  bool get holdsInput;

  /// The window's regions where a shell has inset them, and the one this
  /// container's scrim covers; both null where it covers the whole window.
  ContainerRegionsState? get regions => null;
  ContainerRegion? get region => null;

  // The scrim is the container's own, drawn inside the page so that it can stop
  // short of the window's chrome and follow the container's motion.
  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  // The default barrier takes every pointer in the window, which would shut
  // the chrome a drawer and a dialog leave live.
  @override
  Widget buildModalBarrier() => const SizedBox.shrink();

  @override
  void install() {
    super.install();
    _openContainers.add(this);
  }

  @override
  void dispose() {
    _openContainers.remove(this);
    super.dispose();
  }

  // A closing container ignores pointers and its barrier is empty, so a tap
  // reaches what lies under it. The second tap of a double tap would land on
  // the button the pick uncovered; the region its scrim covered takes no
  // press until a double tap's time has passed since the pop.
  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    if (popped) _raiseTapShield();
    return popped;
  }

  void _raiseTapShield() {
    final navigator = this.navigator;
    final overlay = navigator?.overlay;
    if (navigator == null || overlay == null) return;

    final region = this.region;
    OverlayEntry? entry;
    entry = OverlayEntry(
      builder: (_) {
        final shield = _TapShield(
          absorbing:
              () =>
                  !_openContainers.any(
                    (container) =>
                        container.isActive && container.navigator == navigator,
                  ),
          onDone: () {
            entry?.remove();
            entry?.dispose();
            entry = null;
          },
        );
        return region == null
            ? shield
            : ContainerRegionFrame(region: region, child: shield);
      },
    );
    overlay.insert(entry!);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

/// A replacement panel waits for the answer. A swipe can spring back as
/// soon as the question opens. Without [confirm] a held close is refused.
class GlitchPanelExitGuard extends StatelessWidget {
  const GlitchPanelExitGuard({
    required this.canPop,
    required this.confirm,
    required this.child,
    super.key,
  });

  final bool canPop;
  final Future<bool> Function(BuildContext)? confirm;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: canPop,
    onPopInvokedWithResult: (didPop, _) {
      final ask = confirm;
      if (didPop || canPop || ask == null) return;
      final panel = ModalRoute.of(context) as _PanelRoute<dynamic>;
      panel._confirmClose(context, ask);
    },
    child: child,
  );
}

abstract class _PanelRoute<T> extends _ContainerRoute<T>
    implements SteppedRoute {
  _PanelRoute({
    required this.builder,
    required this.rebuildOn,
    required super.reducedMotion,
  });

  final GlitchPanelBuilder builder;
  final Listenable? rebuildOn;

  GlitchPanelContent? _shown;
  final _stepBack = _StepBack();
  final _guards = <PopEntry<Object?>>{};
  final _stepScrolls = _StepScrolls();
  bool _closesWhole = false;
  Future<void>? _closing;
  int _replacement = 0;

  /// Whether the panel is where a tap would look for its buttons: false while it
  /// is still on its way there, and once it leaves.
  final _stands = ValueNotifier<bool>(false);

  @override
  void install() {
    super.install();
    super.registerPopEntry(_stepBack);
    watchStanding();
  }

  @override
  void registerPopEntry(PopEntry<Object?> popEntry) {
    _guards.add(popEntry);
    super.registerPopEntry(popEntry);
  }

  @override
  void unregisterPopEntry(PopEntry<Object?> popEntry) {
    _guards.remove(popEntry);
    super.unregisterPopEntry(popEntry);
  }

  @override
  bool get asksBeforeClosing =>
      _guards.any((guard) => !guard.canPopNotifier.value);

  @protected
  void watchStanding() => animation!.addStatusListener(
    (status) => _stands.value = status == AnimationStatus.completed,
  );

  @override
  void dispose() {
    _stands.dispose();
    _stepBack.canPopNotifier.dispose();
    _stepScrolls.dispose();
    super.dispose();
  }

  GlitchPanelContent _show(BuildContext context) {
    final content = _shown = builder(context);
    _stepScrolls.show(content.bodyKey);
    _holdBackForStep();
    return content;
  }

  void _holdBackForStep() =>
      _stepBack.canPopNotifier.value = _closesWhole || _shown?.onBack == null;

  // A step's Back is the step's alone: a guard inside the panel is about the
  // whole closing, and is not told.
  @override
  void onPopInvokedWithResult(bool didPop, T? result) {
    if (!didPop && !_stepBack.canPopNotifier.value) {
      _shown?.onBack?.call();
      return;
    }
    super.onPopInvokedWithResult(didPop, result);
  }

  @override
  Future<void> askToClose() async {
    _closesWhole = true;
    _holdBackForStep();
    try {
      await navigator?.maybePop();
    } finally {
      _closesWhole = false;
      if (isActive) _holdBackForStep();
    }
  }

  void _confirmClose(
    BuildContext context,
    Future<bool> Function(BuildContext) ask,
  ) {
    _closing ??= ask(context)
        .then((confirmed) {
          if (confirmed && context.mounted) closeOwnRoute(context);
        })
        .whenComplete(() => _closing = null);
  }

  Future<bool> closeForReplacement() async {
    final request = ++_replacement;
    if (_closing == null) await askToClose();
    // maybePop reports the veto before the person answers the guard.
    if (_closing case final closing?) await closing;
    return request == _replacement && !isActive;
  }

  /// By the panel's own word. Where the panel does not say, its close guard, ←
  /// and an edited field do. One that nobody has seen yet is kept too.
  @override
  bool get holdsInput {
    final shown = _shown;
    if (shown == null) return true;
    return shown.holdsChoice ??
        (popDisposition == RoutePopDisposition.doNotPop ||
            shown.onBack != null ||
            _holdsEditedText(this));
  }
}

/// Holds the route's pop while the panel shows a step with one before it, which
/// also tells Android's predictive gesture that the app takes Back.
class _StepBack implements PopEntry<Object?> {
  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier<bool>(true);

  @override
  void onPopInvoked(bool didPop) {}

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {}
}

/// The scroll of the step a panel shows and of the ones it came through, by their
/// `bodyKey`. A return gets a controller of its own at the offset the step was
/// left at, since the body that fades out may still hold the one before.
class _StepScrolls {
  final _path = <({Object? bodyKey, ScrollController controller})>[];
  final _offsets = <Object?, double>{};
  final _retired = <ScrollController>[];

  ScrollController get shown => _path.last.controller;

  void show(Object? bodyKey) {
    if (_path.isNotEmpty) {
      final (bodyKey: leaving, :controller) = _path.last;
      if (leaving == bodyKey) return;
      _offsets[leaving] = controller.hasClients ? controller.offset : 0;
    }
    final before = _path.indexWhere((step) => step.bodyKey == bodyKey);
    if (before >= 0) {
      _retired.addAll([for (final step in _path.skip(before)) step.controller]);
      _path.removeRange(before, _path.length);
    }
    _path.add((
      bodyKey: bodyKey,
      controller: ScrollController(
        initialScrollOffset: before < 0 ? 0 : _offsets[bodyKey] ?? 0,
      ),
    ));
  }

  void dispose() {
    for (final step in _path) {
      step.controller.dispose();
    }
    for (final controller in _retired) {
      controller.dispose();
    }
  }
}

class _PanelContentBuilder extends StatelessWidget {
  const _PanelContentBuilder({
    required this.builder,
    required this.rebuildOn,
    required this.panel,
  });

  final GlitchPanelBuilder builder;
  final Listenable? rebuildOn;
  final Widget Function(GlitchPanelContent content) panel;

  Widget _held(GlitchPanelContent content) => _InputTransitionWatch(
    active: content.inputHeld,
    onTransitionEnded: content.onInputTransitionEnded,
    child: IgnorePointer(
      ignoring: content.inputHeld,
      child: ExcludeFocus(
        excluding: content.inputHeld,
        child: GlitchInputHeldScope(
          held: content.inputHeld,
          child: InputHoldKeyFilter(
            inputHeld: content.inputHeld,
            child: panel(content),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) =>
      rebuildOn == null
          ? Builder(builder: (context) => _held(builder(context)))
          : ListenableBuilder(
            listenable: rebuildOn!,
            builder: (context, _) => _held(builder(context)),
          );
}

/// Closes the container on Esc. The key reaches it from wherever focus is
/// inside the panel, which `GlitchInitialFocus` makes certain of.
class _CloseOnEscape extends StatelessWidget {
  const _CloseOnEscape({required this.onEscape, required this.child});

  final VoidCallback onEscape;
  final Widget child;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {const SingleActivator(LogicalKeyboardKey.escape): onEscape},
    child: child,
  );
}

class _Scrim extends StatelessWidget {
  const _Scrim({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    // A node of its own, or the whole route would be named and pressed as it.
    container: true,
    label: onTap == null ? null : context.t.accessibility.close,
    onTap: onTap,
    onDismiss: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: ColoredBox(
        color: context.tokens.colors.overlay,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

// ---------------------------------------------------------------- sheet

/// Absorbs pointers over its region for [kDoubleTapTimeout], unless the
/// container that opened meanwhile is the one to take them.
class _TapShield extends StatefulWidget {
  const _TapShield({required this.absorbing, required this.onDone});

  final bool Function() absorbing;
  final VoidCallback onDone;

  @override
  State<_TapShield> createState() => _TapShieldState();
}

class _TapShieldState extends State<_TapShield>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: kDoubleTapTimeout,
    // A double tap takes as long with reduced motion as without.
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((status) {
    if (status == AnimationStatus.completed) widget.onDone();
  });

  @override
  void initState() {
    super.initState();
    _hold.forward();
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SizedBox.expand(child: _TapShieldBox(absorbing: widget.absorbing));
}

class _TapShieldBox extends LeafRenderObjectWidget {
  const _TapShieldBox({required this.absorbing});

  final bool Function() absorbing;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTapShield(absorbing);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTapShield).absorbing = absorbing;
  }
}

class _RenderTapShield extends RenderBox {
  _RenderTapShield(this.absorbing);

  bool Function() absorbing;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => absorbing();
}

class _SheetRoute<T> extends _PanelRoute<T> {
  _SheetRoute({
    required super.builder,
    required super.rebuildOn,
    required super.reducedMotion,
    required this.showClose,
  });

  final bool showClose;

  @override
  Duration get transitionDuration =>
      reducedMotion
          ? GlitchMotion.reducedDuration
          : GlitchContainerMotion.sheetIn;

  @override
  Duration get reverseTransitionDuration =>
      reducedMotion
          ? GlitchMotion.reducedDuration
          : GlitchContainerMotion.sheetOut;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _SheetPage(
    animation: animation,
    reducedMotion: reducedMotion,
    builder: _show,
    bodyScroll: () => _stepScrolls.shown,
    rebuildOn: rebuildOn,
    showClose: showClose,
  );
}

class _SheetPage extends StatefulWidget {
  const _SheetPage({
    required this.animation,
    required this.reducedMotion,
    required this.builder,
    required this.bodyScroll,
    required this.rebuildOn,
    required this.showClose,
  });

  static const maxHeightShare = 0.8;

  final Animation<double> animation;
  final bool reducedMotion;
  final GlitchPanelBuilder builder;

  /// The scroll of the step [builder] has just built.
  final ScrollController Function() bodyScroll;
  final Listenable? rebuildOn;
  final bool showClose;

  @override
  State<_SheetPage> createState() => _SheetPageState();
}

class _SheetPageState extends State<_SheetPage>
    with SingleTickerProviderStateMixin {
  final _panelKey = GlobalKey();

  /// How far a swipe has pulled the panel down, in logical pixels.
  final _pulled = ValueNotifier<double>(0);
  late final AnimationController _settle;
  late final CurvedAnimation _curved;
  late final GlitchSheetDrag _drag = GlitchSheetDrag(
    onStart: _dragStart,
    onUpdate: _dragUpdate,
    onEnd: _dragEnd,
  );

  double _panelHeight = 1;
  double _settleFrom = 0;

  @override
  void initState() {
    super.initState();
    _settle = AnimationController(
      vsync: this,
      duration: GlitchContainerMotion.sheetSettle,
    )..addListener(_settleStep);
    _curved = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _curved.dispose();
    _settle.dispose();
    _pulled.dispose();
    super.dispose();
  }

  void _dragStart(DragStartDetails details) {
    _settle.stop();
    _panelHeight = _panelKey.currentContext?.size?.height ?? 1;
  }

  void _dragUpdate(DragUpdateDetails details) {
    _pulled.value = (_pulled.value + (details.primaryDelta ?? 0)).clamp(
      0,
      _panelHeight,
    );
  }

  Future<void> _dragEnd(DragEndDetails details) async {
    final leaves =
        _pulled.value >
            _panelHeight * GlitchContainerMotion.swipeDismissShare ||
        (details.primaryVelocity ?? 0) >
            GlitchContainerMotion.swipeDismissVelocity;

    // The route's own exit carries on from where the finger left the panel, so
    // there is nothing to animate here when it leaves. A `PopScope` may take the
    // close over, so the exit having begun is what says whether the route went.
    if (leaves) await askOwnRouteToClose(context);
    if (!mounted || !widget.animation.status.isForwardOrCompleted) return;

    // Back to rest: a release short of the threshold, or a close that something
    // held, such as a question about unfinished work.
    _settleFrom = _pulled.value;
    _settle
      ..reset()
      ..forward();
  }

  void _settleStep() {
    _pulled.value = _settleFrom * (1 - Curves.easeOut.transform(_settle.value));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    final panel = AnimatedBuilder(
      animation: Listenable.merge([_curved, _pulled]),
      builder:
          (context, child) =>
              widget.reducedMotion
                  ? Opacity(opacity: _curved.value, child: child)
                  : FractionalTranslation(
                    translation: Offset(0, 1 - _curved.value),
                    child: Transform.translate(
                      offset: Offset(0, _pulled.value),
                      child: child,
                    ),
                  ),
      // A tap on the panel's empty parts is the panel's, not the scrim's.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () {},
        child: KeyboardSettleGuard(
          child: GlitchSheetDragScope(
            drag: _drag,
            child: KeyedSubtree(
              key: _panelKey,
              child: _PanelContentBuilder(
                builder: widget.builder,
                rebuildOn: widget.rebuildOn,
                panel:
                    (content) => GlitchSheet(
                      title: content.title,
                      body: content.body,
                      slivers: content.slivers,
                      icon: content.icon,
                      iconColor: content.iconColor,
                      onBack: content.onBack,
                      footer: content.footer,
                      footerWhenShort: content.footerWhenShort,
                      showClose: widget.showClose,
                      bodyKey: content.bodyKey,
                      focusesField: content.focusesField,
                      onRefresh: content.onRefresh,
                      actions: content.actions,
                      scrollController: widget.bodyScroll(),
                    ),
              ),
            ),
          ),
        ),
      ),
    );

    return _CloseOnEscape(
      onEscape: () => askOwnRouteToClose(context),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_curved, _pulled]),
              builder:
                  (context, child) => Opacity(
                    opacity:
                        _curved.value *
                        (1 - _pulled.value / _panelHeight).clamp(0, 1),
                    child: child,
                  ),
              child: _Scrim(onTap: () => askOwnRouteToClose(context)),
            ),
          ),
          _InsetAvoider(
            maxWidth: GlitchSheet.maxWidth * scale,
            maxHeightShare: _SheetPage.maxHeightShare,
            child: panel,
          ),
        ],
      ),
    );
  }
}

/// Seats a sheet's panel on the keyboard and below the status bar. It rebuilds
/// with every frame of the keyboard's climb, so it holds nothing but the layout
/// around [child], which it is given built: the content is not rebuilt by it.
class _InsetAvoider extends StatelessWidget {
  const _InsetAvoider({
    required this.maxWidth,
    required this.maxHeightShare,
    required this.child,
  });

  final double maxWidth;
  final double maxHeightShare;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final statusBarHeight = MediaQuery.viewPaddingOf(context).top;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = math.min(
          constraints.maxHeight * maxHeightShare,
          math.max(
            0.0,
            constraints.maxHeight - keyboardHeight - statusBarHeight,
          ),
        );

        return Padding(
          padding: EdgeInsets.only(bottom: keyboardHeight),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth,
                maxHeight: maxHeight,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

// --------------------------------------------------------------- drawer

class _DrawerRoute<T> extends _PanelRoute<T> {
  _DrawerRoute({
    required super.builder,
    required super.rebuildOn,
    required super.reducedMotion,
    required this.regions,
    required this.fullWidth,
  });

  @override
  final ContainerRegionsState? regions;
  final bool fullWidth;

  @override
  ContainerRegion get region => ContainerRegion.drawer;

  /// Where the panel is, 0 beyond the edge to 1 in its place; its opacity with
  /// reduced motion. The route's own animation is the dimming's, which outlives
  /// the panel on the way out, so the route is there until both are gone.
  late final AnimationController _panel;

  /// The dimming as drawn: none while the drawer under this one still dims the
  /// page for both.
  final _dimming = ProxyAnimation(kAlwaysDismissedAnimation);

  /// The drawer this one was opened from. It has closed, and stays drawn until
  /// this one has covered it.
  _DrawerRoute<dynamic>? _under;

  /// The speeds this drawer takes over from one that was leaving.
  double _panelSpeed = 0;
  double _scrimSpeed = 0;

  bool _leaving = false;

  bool get _isDrawn => _openContainers.contains(this);

  @override
  void install() {
    _panel = AnimationController(vsync: navigator!);
    super.install();
    regions?.opened(ContainerKind.drawer);
    _panel
      ..addListener(_reportProgress)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _cover();
      });
  }

  @override
  void watchStanding() => _panel.addListener(
    () =>
        _stands.value =
            !_leaving && _panel.value >= GlitchContainerMotion.drawerStands,
  );

  @override
  void dispose() {
    _panel.dispose();
    regions?.closed(ContainerKind.drawer);
    regions?.drawerGone(this);
    super.dispose();
  }

  @override
  TickerFuture didPush() {
    if (_under case final under?) {
      under._standUnder();
    } else {
      _takeOver();
      _dimming.parent = controller;
    }
    final opening = super.didPush();
    _panel.animateWith(_panelMotion(to: 1, speed: _panelSpeed));
    _reportProgress();
    return opening;
  }

  // Runs for a pop and for a route removed from the middle of the stack alike.
  @override
  void didComplete(T? result) {
    super.didComplete(result);
    _leave();
  }

  /// Comes over the drawer that has closed and not moved yet, so closed for this
  /// one: a press of the person's own finds it already on its way.
  void _openOverClosed(NavigatorState navigator) {
    _under =
        _openContainers
            .whereType<_DrawerRoute<dynamic>>()
            .where(
              (drawer) =>
                  drawer._leaving &&
                  drawer.navigator == navigator &&
                  drawer._panel.lastElapsedDuration == Duration.zero,
            )
            .lastOrNull;
  }

  /// Starts from where the drawers on their way out are, and takes them away:
  /// the panel from the farthest in, the dimming from the one that dims.
  void _takeOver() {
    final leaving =
        _openContainers
            .whereType<_DrawerRoute<dynamic>>()
            .where((drawer) => drawer._leaving && drawer.navigator == navigator)
            .toList();
    if (leaving.isEmpty) return;

    final panel = leaving.reduce(
      (one, other) => other._panel.value > one._panel.value ? other : one,
    );
    final scrim = leaving.reduce(
      (one, other) => other._dimming.value > one._dimming.value ? other : one,
    );
    _panelSpeed = panel._panel.velocity;
    _panel.value = panel._panel.value;
    _scrimSpeed = scrim.controller!.velocity;
    controller!.value = scrim._dimming.value;
    for (final drawer in leaving) {
      drawer._drop();
    }
  }

  /// Keeps this closed drawer drawn, going on to its place, under one that opens
  /// over it.
  void _standUnder() {
    if (!_isDrawn) return;
    _under?._standUnder();
    _leaving = false;
    // Backwards by its status alone, so that the route takes no input.
    controller!.animateBackWith(
      _Unending(_scrimMotion(to: 1, speed: controller!.velocity)),
    );
    _panel.animateWith(_panelMotion(to: 1, speed: _panel.velocity));
    _reportProgress();
  }

  void _leave() {
    if (_leaving || !_isDrawn) return;
    _leaving = true;
    _panel.animateBackWith(_panelMotion(to: 0, speed: _panel.velocity));
    _reportProgress();
    _under?._leaveFromUnder();
  }

  void _leaveFromUnder() {
    if (!_isDrawn) return;
    controller!.animateBackWith(
      _scrimMotion(to: 0, speed: controller!.velocity),
    );
    _leave();
  }

  /// This drawer has come: the one under it goes, and the dimming is its own.
  void _cover() {
    final under = _under;
    if (under == null) return;
    _under = null;
    _dimming.parent = controller;
    under._drop();
  }

  /// Ends the route at once: its controller at nothing finishes it.
  void _drop() {
    if (!_isDrawn) return;
    _under?._drop();
    _leaving = false;
    regions?.drawerGone(this);
    _panel
      ..removeListener(_reportProgress)
      ..stop();
    controller!.value = 0;
  }

  // With reduced motion what stands beside the panel takes its room at once.
  void _reportProgress() => regions?.drawerMoved(
    this,
    reducedMotion ? (_leaving ? 0 : 1) : _panel.value,
  );

  Simulation _panelMotion({required double to, double speed = 0}) =>
      reducedMotion
          ? _Fade(from: _panel.value, to: to)
          : to == 0
          ? _PastTheEdge(from: _panel.value, speed: speed)
          : _settling(
            GlitchContainerMotion.drawerIn,
            from: _panel.value,
            to: to,
            speed: speed,
            // Within a pixel of its place.
            rest: 1 / GlitchDrawer.width,
          );

  Simulation _scrimMotion({required double to, double speed = 0}) =>
      reducedMotion
          ? _Fade(from: controller!.value, to: to)
          : _settling(
            to == 0
                ? GlitchContainerMotion.drawerScrimOut
                : GlitchContainerMotion.drawerScrimIn,
            from: controller!.value,
            to: to,
            speed: speed,
            rest: GlitchContainerMotion.drawerScrimRest,
          );

  static Simulation _settling(
    SpringDescription spring, {
    required double from,
    required double to,
    required double speed,
    required double rest,
  }) => SpringSimulation(
    spring,
    from,
    to,
    speed,
    snapToEnd: true,
    tolerance: Tolerance(distance: rest, velocity: double.infinity),
  );

  @override
  Simulation createSimulation({required bool forward}) => _scrimMotion(
    to: forward ? 1 : 0,
    speed: forward ? _scrimSpeed : controller!.velocity,
  );

  // Nothing reads it: the simulations end by themselves.
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final metrics = context.tokens.metrics;
    final corners = regions?.cornersOf(ContainerRegion.drawer);

    return ContainerRegionFrame(
      region: ContainerRegion.drawer,
      child: _CloseOnEscape(
        onEscape: () => askOwnRouteToClose(context),
        child: Stack(
          children: [
            Positioned.fill(
              child: FadeTransition(
                opacity: _dimming,
                child: _Scrim(onTap: () => askOwnRouteToClose(context)),
              ),
            ),
            // The panel runs the region's full height; the scrim covers the
            // body beside it.
            Align(
              alignment: Alignment.centerRight,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      fullWidth
                          ? double.infinity
                          : GlitchDrawer.width * metrics.scale,
                ),
                child: _slide(
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: () {},
                    child: _LinedByChrome(
                      corners: corners,
                      builder:
                          (topLine, footLine) => _PanelContentBuilder(
                            builder: _show,
                            rebuildOn: rebuildOn,
                            panel:
                                (content) => GlitchDrawer(
                                  title: content.title,
                                  body: content.body,
                                  slivers: content.slivers,
                                  onBack: content.onBack,
                                  footer: content.footer,
                                  focusesField: content.focusesField,
                                  actions: content.actions,
                                  scrollController: _stepScrolls.shown,
                                  bodyKey: content.bodyKey,
                                  topLine: topLine,
                                  footLine: footLine,
                                ),
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The panel is painted once and moved.
  Widget _slide(Widget panel) {
    final child = RepaintBoundary(child: panel);
    return reducedMotion
        ? FadeTransition(opacity: _panel, child: child)
        : SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(_panel),
          child: child,
        );
  }
}

/// A drawer's way out: a spring aimed beyond the edge, over as it crosses it.
class _PastTheEdge extends SpringSimulation {
  _PastTheEdge({required double from, required double speed})
    : super(
        GlitchContainerMotion.drawerOut,
        from,
        -GlitchContainerMotion.drawerPastEdge,
        speed,
      );

  @override
  bool isDone(double time) => x(time) <= 0;
}

/// Reduced motion's fade; one that starts midway takes a shorter time.
class _Fade extends Simulation {
  _Fade({required this.from, required this.to});

  static const _shortestShare = 0.4;

  final double from;
  final double to;

  late final double _seconds =
      GlitchMotion.reducedDuration.inMicroseconds /
      Duration.microsecondsPerSecond *
      math.max(_shortestShare, (to - from).abs());

  @override
  double x(double time) =>
      from +
      (to - from) * Curves.ease.transform((time / _seconds).clamp(0.0, 1.0));

  @override
  double dx(double time) => 0;

  @override
  bool isDone(double time) => time >= _seconds;
}

/// [motion], held at its end until something else takes the controller.
class _Unending extends Simulation {
  _Unending(this.motion);

  final Simulation motion;

  @override
  double x(double time) => motion.x(time);

  @override
  double dx(double time) => motion.dx(time);

  @override
  bool isDone(double time) => false;
}

/// Says which of its edges a drawer shares with the window's chrome, read off
/// the [corners] the shell rounds its region by (K2): the top one wherever the
/// region has corners, the foot where the bottom left one is round too.
class _LinedByChrome extends StatelessWidget {
  const _LinedByChrome({required this.corners, required this.builder});

  final ValueListenable<BorderRadius?>? corners;
  final Widget Function(bool topLine, bool footLine) builder;

  @override
  Widget build(BuildContext context) {
    final corners = this.corners;
    if (corners == null) return builder(false, false);

    return ValueListenableBuilder<BorderRadius?>(
      valueListenable: corners,
      builder:
          (context, value, _) => builder(
            value != null,
            value != null && value.bottomLeft != Radius.zero,
          ),
    );
  }
}

// --------------------------------------------------------------- dialog

class _DialogRoute<T> extends _ContainerRoute<T> {
  _DialogRoute({
    required this.card,
    required this.desktop,
    required this.scrimCancels,
    required this.regions,
    required super.reducedMotion,
  });

  final Widget card;
  final bool desktop;
  final bool scrimCancels;
  @override
  final ContainerRegionsState? regions;

  /// A question waits for its answer; news asks nothing.
  @override
  bool get holdsInput => !scrimCancels;

  @override
  ContainerRegion get region => ContainerRegion.dialog;

  @override
  Duration get transitionDuration =>
      reducedMotion
          ? GlitchMotion.reducedDuration
          : GlitchContainerMotion.dialogIn;

  @override
  Duration get reverseTransitionDuration =>
      reducedMotion
          ? GlitchMotion.reducedDuration
          : GlitchContainerMotion.dialogOut;

  @override
  void install() {
    super.install();
    regions?.opened(ContainerKind.dialog);
  }

  @override
  void dispose() {
    regions?.closed(ContainerKind.dialog);
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
    final margin = desktop ? 0.0 : context.tokens.metrics.spacingMd;
    final media = MediaQuery.of(context);

    return ContainerRegionFrame(
      region: ContainerRegion.dialog,
      child: _CloseOnEscape(
        onEscape: () => closeOwnRoute(context),
        child: Stack(
          children: [
            // A tap on the scrim does nothing: a dialog is answered, not
            // dismissed by a stray touch, unless it only tells the news.
            Positioned.fill(
              child: FadeTransition(
                opacity: curved,
                child: _Scrim(
                  onTap: scrimCancels ? () => closeOwnRoute(context) : null,
                ),
              ),
            ),
            Positioned.fill(
              child: CustomSingleChildLayout(
                delegate: _CentredInReach(
                  margin: margin,
                  covered: EdgeInsets.fromLTRB(
                    media.padding.left,
                    media.padding.top,
                    media.padding.right,
                    math.max(media.padding.bottom, media.viewInsets.bottom),
                  ),
                ),
                child: AnimatedBuilder(
                  animation: curved,
                  builder: (context, child) {
                    // The card grows in and only fades out.
                    final leaving = animation.status == AnimationStatus.reverse;
                    final scale =
                        reducedMotion || leaving
                            ? 1.0
                            : GlitchContainerMotion.dialogScaleFrom +
                                (1 - GlitchContainerMotion.dialogScaleFrom) *
                                    curved.value;
                    return Opacity(
                      opacity: curved.value,
                      child: Transform.scale(scale: scale, child: child),
                    );
                  },
                  child: card,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A dialog's card at the middle of the screen, as tall as what the system bars
/// and the keyboard leave uncovered, and moved off the middle only as far as one
/// of them reaches it.
class _CentredInReach extends SingleChildLayoutDelegate {
  const _CentredInReach({required this.margin, required this.covered});

  /// The least room round the card.
  final double margin;

  /// What the system draws over, from each edge.
  final EdgeInsets covered;

  EdgeInsets get _outside => EdgeInsets.fromLTRB(
    math.max(margin, covered.left),
    math.max(margin, covered.top),
    math.max(margin, covered.right),
    math.max(margin, covered.bottom),
  );

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(_outside);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    double place(double extent, double child, double before, double after) =>
        math.max(
          before,
          math.min((extent - child) / 2, extent - after - child),
        );

    final outside = _outside;
    return Offset(
      place(size.width, childSize.width, outside.left, outside.right),
      place(size.height, childSize.height, outside.top, outside.bottom),
    );
  }

  @override
  bool shouldRelayout(_CentredInReach oldDelegate) =>
      oldDelegate.margin != margin || oldDelegate.covered != covered;
}

/// Tells a held panel's owner when what moved has stopped: the route it is in
/// and the body's own swap, whichever ends last. A panel that is not moving
/// reports at once, at the end of the frame.
class _InputTransitionWatch extends StatefulWidget {
  const _InputTransitionWatch({
    required this.active,
    required this.onTransitionEnded,
    required this.child,
  });

  final bool active;
  final VoidCallback? onTransitionEnded;
  final Widget child;

  @override
  State<_InputTransitionWatch> createState() => _InputTransitionWatchState();
}

class _InputTransitionWatchState extends State<_InputTransitionWatch> {
  final _swaps = GlitchBodySwaps();
  ValueListenable<bool>? _stands;

  @override
  void initState() {
    super.initState();
    _swaps.addListener(_checkAfterFrame);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _watch();
  }

  @override
  void didUpdateWidget(_InputTransitionWatch oldWidget) {
    super.didUpdateWidget(oldWidget);
    _watch();
  }

  void _watch() {
    if (!widget.active || widget.onTransitionEnded == null) return;
    if (ModalRoute.of(context) case final _PanelRoute<dynamic> route
        when !identical(route._stands, _stands)) {
      _stands?.removeListener(_checkAfterFrame);
      _stands = route._stands..addListener(_checkAfterFrame);
    }
    _checkAfterFrame();
  }

  /// The body reports its swap while it builds, and the route's word arrives in
  /// the middle of a frame, so the answer is read once the frame is done.
  void _checkAfterFrame() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) _reportIfSettled();
      })
      ..scheduleFrame();
  }

  void _reportIfSettled() {
    if (!widget.active) return;
    if (_stands?.value == false || _swaps.moving) return;
    widget.onTransitionEnded?.call();
  }

  @override
  void dispose() {
    _stands?.removeListener(_checkAfterFrame);
    _swaps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      GlitchBodySwapScope(swaps: _swaps, child: widget.child);
}
