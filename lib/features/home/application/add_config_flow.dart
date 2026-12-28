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
import '../../../data/net/fetch_leave.dart';
import '../../../data/net/no_servers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/sources/import_link.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../data/sources/payload_limit.dart';
import '../../../data/vpn/engine_support.dart';
import 'config_sender.dart';
import 'device_link_steps.dart' show endUnshownStep;
import 'home_notifier.dart';
import 'let_through_offer.dart';
import 'no_servers_step.dart';
import 'qr_scan_flow.dart';
import 'qr_scanner.dart';
import 'send_to_tv_flow.dart';

/// The stepper's steps, named as K7 numbers them: empty (1), a raw config that
/// reads (2.1), a subscription link that reads (2.2), an http or local link
/// that warns (2.3), the fetch (3), the fetch that brought no servers (3.1) and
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
  noServers,
  added,
}

/// What [AddConfigFlow.load] made of a text: it reads and the flow stands on a
/// step for it, it does not read and the field says so, or there is nothing to
/// add (a routing link the routing import took, or blank text).
enum LoadedText { reads, unreadable, nothing }

/// Why the pasted text cannot be added, for the line under the field.
enum AddConfigFieldError {
  /// There is no link and no config in the text.
  unreadable,

  /// The link opens only in the app it was made for
  /// ([AddConfigFlow.encryptedFor]).
  encrypted,

  /// The text holds several links ([AddConfigFlow.severalLinks]) and the user
  /// keeps one.
  several,
}

/// What [AddConfigFlow.submit] did, for the caller that owns the container.
sealed class AddConfigSubmission {
  const AddConfigSubmission();
}

/// The group could not be created, so there is nothing to show.
final class SubscriptionRefused extends AddConfigSubmission {
  const SubscriptionRefused(this.failure);

  final RepositoryFailure failure;
}

/// No servers came; the flow is on step 3.1 and says why.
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

/// A subscription that is stored at [url] and brought no servers.
class _WaitingSubscription {
  const _WaitingSubscription(this.providerId, this.url, this.noServers);

  final int providerId;
  final String url;
  final NoServers noServers;
}

/// The container a stepper is drawn in: whether nothing stands over it, and its
/// close, which asks nothing.
typedef AddConfigContainer = ({bool Function() isOnTop, VoidCallback close});

/// How long typing must pause before text that does not read is called wrong.
const unreadableErrorDelay = Duration(milliseconds: 600);

final _whitespace = RegExp(r'\s');

typedef FetchSubscriptionLink =
    Future<Result<FirstFetch, RepositoryFailure>> Function(
      String url, {
      void Function(int providerId)? onCreated,
      bool Function()? cancelled,
      FetchLeave? letThrough,
    });
typedef ReplaceSubscriptionLink =
    Future<Result<FirstFetch, RepositoryFailure>> Function(
      int providerId,
      String url, {
      void Function(int providerId)? onCreated,
      bool Function()? cancelled,
      FetchLeave? letThrough,
    });
typedef PastedLinkReader = Future<ImportedLink> Function(String text);
typedef StoreConfigs =
    Future<AddConfigOutcome> Function(
      String blob, {
      String? wireguardConfigName,
    });

/// [pastedLinkFrom] on a worker, under the cap [readImportedLink] applies.
Future<ImportedLink> readPastedLink(String text) async =>
    await parseOnWorker(text, pastedLinkFrom) ?? const ImportedUnreadable();

