// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/result.dart';
import '../../../core/ui/config_editor/config_editing_controller.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/net/response_policy.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/sources/config_blob.dart';
import '../../../data/sources/import_link.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../data/sources/payload_limit.dart';
import '../../../data/vpn/engine_support.dart';
import 'config_sender.dart';
import 'home_notifier.dart';
import 'qr_scanner.dart';
import 'send_to_tv_flow.dart';

/// The stepper's steps, named as K7 numbers them: empty (1), a raw config that
/// reads (2.1), a subscription link that reads (2.2), an http or local link
/// that warns (2.3), the first fetch (3), the first fetch that failed (3.1) and
/// the summary (4). A link from outside is described before any of them
/// (AM10, AM16): [linkConfirm]. K38's Send to TV is a step deeper than step 1:
/// [sendToTv].
enum AddConfigStep {
  sendToTv,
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

/// What the camera in the stepper's input shows: it is starting, it reads, the
/// user has not allowed it, or there is none to use.
enum AddConfigScan { starting, reading, denied, unavailable }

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
    ConfigSenderOpener? openSender,
  }) : _scanner = scanner,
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

  /// How Send to TV opens its link; null where the stepper offers no such way.
  final ConfigSenderOpener? _openSender;

  SendToTvFlow? _sendToTv;

  /// Steps left by ←: their link is closed, and their fields are disposed with
  /// this flow, since the body that holds them fades out after the step goes.
  final List<SendToTvFlow> _departedSendToTv = [];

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
  AddConfigScan? _scan;
  bool _canAskAgain = true;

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

  /// Shows [link]'s confirmation in this stepper, which is idle: the field
  /// is left as it was. A confirmation that stands, a Send to TV step, and a
  /// stepper that is submitting, storing, fetching or has fetched, are not
  /// interrupted: the link can be opened again from where it came.
  void confirmIncoming(IncomingImport link) {
    if (_incoming != null ||
        _sendToTv != null ||
        _submitting ||
        _storing ||
        _fetching ||
        _failed != null ||
        _added != null) {
      return;
    }
    _incoming = link;
    _chosenFingerprint = switch (link) {
      IncomingServer(:final details) => details.fingerprint,
      IncomingSubscription() => null,
    };
    _fingerprintPicked = false;
    notifyListeners();
  }

  /// Puts the text of several servers a link from outside carried in the field,
  /// as a paste of it would. Only when the stepper shows an empty field: nothing
  /// the user typed or pasted, is confirming, is scanning, is submitting or is
  /// fetching is replaced.
  void fillIncomingServers(String text) {
    if (step != AddConfigStep.empty ||
        input.text.isNotEmpty ||
        _scan != null ||
        _incoming != null ||
        _submitting ||
        _storing ||
        _fetching ||
        _failed != null ||
        _added != null) {
      return;
    }
    input.text = text;
  }

  AddConfigStep get step {
    if (_sendToTv != null) return AddConfigStep.sendToTv;
    if (_incoming != null) return AddConfigStep.linkConfirm;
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

  /// K38's Send to TV, while its step stands.
  SendToTvFlow? get sendToTv => _sendToTv;

  /// Step 1's «Send to TV» link shows while the field is empty: with a value
  /// in it the person is adding that here.
  bool get offersSendToTv =>
      _openSender != null &&
      _sendToTv == null &&
      step == AddConfigStep.empty &&
      input.text.isEmpty &&
      _scan == null;

  /// Goes a step deeper, to the form that opens the link.
  void openSendToTv() {
    final open = _openSender;
    if (open == null || !offersSendToTv) return;
    _sendToTv = SendToTvFlow(open: open, scanner: _scanner)
      ..addListener(notifyListeners);
    unawaited(_sendToTv!.scan?.start());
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

  /// Where the camera replaces the field, what it shows; null while the field
  /// is shown.
  AddConfigScan? get scan => _scan;

  /// What the live feed under [AddConfigScan.reading] is drawn from.
  CameraController? get scanCamera => _scanner?.cameraController;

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

  /// Swaps the field for the camera. Does nothing without a scanner.
  Future<void> startScanning() async {
    final scanner = _scanner;
    if (scanner == null || _fetching || _added != null) return;
    if (_scan != AddConfigScan.denied) {
      _scan = AddConfigScan.starting;
      notifyListeners();
    }

    final started = await scanner.start(_onScanned);
    if (_disposed || _scan == null) {
      await scanner.stop();
      return;
    }
    switch (started) {
      case ScannerReady():
        _scan = AddConfigScan.reading;
      case ScannerDenied(:final canAskAgain):
        _canAskAgain = canAskAgain;
        _scan = AddConfigScan.denied;
      case ScannerUnavailable():
        _scan = AddConfigScan.unavailable;
    }
    notifyListeners();
  }

  /// «Allow access»: asks again, or opens the system's settings once the
  /// system has stopped asking.
  Future<void> allowCamera() async {
    if (_scan != AddConfigScan.denied) return;
    if (_canAskAgain) return startScanning();
    await _scanner?.openSettings();
  }

  void enterManually() {
    if (_scan == null) return;
    _scan = null;
    unawaited(_scanner?.stop());
    notifyListeners();
  }

  void _onScanned(String text) {
    if (_disposed || _scan != AddConfigScan.reading) return;
    enterManually();
    input.text = text.trim();
  }

  void toggleFormats() {
    _formatsOpen = !_formatsOpen;
    notifyListeners();
  }

  Future<void> paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (_disposed || text == null || text.trim().isEmpty) return;
    enterManually();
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
    unawaited(_scanner?.stop());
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
