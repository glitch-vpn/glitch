// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/result.dart';
import '../../../core/ui/config_editor/config_editing_controller.dart';
import '../../../core/ui/external_input_hold.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/net/device_link/link_invitation.dart';
import '../../../data/net/response_policy.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/sources/config_blob.dart';
import '../../../data/sources/import_link.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../data/sources/payload_limit.dart';
import '../../../data/vpn/engine_support.dart';
import 'config_sender.dart';
import 'device_link_steps.dart' show endUnshownStep;
import 'home_notifier.dart';
import 'qr_scan_flow.dart';
import 'qr_scanner.dart';
import 'send_to_tv_flow.dart';

/// The stepper's steps, named as K7 numbers them: empty (1), a raw config that
/// reads (2.1), a subscription link that reads (2.2), an http or local link
/// that warns (2.3), the first fetch (3), the first fetch that failed (3.1) and
/// the summary (4). A link from outside is described before any of them
/// (AM10, AM16): [linkConfirm]. K38's Send to TV and the «Scan QR code» sheet
/// (AM34) are a step deeper than step 1: [sendToTv] and [scanner].
enum AddConfigStep {
  sendToTv,
  scanner,
  linkConfirm,
  empty,
  rawConfig,
  subscription,
  warnedLink,
  fetching,
  fetchFailed,
  added,
}

/// What [AddConfigFlow.load] made of a text: it reads and the flow stands on a
/// step for it, it does not read and the field says so, or there is nothing to
/// add (a routing link the routing import took, or blank text).
enum LoadedText { reads, unreadable, nothing }

/// Why the pasted text cannot be added, for the line under the field.
enum AddConfigFieldError { unreadable, encrypted }

/// What [AddConfigFlow.submit] did, for the caller that owns the container.
sealed class AddConfigSubmission {
  const AddConfigSubmission();
}

/// The group could not be created, so there is nothing to show.
final class SubscriptionRefused extends AddConfigSubmission {
  const SubscriptionRefused(this.failure);

  final RepositoryFailure failure;
}

/// The group exists and its first fetch did not land; the flow is on step 3.1.
final class SubscriptionNotFetched extends AddConfigSubmission {
  const SubscriptionNotFetched();
}

/// The first fetch landed and the flow now shows its summary.
final class SubscriptionAdded extends AddConfigSubmission {
  const SubscriptionAdded();
}

/// The text does not read, so nothing was added; the field says why.
final class NothingSubmitted extends AddConfigSubmission {
  const NothingSubmitted();
}

final class ConfigsStored extends AddConfigSubmission {
  const ConfigsStored(this.outcome);

  final AddConfigOutcome outcome;
}

/// How long typing must pause before text that does not read is called wrong.
const unreadableErrorDelay = Duration(milliseconds: 600);

typedef PastedLinkReader = Future<ImportedLink> Function(String text);

/// Reads what was pasted, and counts text that is neither an address nor a
/// config that parses as unreadable: [readImportedLink] hands such text on as
/// configs verbatim, which would ring the field green over nothing.
Future<ImportedLink> readPastedLink(String text) async =>
    await parseOnWorker(text, classifyPastedLink) ?? const ImportedUnreadable();

ImportedLink classifyPastedLink(String text) {
  return switch (importedLinkFrom(text)) {
    ImportedConfigs(:final blob) when parseConfigBlob(blob).servers.isEmpty =>
      const ImportedUnreadable(),
    final link => link,
  };
}