/// The state of K7's add stepper: what is pasted, what it reads as, and the
/// way through to the summary. The container shows it through
/// `GlitchPanelContent` and the caller owns the container.
class AddConfigFlow extends ChangeNotifier {
  AddConfigFlow({
    required FetchSubscriptionLink addSubscription,
    required ReplaceSubscriptionLink replaceSubscriptionLink,
    required Future<Result<void, RepositoryFailure>> Function(int providerId)
    deleteSubscription,
    required StoreConfigs addConfigs,
    PastedLinkReader readLink = readPastedLink,
    String? incomingServersText,
    IncomingConfig? incoming,
    this.onRoutingProfile,
    this.masksAddress = false,
    this.replacedProviderId,
    QrScanner? scanner,
    QrScanHost? scanHost,
    ConfigSenderOpener? openSender,
  }) : _scanner = scanner,
       _scanHost = scanHost,
       _openSender = openSender,
       _incoming = incoming,
       _addSubscription = addSubscription,
       _replaceSubscriptionLink = replaceSubscriptionLink,
       _deleteSubscription = deleteSubscription,
       _addConfigs = addConfigs,
       _readLink = readLink {
    input.addListener(_onInput);
    if (incomingServersText != null) input.text = incomingServersText;
    if (replacedProviderId != null) _replacingText = incomingServersText;
    if (_incoming case IncomingServer(:final details)) {
      _chosenFingerprint = details.fingerprint;
    }
  }

  final FetchSubscriptionLink _addSubscription;
  final ReplaceSubscriptionLink _replaceSubscriptionLink;
  final Future<Result<void, RepositoryFailure>> Function(int providerId)
  _deleteSubscription;
  final StoreConfigs _addConfigs;
  final PastedLinkReader _readLink;

  /// Called with the profile's JSON when a routing link is pasted or scanned,
  /// which is not something this stepper adds: it belongs to the routing
  /// import.
  final void Function(String profileJson)? onRoutingProfile;

  /// Whether a link the person typed is masked in the field once it is asked
  /// for: a television shows it to the whole room.
  final bool masksAddress;

  /// The stored subscription whose refused link the text the stepper opened with
  /// replaces. Any other text is an add of its own.
  final int? replacedProviderId;
  String? _replacingText;

  IncomingConfig? _incoming;
  bool _isDeviceTransfer = false;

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
  List<String> _severalLinks = const [];
  String? _encryptedFor;
  AddedSubscription? _added;

  /// The subscription the field's link is of. An emptied field parts them, and
  /// so does an Add of a link [_isLinkOf] says is not its own; parted, it stays
  /// stored as it is and the next Add is a new one.
  _WaitingSubscription? _waiting;

  /// The address last asked for. It is not [_waiting]'s while the kill switch
  /// holds a new link back.
  String? _askedUrl;

  /// The field still holds what the last fetch asked for, so step 3.1 stands.
  bool _outcomeStands = false;
  bool _killSwitchHolds = false;

  /// The person's leave the last fetch went with, null where it went without.
  FetchLeave? _leave;
  bool _appIsTrying = false;
  bool _leftForPage = false;
  final Set<String> _unopenedPages = {};

  /// The field shows the link with its token hidden.
  bool _addressMasked = false;

  /// The subscription this stepper stored itself, the only one it may give
  /// another address or delete. One that was saved before it stays as it is.
  int? _createdProviderId;
  bool _abandoned = false;

  /// [stopFetching] is deleting the subscription, or has and the stepper is
  /// about to close. A refused deletion ends it.
  bool _stopping = false;
  bool _fetching = false;
  bool _storing = false;

  /// A [submit] is under way, from its read of the field to its answer.
  bool _submitting = false;

  /// Counts what [_submitting] stood for, so the answer of one that something
  /// else took the place of is dropped.
  int _submissions = 0;
  bool _formatsOpen = false;
  bool _disposed = false;
  String _readText = '';
  int _reads = 0;
  Timer? _errorTimer;

  /// What the confirmation describes. Nothing is stored before [submit].
  IncomingConfig? get confirming => _incoming;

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
  bool get _idle => !scanConnecting && _isIdle(ownScan: false);

  /// [_idle], where [ownScan] says that the person scanned what is to be shown:
  /// it replaces a Send to TV step at its scanner, typed fields included.
  bool _isIdle({required bool ownScan}) =>
      !isBusy &&
      (_sendToTv == null ||
          (_sendToTv!.scan != null && (ownScan || _sendToTv!.isUntouched)));

  /// The stepper itself is at work or showing a result. Its Send to TV step is
  /// not counted.
  bool get isBusy =>
      _incoming != null ||
      _submitting ||
      _storing ||
      _fetching ||
      _added != null;

