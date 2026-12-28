// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/utils/untrusted_input.dart' show displayedText;
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show ConnectionMode;
import '../../../data/live_session.dart';
import '../../../data/net/fetch_leave.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/let_through_offer.dart';
import '../application/live_node.dart';

/// The most characters of a subscription's name in the question, so its title
/// keeps to two lines and its end is read (K15).
const _nameLimit = 24;

String _shortName(String name) {
  final shown = displayedText(name).characters;
  return shown.length > _nameLimit
      ? '${shown.take(_nameLimit - 1).toString().trimRight()}…'
      : shown.toString();
}

/// The question a press on Update, Update all or Add asks while the kill switch
/// holds with no VPN up (K15): whether to download past it. A press that has its
/// way through the VPN, or that nothing can be let past, asks nothing and goes
/// the ordinary way.
class BypassKillSwitch {
  BypassKillSwitch(BuildContext context)
    : _container = ProviderScope.containerOf(context, listen: false),
      _navigator = Navigator.of(context),
      _translations = context.t;

  final ProviderContainer _container;
  final NavigatorState _navigator;
  final Translations _translations;

  Future<bool> _isOffered() async {
    if (defaultTargetPlatform != TargetPlatform.windows) return false;
    await _container.read(fetchPassSupportedProvider.future);
    // A stopped service has yet to say whether the chosen server carries it.
    await windowsHoldsPressedDownload(_container);
    return _navigator.mounted && _container.read(letThroughOfferedProvider);
  }

  /// Whether what was just allowed still needs its leave: a connect that began
  /// under the question is waited for, and may have brought the VPN up.
  Future<bool> _needsLeave() async {
    await _container.read(homeControllerProvider.notifier).connectionSettled();
    return _isOffered();
  }

  /// Asks about a link that is being added.
  Future<BypassAnswer> askToAdd(String url, {FetchLeave? last}) => _askOne(
    url,
    last: last,
    title: _translations.subscription.bypassKillSwitch.add,
    verb: _translations.addConfig.submit,
    isAdded: true,
  );

  /// Asks about an update of the subscription [name] at [url].
  Future<BypassAnswer> askToUpdate(
    String url, {
    required String name,
    FetchLeave? last,
  }) => _askOne(
    url,
    last: last,
    title: _translations.subscription.bypassKillSwitch.update(
      name: _shortName(name),
    ),
    verb: _translations.serverSelection.update,
    isAdded: false,
  );

  Future<BypassAnswer> _askOne(
    String url, {
    required FetchLeave? last,
    required String title,
    required String verb,
    required bool isAdded,
  }) async {
    final origin = switch (last?.end) {
      NeedsOrigin(:final origin) => origin,
      _ => letThroughOriginOf(url),
    };
    if (origin == null || !await _isOffered()) return ordinaryDownload;

    final words = _translations.subscription.bypassKillSwitch;
    final host = origin.authority;
    if (!await _ask(
      title: title,
      request:
          origin.isScheme('https')
              ? words.request(host: host)
              : words.requestUnencrypted(host: host),
      verb: verb,
      isAdded: isAdded,
    )) {
      return (isCancelled: true, leave: null);
    }
    return (
      isCancelled: false,
      leave:
          await _needsLeave() ? FetchLeave({...?last?.origins, origin}) : null,
    );
  }

  /// Asks once about an update of all the subscriptions at [urls], by their
  /// providers' ids: a leave for each that can be let past, or null where they
  /// all go the ordinary way.
  Future<({bool isCancelled, Map<int, FetchLeave>? leaves})> askToUpdateAll(
    Map<int, String> urls,
  ) async {
    const ordinary = (isCancelled: false, leaves: null);
    final origins = {
      for (final MapEntry(key: id, value: url) in urls.entries)
        if (letThroughOriginOf(url) case final origin?) id: origin,
    };
    if (origins.isEmpty || !await _isOffered()) return ordinary;

    final words = _translations.subscription.bypassKillSwitch;
    final areEncrypted = origins.values.every(
      (origin) => origin.isScheme('https'),
    );
    if (!await _ask(
      title: words.updateAll,
      request: areEncrypted ? words.requests : words.requestsPartlyUnencrypted,
      verb: _translations.serverSelection.updateAll,
      isAdded: false,
    )) {
      return (isCancelled: true, leaves: null);
    }
    if (!await _needsLeave()) return ordinary;
    return (
      isCancelled: false,
      leaves: {
        for (final MapEntry(key: id, value: origin) in origins.entries)
          id: FetchLeave({origin}, reachesAnyHttp: !areEncrypted),
      },
    );
  }

  /// Whether a press of Connect would start the VPN. The kill switch refuses a
  /// proxy, and after a failed connect Home says what else to do.
  bool get _canConnect =>
      _container.read(connectionPhaseProvider) ==
          ConnectionPhase.disconnected &&
      _container.read(statusModeProvider) == ConnectionMode.vpn &&
      anyServers(_container.read(serverGroupsProvider()).value ?? const []);

  /// [request] says what goes without the VPN. The way through it is named
  /// where [_canConnect].
  Future<bool> _ask({
    required String title,
    required String request,
    required String verb,
    required bool isAdded,
  }) {
    final words = _translations.subscription.bypassKillSwitch;
    final context = _navigator.context;
    Future<bool> ask() => showGlitchDialog(
      context,
      title: title,
      body:
          !_canConnect
              ? request
              : isAdded
              ? words.connectToLoad(request: request)
              : words.connectToUpdate(request: request),
      cancel: _translations.common.cancel,
      verb: verb,
      icon: context.tokens.icons.blocked,
      tone: GlitchDialogTone.neutral,
      mode: context.shellMode,
    );
    return _container.read(bypassQuestionOpenProvider.notifier).ask(ask);
  }
}