/// The state of K7's add stepper: what is pasted, what it reads as, and the
/// way through to the summary. The container shows it through
/// `GlitchPanelContent` and the caller owns the container.
class AddConfigFlow extends ChangeNotifier {
  AddConfigFlow({
    required Future<Result<FirstFetch, RepositoryFailure>> Function(
      String url, {
      void Function(int providerId)? onCreated,
      bool Function()? cancelled,
    })
    addSubscription,
    required Future<Result<void, RepositoryFailure>> Function(int providerId)
    deleteSubscription,
    required Future<AddConfigOutcome> Function(String blob) addConfigs,
    PastedLinkReader readLink = readPastedLink,
    String? incomingServersText,
    IncomingImport? incoming,
    this.onRoutingProfile,
    QrScanner? scanner,
    QrScanHost? scanHost,
    ConfigSenderOpener? openSender,
  }) : _scanner = scanner,
       _scanHost = scanHost,
       _openSender = openSender,
       _incoming = incoming,
       _addSubscription = addSubscription,
       _deleteSubscription = deleteSubscription,
       _addConfigs = addConfigs,
       _readLink = readLink {
    input.addListener(_onInput);
    if (incomingServersText != null) input.text = incomingServersText;
    if (_incoming case IncomingServer(:final details)) {
      _chosenFingerprint = details.fingerprint;
    }
  }

  final Future<Result<FirstFetch, RepositoryFailure>> Function(
    String url, {
    void Function(int providerId)? onCreated,
    bool Function()? cancelled,
  })
  _addSubscription;
  final Future<Result<void, RepositoryFailure>> Function(int providerId)
  _deleteSubscription;
  final Future<AddConfigOutcome> Function(String blob) _addConfigs;
  final PastedLinkReader _readLink;

  /// Called with the profile's JSON when a routing link is pasted or scanned,
  /// which is not something this stepper adds: it belongs to the routing
  /// import.
  final void Function(String profileJson)? onRoutingProfile;

  /// What a link from outside carries while its confirmation stands: nothing of
  /// it is stored before [submit] accepts it.
  IncomingImport? _incoming;

  /// The fingerprint the confirmation's select holds: the link's own until
  /// another is picked, null for the setting's.
  String? _chosenFingerprint;

  /// Whether the user picked one, so a link's own is kept byte for byte until
  /// then.
  bool _fingerprintPicked = false;

  /// Null where there is no camera to scan with: the desktop.
  final QrScanner? _scanner;

  final QrScanHost? _scanHost;

  /// The «Scan QR code» sheet as a step deeper than step 1, while it stands.
  late final ScannerSlot _scanSlot = ScannerSlot(
    scanner: _scanner,
    host: _scanHost,
  )..addListener(notifyListeners);

  /// How Send to TV opens its link; null where the stepper offers no such way.
  final ConfigSenderOpener? _openSender;

  SendToTvFlow? _sendToTv;

  /// Steps left by ←: their link is closed, and their fields are disposed with
  /// this flow, since the body that holds them fades out after the step goes.
  final List<SendToTvFlow> _departedSendToTv = [];
  late final ExternalInputHold _inputHold = ExternalInputHold(notifyListeners);

  final ConfigEditingController input = ConfigEditingController();

  ImportedLink? _link;
  AddConfigFieldError? _fieldError;
  AddedSubscription? _added;
  FirstFetchFailed? _failed;
  int? _pendingProviderId;
  bool _abandoned = false;
  bool _fetching = false;
  bool _storing = false;

  /// A [submit] is under way, from its read of the field to its answer.
  bool _submitting = false;
  bool _formatsOpen = false;
  bool _disposed = false;
  String _readText = '';
  int _reads = 0;
  Timer? _errorTimer;

  /// The subscription or server a link from outside names, while its
  /// confirmation shows; null once accepted or when the stepper was opened by
  /// hand.
  IncomingImport? get confirming => _incoming;

  String? get fingerprintChoice => _chosenFingerprint;

  List<String> get fingerprintChoices => fingerprintNames(VpnEngine.xray);

  void chooseFingerprint(String? fingerprint) {
    if (_chosenFingerprint == fingerprint) return;
    _fingerprintPicked = true;
    _chosenFingerprint = fingerprint;
    notifyListeners();
  }

  /// Nothing stands that a link from outside must not interrupt. A Send to TV
  /// step that only shows its scanner over untouched fields holds nothing of
  /// the person's.
  bool get _idle => !scanConnecting && _isIdle(sendToTvScanConnecting: false);