  bool get scanConnecting => scan?.isConnecting ?? false;

  /// The person has work here that a panel replacing the stepper would drop or
  /// ask about: the stepper is busy, asks before closing, or its scanner is
  /// opening a link. A link from outside that would replace it is ignored.
  bool get isInUse =>
      !_standsOverStored && (isBusy || asksBeforeClosing || scanConnecting);

  /// The field holds an address or a config that is not added yet.
  bool get holdsText => !_standsOverStored && input.text.trim().isNotEmpty;

  /// Something of the person's is in the stepper or in its Send to TV step, also
  /// where the step on screen does not show it. The summary of what was added
  /// holds nothing.
  bool get holdsInput =>
      step != AddConfigStep.added &&
      (isInUse || holdsText || (_sendToTv?.holdsInput ?? false));

  /// Step 3.1 stands, or tries again, over a subscription that is stored, so
  /// what takes its place loses nothing.
  bool get _standsOverStored =>
      linkIsStored &&
      // The question of a try still waits for its answer.
      (_fetching || _outcomeStands && !_submitting) &&
      _incoming == null &&
      _added == null &&
      _sendToTv == null &&
      !scanConnecting;

  /// Shows [link]'s confirmation in this stepper when it is idle. A scan is the
  /// person's own act, so with [replacing] it shows over what the field held.
  /// A link from outside needs an empty field, since any app or web page can
  /// send one: text the person typed, or a single server that reads from it, is
  /// left as it is, and the link can be opened again from where it came.
  ///
  /// Over step 3.1 a link from outside is most often the one the person went to
  /// the provider's page for. One of the same provider does what Paste link does
  /// with it; any other is confirmed as over an empty stepper, and the
  /// subscription with no servers stays stored.
  bool confirmIncoming(IncomingConfig link, {required bool replacing}) {
    if (!replacing && _standsOverStored) {
      if (link case IncomingSubscription(
        :final url,
      ) when _hostOf(url) == _hostOf(_waiting!.url)) {
        _closeScanner();
        unawaited(_takeLink(url.trim()));
        return true;
      }
      _leaveStored();
    }
    if (scanConnecting || !_isIdle(ownScan: replacing)) return false;
    if (!replacing && input.text.isNotEmpty) return false;
    _closeScanner();
    _leaveScanningSendToTv();
    _confirm(link);
    return true;
  }

  /// A completed device transfer is not available again if it is discarded.
  void confirmDeviceTransfer(IncomingConfig config) =>
      _confirm(config, isDeviceTransfer: true);

  void _confirm(IncomingConfig config, {bool isDeviceTransfer = false}) {
    _incoming = config;
    _isDeviceTransfer = isDeviceTransfer;
    _chosenFingerprint = switch (config) {
      IncomingServer(:final details) => details.fingerprint,
      IncomingSubscription() || IncomingConfigs() => null,
    };
    _fingerprintPicked = false;
    notifyListeners();
  }

  /// Takes no input until a link from outside has settled what it opened or
  /// filled.
  void holdInput() => _inputHold.start();

  /// Puts the text of several servers in the field. A scan is the person's own
  /// act, so with [replacing] it replaces what the field held, as a paste does.
  /// A link from outside fills only an empty field,
  /// since any app or web page can send one. Only an idle stepper takes either:
  /// one that is confirming, sending to a TV, submitting, fetching or showing a
  /// result is left as it is. Step 3.1 over a stored subscription gives way.
  bool fillIncomingServers(String text, {required bool replacing}) {
    if (!replacing && _standsOverStored) _leaveStored();
    if (scanConnecting || !_isIdle(ownScan: replacing)) return false;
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
    return _addStep;
  }

