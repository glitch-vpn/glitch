// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import '../../../core/result.dart';
import '../../../data/net/response_policy.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/sources/config_blob.dart';
import '../../../data/sources/import_link.dart';
import '../../../data/sources/payload_limit.dart';
import 'home_notifier.dart';
import 'qr_scanner.dart';

/// The stepper's steps, named as K7 numbers them: empty (1), a raw config that
/// reads (2.1), a subscription link that reads (2.2), an http link that
/// warns (2.3), the first fetch (3), the first fetch that failed (3.1) and the
/// summary (4).
enum AddConfigStep {
  empty,
  rawConfig,
  subscription,
  insecureLink,
  fetching,
  fetchFailed,
  added,
}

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
    await parseOnWorker(text, _classify) ?? const ImportedUnreadable();

ImportedLink _classify(String text) {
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
    String initialText = '',
    QrScanner? scanner,
  }) : _scanner = scanner,
       _addSubscription = addSubscription,
       _deleteSubscription = deleteSubscription,
       _addConfigs = addConfigs,
       _readLink = readLink {
    input.addListener(_onInput);
    if (initialText.isNotEmpty) input.text = initialText;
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

  /// Null where there is no camera to scan with: the desktop.
  final QrScanner? _scanner;

  final TextEditingController input = TextEditingController();

  ImportedLink? _link;
  AddConfigFieldError? _fieldError;
  AddedSubscription? _added;
  FirstFetchFailed? _failed;
  int? _pendingProviderId;
  bool _abandoned = false;
  String _subscriptionAddress = '';
  bool _fetching = false;
  bool _storing = false;
  bool _formatsOpen = false;
  bool _disposed = false;
  String _readText = '';
  int _reads = 0;
  Timer? _errorTimer;
  AddConfigScan? _scan;
  bool _canAskAgain = true;

  AddConfigStep get step {
    if (_added != null) return AddConfigStep.added;
    if (_fetching) return AddConfigStep.fetching;
    if (_failed != null) return AddConfigStep.fetchFailed;
    return switch (_link) {
      ImportedSubscription(:final url) =>
        Uri.tryParse(url.trim())?.scheme == 'http'
            ? AddConfigStep.insecureLink
            : AddConfigStep.subscription,
      ImportedConfigs() => AddConfigStep.rawConfig,
      null ||
      ImportedEncrypted() ||
      ImportedUnreadable() ||
      ImportedRoutingProfile() => AddConfigStep.empty,
    };
  }

  AddConfigFieldError? get fieldError => _fieldError;
  AddedSubscription? get added => _added;

  /// What the first fetch came to, on step 3.1.
  FetchFailure? get fetchFailure => _failed?.failure;

  /// The address the first fetch was made for, kept once the field is gone.
  String get subscriptionAddress => _subscriptionAddress;

  bool get isDisposed => _disposed;

  /// Where the camera replaces the field, what it shows; null while the field
  /// is shown.
  AddConfigScan? get scan => _scan;

  /// What the live feed under [AddConfigScan.reading] is drawn from.
  CameraController? get scanCamera => _scanner?.cameraController;

  bool get storing => _storing;
  bool get formatsOpen => _formatsOpen;

  bool get canSubmit =>
      !_storing &&
      (step == AddConfigStep.rawConfig ||
          step == AddConfigStep.subscription ||
          step == AddConfigStep.insecureLink);

  /// The field and Paste stand disabled from the first fetch on.
  bool get fieldLocked =>
      step == AddConfigStep.fetching || step == AddConfigStep.fetchFailed;

  /// A recognised subscription link is work the user has done, a running fetch
  /// is a group not yet confirmed, and one whose first fetch failed is a group
  /// left to decide on: closing over any of them asks first.
  bool get asksBeforeClosing =>
      step == AddConfigStep.subscription ||
      step == AddConfigStep.insecureLink ||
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
    final typed = (text.length - _readText.length).abs() <= 1;
    _readText = text;
    final read = ++_reads;
    _errorTimer?.cancel();

    if (text.trim().isEmpty) {
      _link = null;
      _fieldError = null;
      notifyListeners();
      return;
    }
    _recognise(text, read, typed: typed);
  }

  /// Text that arrived in one piece (a paste, a link from the OS) is judged at
  /// once; a keystroke's error waits for [unreadableErrorDelay] of quiet.
  Future<void> _recognise(String text, int read, {required bool typed}) async {
    final link = await _readLink(text);
    // A newer edit, or a submit already under way, owns the answer.
    if (_disposed || read != _reads || _fetching || _added != null) return;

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
      return;
    }

    _apply(link);
    notifyListeners();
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
    if (!canSubmit) return const NothingSubmitted();

    final link = await _readLink(input.text);
    if (_disposed) return const NothingSubmitted();

    switch (link) {
      case ImportedSubscription(:final url):
        _subscriptionAddress = url;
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

  @override
  void dispose() {
    _disposed = true;
    _errorTimer?.cancel();
    unawaited(_scanner?.stop());
    input
      ..removeListener(_onInput)
      ..dispose();
    super.dispose();
  }
}