  /// [_idle], where [sendToTvScanConnecting] allows only a Send to TV step whose
  /// own scanner is opening a link: that link is the one being handed over.
  bool _isIdle({required bool sendToTvScanConnecting}) =>
      !isBusy &&
      (_sendToTv == null ||
          (_sendToTv!.scan != null &&
              (sendToTvScanConnecting
                  ? _sendToTv!.scanConnecting && _sendToTv!.form.isUntouched
                  : _sendToTv!.isUntouched)));

  /// The stepper itself is at work or showing a result. Its Send to TV step is
  /// not counted.
  bool get isBusy =>
      _incoming != null ||
      _submitting ||
      _storing ||
      _fetching ||
      _failed != null ||
      _added != null;

  bool get scanConnecting => scan?.isConnecting ?? false;

  /// The person has work here that a panel replacing the stepper would drop or
  /// ask about: the stepper is busy, asks before closing, or its scanner is
  /// opening a link. A link from outside that would replace it is ignored.
  bool get isInUse => isBusy || asksBeforeClosing || scanConnecting;

  /// Shows [link]'s confirmation in this stepper when it is idle. A scan is the
  /// person's own act, so with [replacing] it shows over what the field held.
  /// A link from outside needs an empty field, since any app or web page can
  /// send one: text the person typed, or a single server that reads from it, is
  /// left as it is, and the link can be opened again from where it came.
  bool confirmIncoming(IncomingImport link, {required bool replacing}) {
    if (!_idle) return false;
    if (!replacing && input.text.isNotEmpty) return false;
    _closeScanner();
    _leaveScanningSendToTv();
    _incoming = link;
    _chosenFingerprint = switch (link) {
      IncomingServer(:final details) => details.fingerprint,
      IncomingSubscription() => null,
    };
    _fingerprintPicked = false;
    notifyListeners();
    return true;
  }

  /// Takes no input until a link from outside has settled what it opened or
  /// filled.
  void holdInput() => _inputHold.start();

  /// Puts the text of several servers in the field. A scan is the person's own
  /// act, so with [replacing] it replaces what the field held, as a paste does.
  /// A link from outside fills only an empty field,
  /// since any app or web page can send one. Only an idle stepper takes either:
  /// one that is confirming, sending to a TV, submitting, fetching or showing a
  /// result is left as it is.
  bool fillIncomingServers(String text, {required bool replacing}) {
    if (!_idle) return false;
    if (!replacing && (step != AddConfigStep.empty || input.text.isNotEmpty)) {
      return false;
    }
    _closeScanner();
    _leaveScanningSendToTv();
    input.text = text;
    return true;
  }

  AddConfigStep get step {
    if (_sendToTv != null) return AddConfigStep.sendToTv;
    if (_incoming != null) return AddConfigStep.linkConfirm;
    if (scan != null) return AddConfigStep.scanner;
    if (_added != null) return AddConfigStep.added;
    if (_fetching) return AddConfigStep.fetching;
    if (_failed != null) return AddConfigStep.fetchFailed;
    return switch (_link) {
      ImportedSubscription() =>
        addressWarning == null
            ? AddConfigStep.subscription
            : AddConfigStep.warnedLink,
      ImportedConfigs() => AddConfigStep.rawConfig,
      null ||
      ImportedEncrypted() ||
      ImportedUnreadable() ||
      ImportedRoutingProfile() => AddConfigStep.empty,
    };
  }

  /// What the pasted subscription address warns of, on step 2.3.
  SubscriptionAddressWarning? get addressWarning => switch (_link) {
    ImportedSubscription(:final url) => switch (Uri.tryParse(url.trim())) {
      final address? => SubscriptionAddressWarning.of(address),
      null => null,
    },
    _ => null,
  };

  AddConfigFieldError? get fieldError => _fieldError;
  AddedSubscription? get added => _added;

  /// What the first fetch came to, on step 3.1.
  FetchFailure? get fetchFailure => _failed?.failure;

  bool get isDisposed => _disposed;

  /// The stepper has just been opened or changed by a link from outside, and
  /// takes no input until it has settled.
  bool get inputHeld => _inputHold.held || (_sendToTv?.inputHeld ?? false);

