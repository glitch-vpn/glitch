// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/failure_text.dart';
import '../../../../core/l10n/provider_name.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/result.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/badges/protocol_line.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/glitch_section.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/glitch_toast.dart';
import '../../../../core/ui/own_route.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_lazy_list.dart';
import '../../../../core/ui/tv_link_screen.dart';
import '../../../../core/ui/tv_remote_controls.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../core/utils/picked_text_file.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/db/app_database.dart';
import '../../../../data/db/tables.dart';
import '../../../../data/net/device_link/link_listener.dart';
import '../../../../data/sources/incoming_link.dart';
import '../../../../data/sources/parsed_server.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/add_config_flow.dart';
import '../../application/config_file_picker.dart';
import '../../application/config_receiver.dart';
import '../../application/first_run_servers.dart';
import '../../application/home_notifier.dart';
import '../add_config_panel.dart';
import '../add_config_stepper.dart';
import '../add_config_typing.dart';
import '../link_confirm.dart';
import '../no_servers_notice.dart';
import '../server_actions.dart' show deleteProvider;
import 'tv_subscription_details.dart';

const _remote = TvRemoteControls();

/// Adding a config on the television (TV18 to TV22): the ways to add, a config
/// sent from a phone or a computer, a typed link, and K7's step 2.2 with Add
/// holding the ring. Nothing is stored before Add; leaving the step asks «Stop adding?» as K7 does, and a finished
/// or abandoned add returns to the page that opened it.
Future<void> pushTvAddConfig(BuildContext context, WidgetRef ref) async {
  final open = ref.read(openAddConfigProvider);
  final existing = open.flow;
  if (existing != null && !existing.isDisposed) return;

  final picker = ref.read(configFilePickerProvider);
  await _runTvAddFlow(
    context,
    ref,
    start: (flow, actions) async {
      final canImport = await picker.canPick();
      return _TvAddWays(
        flow: flow,
        actions: actions,
        open: open,
        picker: picker,
        openReceiver: ref.read(configReceiverOpenerProvider),
        readReceived: ref.read(receivedConfigReaderProvider),
        canImport: canImport,
      );
    },
  );
}

/// A link from outside, opened on its confirmation with Add holding the ring,
/// taking no input until it has settled
/// (`AddConfigFlow.holdInput`). A flow already open takes it as the phone's
/// stepper does, while TV18 is the screen shown and the flow is not in use
/// (`AddConfigFlow.isInUse`): TV18 goes on to the confirmation. With
/// TV19, the typing overlay, the file picker or TV21 over TV18 the person is
/// handing the flow something of their own, so the link is left out, as it is
/// from a flow in use; any app or web page can send a link. False where it was
/// left out.
Future<bool> pushTvIncomingConfig(
  BuildContext context,
  WidgetRef ref, {
  required IncomingConfig incoming,
}) async {
  final open = ref.read(openAddConfigProvider);
  final existing = open.flow;
  if (existing != null && !existing.isDisposed) {
    if (existing.isInUse || !(open.takesLinkFromOutside?.call() ?? false)) {
      return false;
    }
    final taken = existing.confirmIncoming(incoming, replacing: false);
    if (taken) existing.holdInput();
    return taken;
  }

  await _runTvAddFlow(
    context,
    ref,
    incoming: incoming,
    start: (flow, actions) async {
      flow.holdInput();
      return _TvAddConfigReadStep(flow: flow, actions: actions);
    },
  );
  return true;
}

/// A transfer is handed to the flow only while the link screen is still open.
Future<LinkHandOff> _receivedConfig(
  BuildContext context,
  AddConfigFlow flow,
  LinkReceived received, {
  required ReceivedConfigReader readReceived,
  required Future<void> Function(BuildContext context) pushReadStep,
}) async {
  final String text;
  try {
    text = utf8.decode(received.payload);
  } on FormatException {
    return Refuse((t) => t.configImport.malformedLink);
  }
  return switch (await readReceived(text)) {
    final IncomingConfig config => GoOn(
      go: () {
        if (!context.mounted || flow.isDisposed) return;
        flow.confirmDeviceTransfer(config);
        unawaited(pushReadStep(context));
      },
      discard: () {},
    ),
    IncomingRoutingProfile(:final json) => GoOn(
      go: () {
        if (!context.mounted || flow.isDisposed) return;
        unawaited(Navigator.of(context).maybePop());
        flow.onRoutingProfile?.call(json);
      },
      discard: () {},
    ),
    final IncomingRefused refused => Refuse(refused.localized),
    IncomingDeviceLink() => Refuse((t) => t.configImport.malformedLink),
  };
}