  /// The work a close would drop, even under the scanner or Send to TV.
  AddConfigStep get _addStep {
    if (_added != null) return AddConfigStep.added;
    if (_fetching) return AddConfigStep.fetching;
    if (_outcomeStands) return AddConfigStep.noServers;
    return switch (_link) {
      ImportedSubscription() =>
        addressWarning == null
            ? AddConfigStep.subscription
            : AddConfigStep.warnedLink,
      ImportedConfigs() => AddConfigStep.rawConfig,
      null ||
      ImportedSeveral() ||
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

  /// The links of a text that holds several, as they were written; empty unless
  /// [fieldError] is [AddConfigFieldError.several].
  List<String> get severalLinks =>
      _fieldError == AddConfigFieldError.several ? _severalLinks : const [];

  /// The app an encrypted link was made for; null unless [fieldError] is
  /// [AddConfigFieldError.encrypted].
  String? get encryptedFor =>
      _fieldError == AddConfigFieldError.encrypted ? _encryptedFor : null;

  AddedSubscription? get added => _added;

  /// Whether this stepper stored [added], rather than fetched one that was
  /// saved before.
  bool get addedIsNew =>
      _added != null && _added!.providerId == _createdProviderId;

  /// Why the subscription brought no servers, on step 3.1 and while it tries
  /// again; null once the text has changed, and while [killSwitchHolds], which
  /// goes before any reason of the subscription's, as the end of a [leave] does.
  NoServers? get noServers =>
      _outcomeStands && !_killSwitchHolds && _leave?.end == null
          ? _waiting?.noServers
          : null;

  /// The kill switch refused the fetch, and nothing was asked.
  bool get killSwitchHolds => _killSwitchHolds;

  /// The person's leave to pass the kill switch the last fetch went with.
  FetchLeave? get leave => _leave;

  String? get askedUrl => _askedUrl;

  /// The link the last fetch was held for while it is stored nowhere, for a
  /// stepper that opens later. Null where closing loses nothing.
  IncomingConfig? get linkToKeep {
    final url = _askedUrl;
    if (url == null || linkIsStored) return null;
    if (!_addressMasked) return IncomingConfigs(url, servers: const []);
    return IncomingSubscription(
      url: url,
      maskedAddress: input.text,
      warning: SubscriptionAddressWarning.of(Uri.parse(url.trim())),
    );
  }

  /// The stored subscription step 3.1 is about, and null until there is one.
  int? get storedProviderId => _waiting?.providerId;

  /// Whether the link in the field is stored, so closing loses nothing.
  bool get linkIsStored => _waiting != null && _askedUrl == _waiting!.url;

  /// The app tries [storedProviderId] by itself while step 3.1 stands.
  bool get appIsTrying => _appIsTrying;

  bool get isDisposed => _disposed;

  /// The container that draws this stepper, null until it does.
  AddConfigContainer? container;

  /// Asks before a subscription goes past the kill switch; null where no kill
  /// switch of the app's can hold one.
  BypassQuestion? askToBypass;

  Future<BypassAnswer> _askToBypass(String url, {FetchLeave? last}) async =>
      await askToBypass?.call(url, last: last) ?? ordinaryDownload;

  /// The summary is on top and nothing is under way in it.
  bool get canCloseSummary =>
      !_disposed &&
      !_stopping &&
      step == AddConfigStep.added &&
      (container?.isOnTop() ?? false);

  /// Whether step 3.1 stands over [providerId], and so shows what the app's own
  /// tries of it bring.
  bool showsTriesOf(int providerId) =>
      step == AddConfigStep.noServers &&
      linkIsStored &&
      storedProviderId == providerId;

  /// Completes once no fetch is under way, or the stepper is gone.
  Future<void> get fetchEnded async {
    if (!_fetching || _disposed) return;
    final ended = _fetchEnded ??= Completer<void>();
    await ended.future;
  }

  /// Whether step 3.1 says what a try of [providerId] came to, known once a
  /// fetch that may be of it has ended.
  Future<bool> tellsTriesOf(int providerId) async {
    if (_createdProviderId case final created? when created != providerId) {
      return false;
    }
    await fetchEnded;
    return !_disposed && showsTriesOf(providerId);
  }

  Completer<void>? _fetchEnded;

  void _endFetch() {
    _fetching = false;
    _fetchEnded?.complete();
    _fetchEnded = null;
  }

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
    if (!inputLocked) _scanSlot.open();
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
    if (!_isIdle(ownScan: true)) {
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
  /// idle stepper takes it, and the field, or step 3.1, is left as it was under
  /// it. The link opens at Connect, and the stepper takes no input until the
  /// step has settled.
  void openSendToTvFor(LinkInvitation invitation) {
    final open = _openSender;
    if (open == null) return;
    if (_standsOverStored) _endTry();
    if (!_idle) return;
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

  /// Paste and the scanner stand disabled from the press of Add to its answer.
  bool get inputLocked => _submitting || _fetching;

  /// The field does too, and over an address it shows masked on step 3.1, which
  /// cannot be corrected there.
  bool get fieldLocked =>
      inputLocked || (step == AddConfigStep.noServers && _addressMasked);

  /// Closing asks before dropping a transfer, a batch on confirmation, a
  /// subscription link that is not stored, or an unfinished first fetch. A
  /// stored subscription stays on Home, so closing over one asks nothing.
  bool get asksBeforeClosing => switch (_incoming) {
    IncomingConfigs() => true,
    IncomingImport() => _isDeviceTransfer,
    null => switch (_addStep) {
      AddConfigStep.subscription || AddConfigStep.warnedLink => true,
      AddConfigStep.fetching => _waiting == null,
      AddConfigStep.noServers => !linkIsStored,
      _ => false,
    },
  };

  /// The close dialog's Stop over the loader: the retries end and the
  /// subscription that was not yet confirmed is deleted, whether or not the
  /// fetch has answered meanwhile.
  Future<Result<void, RepositoryFailure>> stopFetching() async {
    _abandoned = true;
    _leave?.cancel();
    final providerId = _createdProviderId;
    if (providerId == null) return const Ok(null);
    _stopping = true;
    final deleted = await _deleteSubscription(providerId);
    if (deleted case Err(failure: ProviderMissing())) return const Ok(null);
    if (deleted is Err) _stopping = false;
    return deleted;
  }

  void toggleFormats() {
    _formatsOpen = !_formatsOpen;
    notifyListeners();
  }

  bool get needsAnotherLink {
    final reason = noServers?.reason;
    return reason != null && noServersStepFor(reason, null) is PasteAnotherLink;
  }

  /// Paste under the field, and step 3.1's Paste link. The link step 3.1 is
  /// about, pasted again, is asked for again: the field would not change, and
  /// nothing would answer the press. Where there is nothing to paste the field
  /// says so, unless it holds a link that may still work. One that shows the
  /// masked address of a refused link, which cannot be corrected, empties for
  /// typing.
  Future<AddConfigSubmission> pasteLink() async {
    final text = await _clipboardText();
    if (_disposed || inputLocked || _incoming != null || _added != null) {
      return const NothingSubmitted();
    }
    if (text.trim().isNotEmpty) return _takeLink(text);

    final replace = needsAnotherLink;
    if (_addressMasked && replace) _emptyField();
    if (replace || (_link == null && _fieldError == null)) {
      _fieldError = AddConfigFieldError.unreadable;
      notifyListeners();
    }
    return const NothingSubmitted();
  }

  /// The clipboard's text, empty where it holds none or cannot be read.
  static Future<String> _clipboardText() async {
    try {
      return (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    } on PlatformException {
      return '';
    }
  }

  /// Puts [text] in the field, or asks for the link step 3.1 is about again
  /// where it is the same.
  Future<AddConfigSubmission> _takeLink(String text) async {
    if (_outcomeStands && text.trim() == _askedUrl) return tryAgain();
    _endTry();
    await load(text);
    return const NothingSubmitted();
  }

  /// Whether an Add of [url] is about [waiting]: its own link, or another of
  /// the same host for a subscription this stepper stored itself. One that was
  /// saved before keeps its address.
  bool _isLinkOf(_WaitingSubscription waiting, String url) =>
      url == waiting.url ||
      (waiting.providerId == _createdProviderId &&
          _hostOf(url) == _hostOf(waiting.url));

  static String? _hostOf(String url) => Uri.tryParse(url.trim())?.host;

  /// Parts the field from [_waiting], which stays stored as it is.
  void _leaveWaiting() {
    _waiting = null;
    _createdProviderId = null;
    _askedUrl = null;
    _outcomeStands = false;
    _killSwitchHolds = false;
    _appIsTrying = false;
    _leftForPage = false;
  }

  /// Leaves step 3.1 for an empty field.
  void _leaveStored() {
    _endTry();
    _emptyField();
  }

  /// Stops waiting for the try under way, whose answer is then dropped.
  void _endTry() {
    if (!_fetching) return;
    _submissions++;
    _submitting = false;
    _endFetch();
    _leave
      ?..cancel()
      ..end = const BrokenOff();
    _outcomeStands = true;
  }

  void _emptyField() {
    _leaveWaiting();
    _dropRead();
    _fieldError = null;
    _addressMasked = false;
    _setFieldText('');
  }

  void _onInput() {
    final text = input.text;
    if (text == _readText) return;
    final typed = !_loading && (text.length - _readText.length).abs() <= 1;
    _readText = text;
    final read = ++_reads;
    _errorTimer?.cancel();
    _addressMasked = false;
    if (_outcomeStands) {
      _outcomeStands = false;
      _killSwitchHolds = false;
      notifyListeners();
    }

    if (text.trim().isEmpty) {
      _leaveWaiting();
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
  Future<LoadedText> load(String text) {
    _dropRead();
    _fieldError = null;
    _readText = '';
    _recognition = Future.value(LoadedText.nothing);
    _loading = true;
    try {
      input.text = text;
      // The controller tells of no change where the field held [text] already.
      _onInput();
    } finally {
      _loading = false;
    }
    return _recognition;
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
    final link = await _readLink(text);
    // A newer edit, or a submit already under way, owns the answer.
    if (_disposed || read != _reads || _fetching || _added != null) {
      return LoadedText.nothing;
    }

    if (link case ImportedRoutingProfile(:final json) when !typed) {
      onRoutingProfile?.call(json);
      return LoadedText.nothing;
    }

    final isError =
        link is ImportedEncrypted ||
        link is ImportedSeveral ||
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
    // Out of a pasted message the field keeps the address alone.
    if (link case ImportedSubscription(
      :final url,
    ) when !typed && isFetchableUrl(url) && text.contains(_whitespace)) {
      _setFieldText(url);
    }
    notifyListeners();
    return _fieldError == null ? LoadedText.reads : LoadedText.unreadable;
  }

  void _apply(ImportedLink link) {
    switch (link) {
      case ImportedSubscription() || ImportedConfigs():
        _link = link;
        _fieldError = null;
      case ImportedEncrypted(:final app):
        _link = null;
        _encryptedFor = app;
        _fieldError = AddConfigFieldError.encrypted;
      case ImportedSeveral(:final links):
        _link = null;
        _severalLinks = links;
        _fieldError = AddConfigFieldError.several;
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
    return _runSubmission(_submit);
  }

  Future<AddConfigSubmission> _runSubmission(
    Future<AddConfigSubmission> Function() work,
  ) async {
    final submission = ++_submissions;
    _submitting = true;
    notifyListeners();
    try {
      return await work();
    } finally {
      if (submission == _submissions) {
        _submitting = false;
        if (!_disposed) notifyListeners();
      }
    }
  }

  Future<AddConfigSubmission> _submit() async {
    final ImportedLink link;
    String? wireguardConfigName;
    var answer = ordinaryDownload;
    // Cancel leaves the confirmation as it stands.
    if (_incoming case IncomingSubscription(:final url)) {
      answer = await _askToBypass(url);
      if (_disposed || answer.isCancelled) return const NothingSubmitted();
    }
    final confirmed = _incoming;
    switch (confirmed) {
      case IncomingServer(
        :final server,
        :final details,
        :final blob,
        wireguardConfigName: final receivedName,
      ):
        wireguardConfigName = receivedName;
        link = ImportedConfigs(
          !_isDeviceTransfer && _fingerprintPicked && details.setsFingerprint
              ? linkWithFingerprint(server.rawLink, _chosenFingerprint)
              : blob,
        );
      case IncomingConfigs(:final blob):
        link = ImportedConfigs(blob);
      case IncomingSubscription(:final url, :final maskedAddress):
        // The field shows the address masked, so it is not what is read.
        link = ImportedSubscription(url);
        _incoming = null;
        _link = link;
        _maskField(maskedAddress);
      case null:
        final pressed = input.text;
        link = await _readLink(pressed);
        if (_disposed) return const NothingSubmitted();
        // A keystroke can still land before the field is drawn locked.
        if (input.text != pressed) {
          _dropRead();
          _setFieldText(pressed);
        }
        _apply(link);
    }

    if (link case ImportedSubscription(
      :final url,
    ) when masksAddress && !_addressMasked) {
      if (Uri.tryParse(url.trim()) case final address?) {
        _maskField(maskedAddressOf(address));
      }
    }

    switch (link) {
      case ImportedSubscription(:final url):
        if (confirmed is! IncomingSubscription) {
          answer = await _askToBypass(url);
          if (_disposed || answer.isCancelled) return const NothingSubmitted();
        }
        return _fetchAllowed(url, answer.leave);

      case ImportedConfigs(:final blob):
        _storing = true;
        notifyListeners();
        try {
          final outcome = await _addConfigs(
            blob,
            wireguardConfigName: wireguardConfigName,
          );
          return ConfigsStored(outcome);
        } finally {
          _storing = false;
          if (!_disposed) notifyListeners();
        }

      case ImportedEncrypted() ||
          ImportedSeveral() ||
          ImportedUnreadable() ||
          ImportedRoutingProfile():
        return const NothingSubmitted();
    }
  }

  /// Step 3.1's Try again: the same subscription, asked again. The stepper does
  /// it by itself when the person is back from the provider's page. With
  /// [letThrough], a leave the person has given already, they are not asked for
  /// one.
  Future<AddConfigSubmission> tryAgain({FetchLeave? letThrough}) async {
    final url = _askedUrl;
    if (url == null || step != AddConfigStep.noServers || _submitting) {
      return const NothingSubmitted();
    }
    return _runSubmission(() async {
      if (letThrough != null) return _fetchAllowed(url, letThrough);
      final answer = await _askToBypass(url);
      if (_disposed || answer.isCancelled) return const NothingSubmitted();
      return _fetchAllowed(url, answer.leave);
    });
  }

  /// Fetches the subscription at [url], and asks again each time it leads to an
  /// address over plain `http` that [leave] does not name. A press during a
  /// connect is asked about only here, once that has ended with the kill switch
  /// holding.
  Future<AddConfigSubmission> _fetchAllowed(
    String url,
    FetchLeave? leave,
  ) async {
    final submission = _submissions;
    while (true) {
      final fetched = await _fetch(url, letThrough: leave);
      final isHeld = leave == null && _killSwitchHolds;
      if (!(isHeld || leave?.end is NeedsOrigin) ||
          askToBypass == null ||
          _abandoned ||
          _disposed ||
          submission != _submissions) {
        return fetched;
      }
      final answer = await _askToBypass(url, last: leave);
      if (_disposed ||
          submission != _submissions ||
          answer.isCancelled ||
          isHeld && answer.leave == null) {
        return fetched;
      }
      leave = answer.leave;
    }
  }

  /// Fetches the subscription at [url]. Where [_waiting] is the one it is a link
  /// of, [url] takes the place of its address and no second one appears; any
  /// other is an add of its own.
  Future<AddConfigSubmission> _fetch(
    String url, {
    FetchLeave? letThrough,
  }) async {
    final mended = switch (_waiting) {
      final waiting? when _isLinkOf(waiting, url) => waiting,
      _ => null,
    };
    if (mended == null) _leaveWaiting();
    final replacedId = switch (mended) {
      null when url.trim() == _replacingText?.trim() => replacedProviderId,
      final waiting? when url != waiting.url => waiting.providerId,
      _ => null,
    };
    _askedUrl = url;
    _fieldError = null;
    _killSwitchHolds = false;
    _leave = letThrough;
    _appIsTrying = false;
    _leftForPage = false;
    _fetching = true;
    notifyListeners();

    final submission = _submissions;
    bool isDropped() => _disposed || submission != _submissions;
    void onCreated(int providerId) {
      _createdProviderId = providerId;
      if (_abandoned) unawaited(_deleteSubscription(providerId));
    }

    final result =
        replacedId != null
            ? await _replaceSubscriptionLink(
              replacedId,
              url,
              onCreated: onCreated,
              cancelled: isDropped,
              letThrough: letThrough,
            )
            : await _addSubscription(
              url,
              onCreated: onCreated,
              cancelled: () => _abandoned || (mended != null && isDropped()),
              letThrough: letThrough,
            );
    if (isDropped()) return const SubscriptionNotFetched();
    _endFetch();
    switch (result) {
      case Err(failure: KillSwitchHolding()):
        _killSwitchHolds = true;
        _outcomeStands = true;
        notifyListeners();
        return const SubscriptionNotFetched();
      case Err(:final failure):
        _outcomeStands = mended != null;
        notifyListeners();
        return SubscriptionRefused(failure);
      case Ok(value: FirstFetchFailed(:final providerId, :final noServers)):
        _waiting = _WaitingSubscription(providerId, url, noServers);
        // The link was another subscription's, saved before.
        if (providerId != _createdProviderId) _createdProviderId = null;
        _outcomeStands = true;
        notifyListeners();
        return const SubscriptionNotFetched();
      case Ok(value: FirstFetchLanded(:final added)):
        _added = added;
        notifyListeners();
        return const SubscriptionAdded();
    }
  }

  /// The person went to the provider's page from step 3.1.
  void leaveForPage() => _leftForPage = true;

  /// No browser opened the page at [address], so there is no return to wait
  /// for, and it is no step while this stepper is open.
  void pageDidNotOpen(String address) {
    if (_disposed) return;
    _leftForPage = false;
    _unopenedPages.add(address);
    notifyListeners();
  }

  /// The provider's pages that no browser opened.
  Set<String> get unopenedPages => _unopenedPages;

  /// The app is on the screen again: true once after [leaveForPage], when what
  /// the page settled is worth a fetch.
  bool takeReturnFromPage() {
    final left = _leftForPage;
    _leftForPage = false;
    return left && step == AddConfigStep.noServers;
  }

  /// Takes what the app's own tries of [storedProviderId] came to while step
  /// 3.1 stands: the reason the last one met, and whether one runs now. While
  /// the field holds a link that is not stored, they are not about it.
  void followTries({required bool running, required NoServers? noServers}) {
    final waiting = _waiting;
    if (waiting == null || !linkIsStored || step != AddConfigStep.noServers) {
      return;
    }
    final reason = noServers ?? waiting.noServers;
    // A try that runs is not held, and what it comes to is an ordinary answer.
    if (running) {
      _killSwitchHolds = false;
      _leave = null;
    }
    if (running == _appIsTrying && identical(reason, waiting.noServers)) return;
    _appIsTrying = running;
    _waiting = _WaitingSubscription(waiting.providerId, waiting.url, reason);
    notifyListeners();
  }

  /// Shows the summary of servers that one of the app's own tries brought.
  void showArrived(AddedSubscription added) {
    if (!linkIsStored || step != AddConfigStep.noServers) return;
    // A subscription saved before has servers whatever the last download met.
    if (_leave?.end != null && added.providerId != _createdProviderId) return;
    _added = added;
    notifyListeners();
  }

  void _maskField(String maskedAddress) {
    _addressMasked = true;
    _setFieldText(maskedAddress);
  }

  /// Writes [text] into the field without reading it as typed or pasted.
  void _setFieldText(String text) {
    _readText = text;
    input.text = text;
  }

  @override
  void dispose() {
    _disposed = true;
    _leave?.cancel();
    _fetchEnded?.complete();
    _fetchEnded = null;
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