  void endInputTransition() {
    _inputHold.transitionEnded();
    _sendToTv?.endInputTransition();
  }

  QrScanFlow? get scan => _scanSlot.scan;

  /// K38's Send to TV, while its step stands.
  SendToTvFlow? get sendToTv => _sendToTv;

  /// Step 1's «Send to TV» link shows while the field is empty: with a value
  /// in it the person is adding that here.
  bool get offersSendToTv =>
      _openSender != null &&
      _sendToTv == null &&
      step == AddConfigStep.empty &&
      input.text.isEmpty;

  /// QR beside Paste shows where there is a camera; from the first fetch on it
  /// stands disabled with Paste, as K7 draws it.
  bool get offersScan => _scanSlot.isOffered;

  /// Goes a step deeper, to the one scanner (AM34).
  void openScanner() {
    if (!fieldLocked) _scanSlot.open();
  }

  /// ← from the scanner to step 1.
  void leaveScanner() => _scanSlot.leave();

  /// The scanner a Send to TV form opened is the scanner's own destination:
  /// what it read takes the form's place.
  void _leaveScanningSendToTv() {
    if (_sendToTv?.scan != null) leaveSendToTv();
  }

  void _closeScanner() => _scanSlot.close();

  /// Shows [step], a Send to TV whose link the scanner opened, in place of the
  /// scanner. A stepper that is not idle refuses, and the step ends: its link
  /// closes and nothing of it stays.
  void adoptSendToTv(SendToTvFlow step) {
    if (!_isIdle(sendToTvScanConnecting: true)) {
      endUnshownStep(step);
      return;
    }
    _closeScanner();
    _leaveScanningSendToTv();
    _sendToTv = step..addListener(notifyListeners);
    notifyListeners();
  }

  /// Goes a step deeper, to the form that opens the link.
  void openSendToTv() {
    final open = _openSender;
    if (open == null || !offersSendToTv) return;
    _sendToTv = SendToTvFlow(open: open, scanner: _scanner, scanHost: _scanHost)
      ..addListener(notifyListeners);
    notifyListeners();
  }

  /// Opens Send to TV with [invitation]'s address and code in its fields, for
  /// a link from outside, as [confirmIncoming] opens a confirmation: only an
  /// idle stepper takes it, and the field is left as it was. The link opens at
  /// Connect, and the stepper takes no input until the step has settled.
  void openSendToTvFor(LinkInvitation invitation) {
    final open = _openSender;
    if (open == null || !_idle) return;
    _closeScanner();
    _leaveScanningSendToTv();
    _sendToTv =
        SendToTvFlow(open: open, scanner: _scanner, scanHost: _scanHost)
          ..addListener(notifyListeners)
          ..fillFromLink(invitation);
    notifyListeners();
  }

  /// ← to step 1: the link closes and the typed address and code are dropped.
  void leaveSendToTv() {
    final sendToTv = _sendToTv;
    if (sendToTv == null) return;
    _sendToTv = null;
    sendToTv.removeListener(notifyListeners);
    unawaited(sendToTv.leave());
    _departedSendToTv.add(sendToTv);
    notifyListeners();
  }

  bool get storing => _storing;
  bool get formatsOpen => _formatsOpen;

  bool get canSubmit =>
      !_storing &&
      ((step == AddConfigStep.linkConfirm && !_fetching) ||
          step == AddConfigStep.rawConfig ||
          step == AddConfigStep.subscription ||
          step == AddConfigStep.warnedLink);

  /// The field and Paste stand disabled from the first fetch on.
  bool get fieldLocked =>
      step == AddConfigStep.fetching || step == AddConfigStep.fetchFailed;

  /// A recognised subscription link is work the user has done, a running fetch
  /// is a group not yet confirmed, and one whose first fetch failed is a group
  /// left to decide on: closing over any of them asks first.
  bool get asksBeforeClosing =>
      step == AddConfigStep.subscription ||
      step == AddConfigStep.warnedLink ||
      step == AddConfigStep.fetching ||
      step == AddConfigStep.fetchFailed;