/// Registers a new flow in `openAddConfigProvider` for as long as the screen
/// [start] builds, and the screens above it, are open.
Future<void> _runTvAddFlow(
  BuildContext context,
  WidgetRef ref, {
  required Future<Widget> Function(AddConfigFlow flow, AddConfigActions actions)
  start,
  IncomingConfig? incoming,
}) async {
  final open = ref.read(openAddConfigProvider);
  final flow = newAddConfigFlow(ref, incoming: incoming, masksAddress: true);
  open.flow = flow;

  final navigator = Navigator.of(context);
  final opener = ModalRoute.of(context);
  final actions = AddConfigActions(
    flow: flow,
    close: () => navigator.popUntil((route) => route == opener),
    toasts: GlitchToastMessenger.maybeOf(context),
    translations: context.t,
    report: repositoryFailureReporter(context),
  );

  try {
    final screen = await start(flow, actions);
    if (!context.mounted) return;
    await pushTvScreen<void>(context, (_) => screen);
  } finally {
    if (identical(open.flow, flow)) open.flow = null;
    flow.dispose();
  }
}

/// TV18, and TV20 over it: Receive from phone or computer opens TV19; Type a
/// link opens the typing overlay, and a file that does not read comes back
/// here, with its message under Import from file.
class _TvAddWays extends ConsumerStatefulWidget {
  const _TvAddWays({
    required this.flow,
    required this.actions,
    required this.open,
    required this.picker,
    required this.openReceiver,
    required this.readReceived,
    required this.canImport,
  });

  final AddConfigFlow flow;
  final AddConfigActions actions;
  final OpenAddConfig open;
  final ConfigFilePicker picker;
  final ConfigReceiverOpener openReceiver;
  final ReceivedConfigReader readReceived;

  final bool canImport;

  @override
  ConsumerState<_TvAddWays> createState() => _TvAddWaysState();
}

class _TvAddWaysState extends ConsumerState<_TvAddWays> {
  final _importRow = FocusNode();
  bool _fileUnreadable = false;
  bool _readingFile = false;
  bool _wasHeld = false;

  AddConfigFlow get _flow => widget.flow;

  bool get _takesLink =>
      mounted && !_readingFile && ModalRoute.isCurrentOf(context) == true;

  @override
  void initState() {
    super.initState();
    _importRow.addListener(_forgetFileFailure);
    _flow.addListener(_onFlowChanged);
    widget.open.takesLinkFromOutside = () => _takesLink;
  }

  @override
  void dispose() {
    _flow.removeListener(_onFlowChanged);
    widget.open.takesLinkFromOutside = null;
    _importRow
      ..removeListener(_forgetFileFailure)
      ..dispose();
    super.dispose();
  }

  /// An outside link opens its confirmation only while TV18 is still shown.
  void _onFlowChanged() {
    final held = _flow.inputHeld;
    final rose = held && !_wasHeld;
    _wasHeld = held;
    if (rose && _takesLink) unawaited(_pushReadStep(context));
  }

  /// The message stays while the D-pad is on the row.
  void _forgetFileFailure() {
    if (!_importRow.hasFocus && _fileUnreadable) {
      setState(() => _fileUnreadable = false);
    }
  }

  Future<void> _importFile(BuildContext context) async {
    final LoadedText loaded;
    _readingFile = true;
    try {
      switch (await widget.picker.pick()) {
        case NothingPicked():
          return;
        case PickedUnreadable():
          _flow.rejectUnreadable();
          loaded = LoadedText.unreadable;
        case PickedText(:final text):
          loaded = await _flow.load(text);
      }
    } finally {
      _readingFile = false;
    }
    if (!context.mounted) return;
    switch (loaded) {
      case LoadedText.reads:
        await _pushReadStep(context);
      case LoadedText.unreadable:
        _flow.input.clear();
        setState(() => _fileUnreadable = true);
        _importRow.requestFocus();
      case LoadedText.nothing:
        // A routing link the routing import took, or blank text.
        _flow.input.clear();
    }
  }