  /// The close dialog's Stop over the loader: the retries end and the
  /// subscription that was not yet confirmed is deleted, whether or not the
  /// fetch has answered meanwhile.
  Future<Result<void, RepositoryFailure>> stopFetching() async {
    _abandoned = true;
    final providerId = _pendingProviderId;
    if (providerId == null) return const Ok(null);
    return _deleteSubscription(providerId);
  }

  /// Step 3.1's Delete, and the close dialog's: removes the group the failed
  /// first fetch left. A refusal leaves the flow on the step.
  Future<Result<void, RepositoryFailure>> deleteUnfetched() async {
    final failed = _failed;
    if (failed == null) return const Ok(null);
    return _deleteSubscription(failed.providerId);
  }

  void toggleFormats() {
    _formatsOpen = !_formatsOpen;
    notifyListeners();
  }

  Future<void> paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (_disposed || text == null || text.trim().isEmpty) return;
    input.text = text;
  }

  void _onInput() {
    final text = input.text;
    if (text == _readText) return;
    final typed = !_loading && (text.length - _readText.length).abs() <= 1;
    _readText = text;
    final read = ++_reads;
    _errorTimer?.cancel();

    if (text.trim().isEmpty) {
      _link = null;
      _fieldError = null;
      notifyListeners();
      return;
    }
    _recognition = _recognise(text, read, typed: typed);
  }

  /// The read of the text last put in the field, which a caller that needs its
  /// answer waits for: a routing link or a text that does not change the step
  /// sends no notification.
  Future<LoadedText> _recognition = Future.value(LoadedText.nothing);

  bool _holdRoutingProfile = false;
  String? _heldRoutingProfile;

  /// Whether [load] is putting its text in the field, which is a paste whatever
  /// its length.
  bool _loading = false;

  /// Forgets what the field read as and any read still under way.
  void _dropRead() {
    _errorTimer?.cancel();
    _reads++;
    _link = null;
  }

  /// Puts [text], which arrived in one piece as a paste does, in the field and
  /// answers what the flow made of it. What an earlier text read as is dropped
  /// first, so the answer is this text's alone.
  ///
  /// With [holdRoutingProfile] a routing link is not handed to
  /// [onRoutingProfile]: the profile waits in [takeHeldRoutingProfile] for a
  /// caller that decides whether the import still opens.
  Future<LoadedText> load(String text, {bool holdRoutingProfile = false}) {
    _holdRoutingProfile = holdRoutingProfile;
    _dropRead();
    _fieldError = null;
    _readText = '';
    _recognition = Future.value(LoadedText.nothing);
    _loading = true;
    try {
      input.text = text;
    } finally {
      _loading = false;
      _holdRoutingProfile = false;
    }
    return _recognition;
  }

  /// The routing profile [load] held back, once, or null.
  String? takeHeldRoutingProfile() {
    final profile = _heldRoutingProfile;
    _heldRoutingProfile = null;
    return profile;
  }

  /// Says the field's text is not one the flow reads, for a file that could
  /// not be turned into text at all.
  void rejectUnreadable() {
    _dropRead();
    _fieldError = AddConfigFieldError.unreadable;
    notifyListeners();
  }

  /// Text that arrived in one piece (a paste, a link from the OS) is judged at
  /// once; a keystroke's error waits for [unreadableErrorDelay] of quiet.
  Future<LoadedText> _recognise(
    String text,
    int read, {
    required bool typed,
  }) async {
    final holdRouting = _holdRoutingProfile;
    final link = await _readLink(text);
    // A newer edit, or a submit already under way, owns the answer.
    if (_disposed || read != _reads || _fetching || _added != null) {
      return LoadedText.nothing;
    }

    if (link case ImportedRoutingProfile(:final json) when !typed) {
      if (holdRouting) {
        _heldRoutingProfile = json;
      } else {
        onRoutingProfile?.call(json);
      }
      return LoadedText.nothing;
    }

    final isError =
        link is ImportedEncrypted ||
        link is ImportedUnreadable ||
        link is ImportedRoutingProfile;
    if (typed && isError) {
      _link = null;
      _fieldError = null;
      notifyListeners();
      _errorTimer = Timer(unreadableErrorDelay, () {
        if (_disposed || read != _reads) return;
        _apply(link);
        notifyListeners();
      });
      return LoadedText.unreadable;
    }

    _apply(link);
    notifyListeners();
    return _fieldError == null ? LoadedText.reads : LoadedText.unreadable;
  }

  void _apply(ImportedLink link) {
    switch (link) {
      case ImportedSubscription() || ImportedConfigs():
        _link = link;
        _fieldError = null;
      case ImportedEncrypted():
        _link = null;
        _fieldError = AddConfigFieldError.encrypted;
      case ImportedUnreadable() || ImportedRoutingProfile():
        _link = null;
        _fieldError = AddConfigFieldError.unreadable;
    }
  }

  /// Adds what is pasted: a subscription goes on to its first fetch and its
  /// summary, configs are stored as they are. [NothingSubmitted] when the text
  /// does not read.
  Future<AddConfigSubmission> submit() async {
    if (!canSubmit || _submitting) return const NothingSubmitted();

    _submitting = true;
    try {
      return await _submit();
    } finally {
      _submitting = false;
    }
  }

  Future<AddConfigSubmission> _submit() async {
    final ImportedLink link;
    switch (_incoming) {
      case IncomingServer(:final server, :final details):
        return _addIncomingServer(
          _fingerprintPicked && details.setsFingerprint
              ? linkWithFingerprint(server.rawLink, _chosenFingerprint)
              : server.rawLink,
        );
      case IncomingSubscription(:final url, :final maskedAddress):
        // The field shows the address masked, so it is not what is read.
        link = ImportedSubscription(url);
        _incoming = null;
        _link = link;
        _setFieldText(maskedAddress);
      case null:
        link = await _readLink(input.text);
    }
    if (_disposed) return const NothingSubmitted();

    switch (link) {
      case ImportedSubscription(:final url):
        _fetching = true;
        notifyListeners();

        final result = await _addSubscription(
          url,
          onCreated: (providerId) {
            _pendingProviderId = providerId;
            if (_abandoned) unawaited(_deleteSubscription(providerId));
          },
          cancelled: () => _abandoned,
        );
        if (_disposed) return const SubscriptionNotFetched();
        _fetching = false;
        switch (result) {
          case Err(:final failure):
            notifyListeners();
            return SubscriptionRefused(failure);
          case Ok(value: final FirstFetchFailed failed):
            _failed = failed;
            notifyListeners();
            return const SubscriptionNotFetched();
          case Ok(value: FirstFetchLanded(:final added)):
            _added = added;
            notifyListeners();
            return const SubscriptionAdded();
        }

      case ImportedConfigs(:final blob):
        _storing = true;
        notifyListeners();
        try {
          final outcome = await _addConfigs(blob);
          return ConfigsStored(outcome);
        } finally {
          _storing = false;
          if (!_disposed) notifyListeners();
        }

      case ImportedEncrypted() ||
          ImportedUnreadable() ||
          ImportedRoutingProfile():
        _apply(link);
        notifyListeners();
        return const NothingSubmitted();
    }
  }

  /// Writes [text] into the field without reading it as typed or pasted.
  void _setFieldText(String text) {
    _readText = text;
    input.text = text;
  }

  Future<AddConfigSubmission> _addIncomingServer(String rawLink) async {
    _storing = true;
    notifyListeners();
    try {
      final outcome = await _addConfigs(rawLink);
      return ConfigsStored(outcome);
    } finally {
      _storing = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _errorTimer?.cancel();
    _inputHold.dispose();
    _scanSlot.dispose();
    _sendToTv?.dispose();
    for (final departed in _departedSendToTv) {
      departed.dispose();
    }
    input
      ..removeListener(_onInput)
      ..dispose();
    super.dispose();
  }
}