  Future<void> _pushReadStep(BuildContext context) => pushTvScreen<void>(
    context,
    (_) => _TvAddConfigReadStep(flow: _flow, actions: widget.actions),
  );

  /// TV19 listens. A config that reads goes on to confirmation (TV152–TV156)
  /// while TV19 is still shown; nothing is stored before Add.
  void _receive(BuildContext context) => unawaited(
    pushTvScreen<void>(
      context,
      (_) => TvLinkScreen<LinkReceived>(
        backLabel: context.t.addConfig.titleShort,
        title: context.t.addConfig.tvReceiveTitle,
        lines: [
          context.t.deviceLink.chooseSendToTv,
          context.t.deviceLink.sameNetwork,
        ],
        qrCaption: context.t.deviceLink.scanWithCamera,
        servingLine:
            (name) =>
                name == null
                    ? context.t.deviceLink.receivingFromAnotherDevice
                    : context.t.deviceLink.receivingFrom(name: name),
        open: widget.openReceiver,
        onOutcome:
            (received) => _receivedConfig(
              context,
              _flow,
              received,
              readReceived: widget.readReceived,
              pushReadStep: _pushReadStep,
            ),
      ),
    ),
  );

  /// TV20: the link is typed in the overlay; one that reads goes on to step
  /// 2.2.
  Future<void> _typeLink(BuildContext context) async {
    final loaded = await typeIntoAddConfig(context, _flow, _remote);
    if (!context.mounted || loaded != LoadedText.reads) return;
    await _pushReadStep(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final tokens = context.tokens;
    final reach = TvLayout.focusRoom * tokens.metrics.scale;

    return TvScreen(
      backLabel: _wayBack(
        context,
        firstRunAwaitsServer: ref.watch(firstRunAwaitsServerProvider),
      ),
      title: t.addConfig.title,
      child: TvFocusRoom(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(reach),
          child: GlitchSettingsGroup.unclipped(
            children: [
              TvSettingsRow(
                autofocus: true,
                icon: tokens.icons.receiveFromDevice,
                label: t.addConfig.tvReceiveFromPhone,
                trail: GlitchRowTrail.link,
                onSelect: () => _receive(context),
              ),
              if (widget.canImport)
                TvSettingsRow(
                  focusNode:
                      _importRow..debugLabel = t.addConfig.tvImportFromFile,
                  icon: tokens.icons.importFromFile,
                  label: t.addConfig.tvImportFromFile,
                  description:
                      _fileUnreadable ? t.addConfig.tvFileUnreadable : null,
                  descriptionColor: tokens.colors.dangerFg,
                  trail: GlitchRowTrail.link,
                  onSelect: () => unawaited(_importFile(context)),
                ),
              TvSettingsRow(
                icon: tokens.icons.typeLink,
                label: t.addConfig.tvTypeLink,
                trail: GlitchRowTrail.link,
                onSelect: () => unawaited(_typeLink(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// TV21: K7's step 2.2 and what follows it, without Paste or the camera. Back
/// ends the adding, asking first where K7 does. Step 4 (TV84) and the
/// confirmation (TV85, TV86, TV152–TV156) put their one action in the band,
/// where it holds the focus.
class _TvAddConfigReadStep extends ConsumerStatefulWidget {
  const _TvAddConfigReadStep({required this.flow, required this.actions});

  final AddConfigFlow flow;
  final AddConfigActions actions;

  @override
  ConsumerState<_TvAddConfigReadStep> createState() =>
      _TvAddConfigReadStepState();
}

class _TvAddConfigReadStepState extends ConsumerState<_TvAddConfigReadStep> {
  final _home = FocusNode(debugLabel: 'tv screen back');
  final _add = FocusNode();
  final _serverList = GlobalKey<_TvServerListState>();

  AddConfigFlow get flow => widget.flow;
  AddConfigActions get actions => widget.actions;

  @override
  void initState() {
    super.initState();
    flow.container = (
      isOnTop: () => mounted && isOwnRouteOnTop(context),
      close: actions.close,
    );
  }

  @override
  void dispose() {
    _home.dispose();
    _add.dispose();
    super.dispose();
  }

  /// Closes from the summary's Done, which can still be pressed after a link
  /// from outside has opened a screen over it: that screen stays.
  void _finish() {
    if (mounted && isOwnRouteOnTop(context)) actions.close();
  }

  Future<void> _leave(BuildContext context, bool didPop) async {
    if (didPop) return;
    if (!flow.asksBeforeClosing || await confirmAddConfigExit(context, flow)) {
      actions.close();
    }
  }

  AddConfigStepperActions _stepActions() => AddConfigStepperActions(
    flow: flow,
    onSubmit: actions.submit,
    onTryAgain: actions.tryAgain,
    onPasteLink: actions.pasteLink,
    onClose: actions.close,
    remote: _remote,
  );

  KeyEventResult _readServers(KeyEvent event) {
    final serverList = _serverList.currentState;
    if (serverList == null || tvDirectionOf(event) != TvDirection.down) {
      return KeyEventResult.ignored;
    }
    serverList.focusFirstServer();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final metrics = context.tokens.metrics;
    final reach = TvLayout.focusRoom * metrics.scale;
    final wayBack = _wayBack(
      context,
      firstRunAwaitsServer: ref.watch(firstRunAwaitsServerProvider),
    );

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _leave(context, didPop),
      child: ListenableBuilder(
        listenable: flow,
        builder:
            (context, _) => AddConfigTriesFollower(
              flow: flow,
              child: _TvInputHold(
                flow: flow,
                child: switch (flow.step) {
                  AddConfigStep.added => _TvSubscriptionAdded(
                    key: const ValueKey('added'),
                    backLabel: wayBack,
                    added: flow.added!,
                    isNew: flow.addedIsNew,
                    onDone: _finish,
                  ),
                  AddConfigStep.linkConfirm => TvScreen(
                    key: const ValueKey('confirm'),
                    backLabel: wayBack,
                    backFocusNode: _home,
                    title: t.addConfig.title,
                    actions: [
                      _bandAction(
                        context,
                        label: t.addConfig.submit,
                        icon: context.tokens.icons.add,
                        onSelect: flow.canSubmit ? actions.submit : null,
                        loading: flow.storing,
                        focusNode: _add,
                        onKeyEvent: _readServers,
                      ),
                    ],
                    child: TvFocusRoom(
                      child: Padding(
                        padding: EdgeInsets.all(reach),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Flexible(
                              child: LinkConfirmBody(
                                flow: flow,
                                showAddressControls: false,
                                showFingerprint: false,
                                serverBlock:
                                    (title, rows) => TvServerReadingBlock(
                                      title: title,
                                      rows: rows,
                                    ),
                                serverList:
                                    (title, servers) => _TvServerList(
                                      key: _serverList,
                                      title: title,
                                      servers: servers,
                                      home: _home,
                                      add: _add,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  final step => TvScreen(
                    backLabel: wayBack,
                    title: t.addConfig.title,
                    child: TvFocusRoom(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(reach),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: metrics.spacingSm,
                          children: [
                            AddConfigStepperBody(
                              flow: flow,
                              showPaste: false,
                              fillSheet: step != AddConfigStep.noServers,
                              actionsUnderField:
                                  step == AddConfigStep.noServers
                                      ? _stepActions()
                                      : null,
                              remote: _remote,
                            ),
                            if (step != AddConfigStep.noServers) _stepActions(),
                          ],
                        ),
                      ),
                    ),
                  ),
                },
              ),
            ),
      ),
    );
  }
}

/// Where the adding screens' way back leads: Add servers until the first run
/// has a server in, Home after (K44).
String _wayBack(BuildContext context, {required bool firstRunAwaitsServer}) =>
    firstRunAwaitsServer
        ? context.t.onboarding.addServers.title
        : context.t.navigation.home;

/// The band's button at its right end, which takes the focus the screen opens
/// with. It stands disabled with no [onSelect], unless it is [loading].
Widget _bandAction(
  BuildContext context, {
  required String label,
  required IconData icon,
  required VoidCallback? onSelect,
  bool loading = false,
  FocusNode? focusNode,
  KeyEventResult Function(KeyEvent)? onKeyEvent,
}) => _remote.stop(
  label: label,
  radius: context.tokens.metrics.roundControl,
  autofocus: true,
  enabled: onSelect != null || loading,
  onSelect: onSelect,
  focusNode: focusNode,
  onKeyEvent: onKeyEvent,
  builder:
      (focused) => GlitchButton.secondary(
        label: label,
        icon: icon,
        loading: loading,
        onPressed: onSelect,
      ),
);

/// TV84: what a subscription brought, with Done in the band. One that was saved
/// before is not [isNew].
class _TvSubscriptionAdded extends StatelessWidget {
  const _TvSubscriptionAdded({
    required this.backLabel,
    required this.added,
    required this.onDone,
    this.isNew = true,
    super.key,
  });

  final String backLabel;
  final AddedSubscription added;
  final bool isNew;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => TvScreen(
    backLabel: backLabel,
    title:
        isNew
            ? context.t.addConfig.addedTitle
            : context.t.subscriptionDetails.title,
    main: false,
    actions: [
      _bandAction(
        context,
        label: context.t.addConfig.done,
        icon: context.tokens.icons.check,
        onSelect: onDone,
      ),
    ],
    child: TvAddedSubscriptionDetails(added: added),
  );
}

/// TV86's Server section, and the confirmation of a config that replaces one
/// (TV163): a block the D-pad stops on to read, whose rows wrap at their
/// tokens and are never cut. A block taller than the screen scrolls inside
/// itself on ↑ and ↓, as the licence text (TV41) does, and ↑ at its top goes
/// on to the way back.
class TvServerReadingBlock extends StatefulWidget {
  const TvServerReadingBlock({
    required this.title,
    required this.rows,
    super.key,
  });

  final String title;
  final List<Widget> rows;

  @override
  State<TvServerReadingBlock> createState() => _TvServerReadingBlockState();
}

class _TvServerReadingBlockState extends State<TvServerReadingBlock> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchSectionTitle(widget.title),
        Flexible(
          child: TvFocusBox(
            label: widget.title,
            radius: tokens.metrics.roundCard,
            onKeyEvent: (event) => tvScrollOnArrows(context, _scroll, event),
            builder:
                (context, focused) => SingleChildScrollView(
                  controller: _scroll,
                  child: GlitchSettingsGroup.unclipped(
                    fill: focused ? tokens.colors.surface2 : null,
                    children: widget.rows,
                  ),
                ),
          ),
        ),
      ],
    );
  }
}

/// TV155 and TV156: the count stays above the list while the remote reads
/// each server. Only Add submits the batch.
class _TvServerList extends StatefulWidget {
  const _TvServerList({
    required this.title,
    required this.servers,
    required this.home,
    required this.add,
    super.key,
  });

  final String title;
  final List<ParsedServer> servers;
  final FocusNode home;
  final FocusNode add;

  @override
  State<_TvServerList> createState() => _TvServerListState();
}

class _TvServerListState extends State<_TvServerList> {
  final _scroll = ScrollController();
  final _walk = TvLazyWalk();

  void focusFirstServer() {
    if (_scroll.hasClients) _walk.goToStart(_scroll.position);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _walk.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    switch (tvDirectionOf(event)) {
      case TvDirection.up when _walk.isOnFirstRow:
        widget.add.requestFocus();
      case TvDirection.left:
        widget.home.requestFocus();
      default:
        return isTvSelect(event)
            ? KeyEventResult.handled
            : KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final reach = TvLayout.focusRoom * scale;
    final servers = widget.servers;
    _walk.update(List.generate(servers.length, (index) => index));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchSectionTitle(widget.title),
        Expanded(
          child: TvFocusRoom.fading(
            scroll: _scroll,
            child: Focus(
              canRequestFocus: false,
              onKeyEvent: _onKey,
              child: TvLazyAnchor(
                walk: _walk,
                child: Stack(
                  children: [
                    CustomScrollView(
                      controller: _scroll,
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.all(reach),
                          sliver: GlitchSettingsGroupSliver.unclipped(
                            itemCount: servers.length,
                            itemBuilder:
                                (context, index) => _TvServerListRow(
                                  walk: _walk,
                                  server: servers[index],
                                  index: index,
                                ),
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: reach,
                      child: IgnorePointer(
                        child: ListenableBuilder(
                          listenable: _scroll,
                          builder:
                              (context, _) => ColoredBox(
                                color:
                                    _scroll.hasClients && _scroll.offset > 0
                                        ? tokens.colors.bg
                                        : Colors.transparent,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TvServerListRow extends StatelessWidget {
  const _TvServerListRow({
    required this.walk,
    required this.server,
    required this.index,
  });

  final TvLazyWalk walk;
  final ParsedServer server;
  final int index;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final (:name, :address) = displayedIncomingServerNameAndAddress(server);
    return TvLazyRow(
      walk: walk,
      itemKey: index,
      debugLabel: name,
      keepChildSemantics: true,
      radius: tokens.metrics.roundCard,
      clearAbove: TvLayout.focusRoom * scale,
      clearBelow: TvLayout.moreBelowFade * scale,
      builder:
          (context, focused) => LayoutBuilder(
            builder:
                (context, constraints) => ClipRRect(
                  borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
                  child: GlitchSettingsRow(
                    label: name,
                    fill: focused ? tokens.colors.surface2 : null,
                    detail: ProtocolLine(
                      protocol: server.protocol,
                      rawLink: server.rawLink,
                      transport: displayedIncomingTransport(server),
                      marksUnverifiedTls: true,
                    ),
                    control: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth / 2,
                      ),
                      child: Text(
                        address,
                        textAlign: TextAlign.end,
                        style: tokens.typography.codeS.copyWith(
                          color: tokens.colors.strongMuted,
                        ),
                      ),
                    ),
                  ),
                ),
          ),
    );
  }
}

/// Keeps the confirmation from taking a key or pointer while a link from
/// outside holds input, so an OK meant for the screen below does not press Add.
/// The screen is built afresh when the hold ends, so that Add takes the focus
/// it asks for.
class _TvInputHold extends StatelessWidget {
  const _TvInputHold({required this.flow, required this.child});

  final AddConfigFlow flow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final held = flow.inputHeld;
    if (held) {
      // The screen has no transition, so the hold's guard starts once it is
      // drawn.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && !flow.isDisposed) flow.endInputTransition();
      });
    }
    return KeyedSubtree(
      key: ValueKey(held),
      child: IgnorePointer(
        ignoring: held,
        child: ExcludeFocus(excluding: held, child: child),
      ),
    );
  }
}

/// TV128: the first run's one step. TV19's screen already listening for a
/// phone's code, standing with no page below it, so the band carries the
/// [lead] where the way back would be and Skip at its end. The D-pad opens on
/// «Other ways», which opens TV18; the phone in someone's hand scans and
/// presses nothing. What arrives goes through the same steps as TV19's.
///
/// The first server ends it: [onFinish] is called once this screen is the one
/// shown, so TV84 stays up until Done, and a launch with a server in skips the
/// step. A subscription that is in with no servers stands over the step with the
/// reason, Delete and Update (TV194).
///
/// Under another screen the step holds nothing the D-pad could reach and its
/// listener is closed, so two never wait at once. It is built afresh on its
/// return, and the focus opens on what has arrived meanwhile.
class TvFirstRunAdd extends ConsumerStatefulWidget {
  const TvFirstRunAdd({required this.lead, required this.onFinish, super.key});

  final Widget lead;

  /// Ends the first run; false where the store did not take it.
  final Future<bool> Function() onFinish;

  @override
  ConsumerState<TvFirstRunAdd> createState() => _TvFirstRunAddState();
}

class _TvFirstRunAddState extends ConsumerState<TvFirstRunAdd> {
  /// A flow of its own, which the open-flow registry never sees: TV18, which
  /// «Other ways» opens, makes the registered one.
  AddConfigFlow? _flow;

  /// The subscriptions whose Update is running. Their servers land before TV84
  /// is up: their rows stay, and the first run is not ended under them.
  final _updating = <int>{};

  /// What the Updates brought and nobody has read yet, the earliest first: TV84
  /// stands over the first in place of the step until Done.
  final _arrived = <AddedSubscription>[];

  /// The subscription whose deletion is asked about over the step, which stays
  /// drawn under the question.
  int? _deleting;

  bool _ending = false;
  bool _endRefused = false;

  @override
  void dispose() {
    _flow?.dispose();
    super.dispose();
  }

  AddConfigFlow get _receivingFlow =>
      _flow ??= newAddConfigFlow(ref, masksAddress: true);

  AddConfigActions _actionsFor(BuildContext context) {
    final navigator = Navigator.of(context);
    final opener = ModalRoute.of(context);
    return AddConfigActions(
      flow: _receivingFlow,
      close: () => navigator.popUntil((route) => route == opener),
      toasts: GlitchToastMessenger.maybeOf(context),
      translations: context.t,
      report: repositoryFailureReporter(context),
    );
  }

  Future<void> _pushReadStep(BuildContext context) async {
    final actions = _actionsFor(context);
    await pushTvScreen<void>(
      context,
      (_) => _TvAddConfigReadStep(flow: actions.flow, actions: actions),
    );
    if (!mounted) return;
    _flow?.dispose();
    _flow = null;
  }

  /// Fetches a subscription kept with no servers again; servers in, TV84.
  Future<void> _update(int providerId) async {
    setState(() => _updating.add(providerId));
    final controller = ref.read(homeControllerProvider.notifier);
    final report = repositoryFailureReporter(context);
    final result = await controller.refreshSubscription(providerId);
    if (!mounted) return;
    report(result);
    final fetched = switch (result) {
      Ok(:final value) => !value.fetchFailed,
      Err() => false,
    };
    final added =
        fetched ? await controller.arrivedSubscription(providerId) : null;
    if (!mounted) return;
    setState(() {
      _updating.remove(providerId);
      if (added != null) _arrived.add(added);
    });
  }

  Future<void> _delete(ConfigProvider provider) async {
    setState(() => _deleting = provider.id);
    try {
      await deleteProvider(
        context,
        ref,
        provider,
        providerDisplayName(context.t, provider),
      );
    } finally {
      if (mounted) setState(() => _deleting = null);
    }
  }

  void _end() {
    if (_ending) return;
    _ending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      ref.read(firstServerArrivalProvider.notifier).announce();
      final ended = await widget.onFinish();
      if (!ended && mounted) setState(() => _endRefused = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final tokens = context.tokens;
    final reach = TvLayout.focusRoom * tokens.metrics.scale;
    final groups = ref.watch(configGroupsProvider);
    final shown =
        _deleting != null || (ModalRoute.isCurrentOf(context) ?? true);
    final providers = groups.value ?? const [];
    final hasServers = providers.any((group) => group.servers.isNotEmpty);

    final blank = ColoredBox(color: tokens.colors.bg);
    if (!groups.hasValue && !groups.hasError) return blank;
    final skip = _TvStop(
      label: t.common.skip,
      onSelect: () => unawaited(widget.onFinish()),
    );
    if (!shown) {
      return ExcludeFocus(
        child: TvScreen(
          backLabel: t.common.back,
          title: t.onboarding.addServers.title,
          lead: widget.lead,
          actions: [skip],
          child: const SizedBox.shrink(),
        ),
      );
    }
    if (_arrived.firstOrNull case final added?) {
      void done() => setState(() => _arrived.remove(added));
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) done();
        },
        child: _TvSubscriptionAdded(
          key: ValueKey(added.providerId),
          backLabel: t.navigation.home,
          added: added,
          onDone: done,
        ),
      );
    }
    if (hasServers && _updating.isEmpty && _deleting == null && !_endRefused) {
      _end();
      return blank;
    }

    final emptySubscriptions = [
      for (final group in providers)
        if (group.provider.kind != ProviderKind.manual &&
            (group.servers.isEmpty ||
                _updating.contains(group.provider.id) ||
                group.provider.id == _deleting))
          group.provider,
    ];

    return TvLinkScreen<LinkReceived>(
      backLabel: t.common.back,
      title: t.onboarding.addServers.title,
      lead: widget.lead,
      actions: [skip],
      head:
          emptySubscriptions.isEmpty
              ? null
              : GlitchSettingsGroup(
                children: [
                  for (final (index, provider) in emptySubscriptions.indexed)
                    _TvEmptySubscriptionRow(
                      // An answer to one row's Delete leaves no focus on the
                      // Delete of the row that takes its place.
                      key: ValueKey(provider.id),
                      provider: provider,
                      updating: _updating.contains(provider.id),
                      takesFocus: index == 0,
                      onUpdate: () => unawaited(_update(provider.id)),
                      onDelete: () => unawaited(_delete(provider)),
                    ),
                ],
              ),
      lines: [t.deviceLink.chooseSendToTv, t.deviceLink.sameNetwork],
      qrCaption: t.deviceLink.scanWithCamera,
      servingLine:
          (name) =>
              name == null
                  ? t.deviceLink.receivingFromAnotherDevice
                  : t.deviceLink.receivingFrom(name: name),
      open: ref.read(configReceiverOpenerProvider),
      onOutcome:
          (received) => _receivedConfig(
            context,
            _receivingFlow,
            received,
            readReceived: ref.read(receivedConfigReaderProvider),
            pushReadStep: _pushReadStep,
          ),
      extra: Padding(
        padding: EdgeInsets.all(reach),
        child: Align(
          alignment: Alignment.centerLeft,
          child: _TvStop(
            label: t.onboarding.otherWays,
            icon: tokens.icons.add,
            autofocus: emptySubscriptions.isEmpty,
            onSelect: () => unawaited(pushTvAddConfig(context, ref)),
          ),
        ),
      ),
    );
  }
}

/// A subscription with no servers in the first run (TV194): why, and what the
/// person can do about it. A try of the app's own looks as Update does.
class _TvEmptySubscriptionRow extends ConsumerWidget {
  const _TvEmptySubscriptionRow({
    required this.provider,
    required this.updating,
    required this.takesFocus,
    required this.onUpdate,
    required this.onDelete,
    super.key,
  });

  final ConfigProvider provider;
  final bool updating;
  final bool takesFocus;
  final VoidCallback onUpdate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final icons = context.tokens.icons;
    final status = watchEmptySubscription(ref, provider.id);
    final fetching = updating || (status?.fetching ?? false);

    return GlitchSettingsRow(
      icon: icons.vpnLock,
      label: providerDisplayName(t, provider),
      value:
          status == null || fetching
              ? t.subscription.updating
              : status.inCountPlace(t),
      control: _remote.sideways(
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: context.tokens.metrics.spacingSm,
          children: [
            _TvStop(label: t.home.delete, onSelect: onDelete),
            _TvStop(
              label: t.serverSelection.update,
              icon: icons.refresh,
              autofocus: takesFocus,
              loading: fetching,
              onSelect: fetching ? null : onUpdate,
            ),
          ],
        ),
      ),
    );
  }
}

/// A secondary button the D-pad stops on, in the first run's band, its rows and
/// under its lines.
class _TvStop extends StatelessWidget {
  const _TvStop({
    required this.label,
    required this.onSelect,
    this.icon,
    this.autofocus = false,
    this.loading = false,
  });

  final String label;

  /// Null while [loading]: a stop OK does nothing on.
  final VoidCallback? onSelect;
  final IconData? icon;
  final bool autofocus;
  final bool loading;

  @override
  Widget build(BuildContext context) => _remote.stop(
    label: label,
    radius: context.tokens.metrics.roundControl,
    autofocus: autofocus,
    enabled: true,
    onSelect: onSelect,
    builder:
        (focused) => GlitchButton.secondary(
          label: label,
          icon: icon,
          loading: loading,
          onPressed: onSelect,
        ),
  );
}
