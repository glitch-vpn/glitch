// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/system_start.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/data/vpn/traffic_block.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/server_actions.dart';
import 'package:glitch/main.dart' as app;

import '../../test/support/awg_forms.dart';
import '../../tool/fake_provider/vless_server.dart';

/// The page of `tool/awg_server`, which only its own VPN opens.
const _pageOfServer = '203.0.113.1';

/// The app as a person who already uses it left it, for installed.Tests.ps1:
/// the subscription of the provider beside it is added, then either the VPN is
/// on with Connect on launch and Kill switch, or System proxy is chosen.
///
/// Arguments: a [ConnectionMode]'s name, an [EngineMode]'s, the file that says
/// how it went, and any of `open` for a VPN without Kill switch, `told`, and the
/// address of one more subscription. Once the VPN is on, it uses and pings the server that
/// comes in a file beside that one, since no other program presses Ping here; with
/// `told` or that subscription it does what [_doAsTold] reads instead.
Future<void> main(List<String> arguments) async {
  final [mode, engine, record, ...rest] = arguments;
  final subscription =
      rest.where((argument) => argument.startsWith('https://')).firstOrNull;
  await app.main(const []);
  await withSystemStartContainer((container) async {
    var outcome = 'ready';
    String? killSwitchOnAt;
    try {
      await _seed(
        container,
        ConnectionMode.values.byName(mode),
        EngineMode.values.byName(engine),
        killSwitch: !rest.contains('open'),
        subscription: subscription,
        onKillSwitchOn: () => killSwitchOnAt = '${DateTime.now()}',
      );
    } on Object catch (error) {
      outcome = 'failed: $error';
    }
    final logs = container.read(vpnServiceProvider).recentLogs;
    File(record).writeAsStringSync(
      [
        for (final line in logs)
          '${line.at} ${line.level.name} ${line.component} ${line.message}',
        if (killSwitchOnAt != null) 'Kill switch on at $killSwitchOnAt',
        outcome,
      ].join('\n'),
    );
    final isTold = subscription != null || rest.contains('told');
    if (outcome == 'ready' && isTold) {
      await _doAsTold(container, record);
    } else if (outcome == 'ready' && mode == ConnectionMode.vpn.name) {
      await _pingServerInUse(
        container,
        EngineMode.values.byName(engine),
        record,
      );
    }
  });
}

/// Does what comes in `<record>.do`, one of [_do]'s, and adds a line to
/// `<record>.seen` each time what the app shows of it is another.
Future<void> _doAsTold(ProviderContainer container, String record) async {
  final told = File('$record.do');
  final seen = File('$record.seen');
  void see(String line) => seen.writeAsStringSync(
    '${DateTime.now()} $line\n',
    mode: FileMode.append,
  );
  // Nothing else holds the list while its page is closed.
  container.listen(subscriptionsProvider, (_, _) {});
  var last = '';
  while (true) {
    if (told.existsSync()) {
      final words = told.readAsStringSync().trim().split(' ');
      told.deleteSync();
      // An update goes on while the next word comes.
      unawaited(
        _do(container, words, (event) {
          see(event);
          last = '';
        }).catchError(
          (Object error) => see('failed at ${words.join(' ')}: $error'),
        ),
      );
    }
    final shown = _shown(container);
    if (shown != last) see(last = shown);
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

Future<void> _do(
  ProviderContainer container,
  List<String> words,
  void Function(String) see,
) async {
  final home = container.read(homeControllerProvider.notifier);
  final killSwitch = container.read(windowsKillSwitchProvider.notifier);
  switch (words) {
    case ['connect']:
      _done(await home.connect());
    case ['connect', final engine]:
      final settings = container.read(settingsRepositoryProvider);
      _done(await settings.setEngineMode(EngineMode.values.byName(engine)));
      _done(await home.connect());
    case ['connect', final engine, final link]:
      final settings = container.read(settingsRepositoryProvider);
      _done(await settings.setEngineMode(EngineMode.values.byName(engine)));
      // Added already the second time.
      await home.addConfigs(link);
      final name = Uri.decodeComponent(Uri.parse(link).fragment);
      final groups =
          await container.read(configRepositoryProvider).loadProviders();
      final server = groups
          .expand((group) => group.servers)
          .singleWhere((server) => server.name == name);
      _done(await home.selectServer(server.id));
      _done(await home.connect());
    case ['disconnect']:
      await home.disconnect();
    case ['close']:
      await _closeInternet(container);
    case ['open']:
      _applied(await killSwitch.turnOff());
    case ['add', final host]:
      _done(await home.addSubscription('http://$host'));
    case ['add', final host, 'through', ...final path]:
      await _downloadThrough(
        container,
        File(path.join(' ')).readAsStringSync(),
      );
      final added = _done(await home.addSubscription('http://$host'));
      if (added is! FirstFetchLanded) throw StateError('$added');
    // As a computer that was off for two days finds it.
    case ['age', final host]:
      final database = container.read(appDatabaseProvider);
      final then = Value(DateTime.now().subtract(const Duration(days: 2)));
      final id = _subscriptionAt(container, host);
      await (database.update(database.subscriptions)..where(
        (row) => row.providerId.equals(id),
      )).write(SubscriptionsCompanion(lastFetchAt: then, lastSuccessAt: then));
    case ['update', final host]:
      final onHome = _find((widget) => widget is HomeShell)!;
      await refreshProvider(
        onHome,
        _subscriptionAt(container, host),
        onUpdated: () => see('applied: $host'),
      );
    case ['press', 'Try', 'again']:
      final toast = _toast()!;
      if (toast.actionLabel != 'Try again') throw StateError('No Try again');
      toast.onAction!();
      see('pressed Try again');
    case ['press', final label]:
      final dialog = _find((widget) => widget is GlitchDialog)!;
      final button = _find(
        (widget) => widget is GlitchButton && widget.label == label,
        within: dialog,
      );
      (button!.widget as GlitchButton).onPressed!();
    case ['through', final host]:
      final group = await container
          .read(configRepositoryProvider)
          .loadProvider(_subscriptionAt(container, host));
      _done(
        await container
            .read(settingsRepositoryProvider)
            .setUpdateServer(SelectedServer(group!.servers.first.id)),
      );
    default:
      throw ArgumentError('$words');
  }
}

/// With the switch on and no VPN, adding a server starts no ping. Wait for
/// the choice the download reads, which arrives after the write.
Future<void> _downloadThrough(ProviderContainer container, String conf) async {
  final settings = container.read(settingsRepositoryProvider);
  final configs = container.read(configRepositoryProvider);
  _done(await settings.setEngineMode(EngineMode.auto));
  final added = await container
      .read(homeControllerProvider.notifier)
      .addConfigs(conf);
  if (added.added != 1) throw StateError('The server was not added');
  final saved = [
    for (final group in await configs.loadProviders()) ...group.servers,
  ].singleWhere((server) => server.protocol == ServerProtocol.amneziaWg);
  final choice = SelectedServer(saved.id);
  _done(await settings.setUpdateServer(choice));
  await _until(
    () => container.read(preferencesProvider).value?.updateServer == choice,
  );
  if (!await container.read(chosenServerCarriesPastKillSwitchProvider.future)) {
    throw StateError('AmneziaWG cannot carry the download');
  }
}

int _subscriptionAt(ProviderContainer container, String host) =>
    container
        .read(subscriptionsProvider)
        .requireValue
        .values
        .singleWhere((subscription) => subscription.subscriptionHost == host)
        .providerId;

GlitchToast? _toast() =>
    _find((widget) => widget is GlitchToast)?.widget as GlitchToast?;

String _shown(ProviderContainer container) {
  final yesterday = DateTime.now().subtract(const Duration(days: 1));
  final scheduler = container.read(refreshSchedulerProvider);
  final updated = <String>[];
  final answers = <String>[];
  for (final subscription
      in container.read(subscriptionsProvider).value?.values ??
          const <SubscriptionWithProvider>[]) {
    final id = subscription.providerId;
    final host = subscription.subscriptionHost;
    if (subscription.lastSuccessAt?.isAfter(yesterday) ?? false) {
      updated.add(host);
    }
    final answer = scheduler.lastAnswer(id);
    answers.add(
      [
        host,
        'open=${scheduler.trying.value.contains(id)}',
        'last=${answer == null ? 'none' : answer.failure ?? 'ok'}',
        if (answer?.noServers case final reason?) reason.reason.name,
        if (answer?.wasCutOff ?? false) 'cut off',
      ].join(' '),
    );
  }
  final toast = _toast();
  final dialog = _find((widget) => widget is GlitchDialog)?.widget;
  final killSwitch = container.read(windowsKillSwitchProvider);
  return [
    container.read(connectionPhaseProvider).name,
    killSwitch.on && !killSwitch.awaitingKeepDecision ? 'closed' : 'open',
    'answers: ${answers.join(' | ')}',
    if (toast != null)
      'toast: ${[toast.title, toast.message, toast.actionLabel].nonNulls.join(' / ').replaceAll(RegExp(r'[\r\n]+'), ' ')}',
    'updated: ${updated.join(' ')}',
    if (dialog is GlitchDialog) 'asks: ${dialog.title}',
  ].join(', ');
}

/// The last element of the app, or of [within], whose widget [isIt].
Element? _find(bool Function(Widget widget) isIt, {Element? within}) {
  Element? found;
  void look(Element element) {
    if (isIt(element.widget)) found = element;
    element.visitChildren(look);
  }

  look(within ?? WidgetsBinding.instance.rootElement!);
  return found;
}

/// Uses the server whose config is in `<record>.server` for as long as that file
/// is there, and pings it by itself and with the others once `<record>.ping` is.
/// The pings it shows then are in `<record>.pinged`. `<record>.ping` goes once
/// the app is as it was.
Future<void> _pingServerInUse(
  ProviderContainer container,
  EngineMode engine,
  String record,
) async {
  final config = File('$record.server');
  await _until(config.existsSync);
  final settings = container.read(settingsRepositoryProvider);
  final configs = container.read(configRepositoryProvider);
  final home = container.read(homeControllerProvider.notifier);
  final conf = config.readAsStringSync();
  final added = await home.addConfigs(
    engine == EngineMode.xray ? xrayWireGuard(conf) : conf,
  );
  if (added.added != 1) throw StateError('The server was not added');
  final servers = [
    for (final group in await configs.loadProviders()) ...group.servers,
  ];
  final used = servers.singleWhere(
    (server) => server.protocol != ServerProtocol.vless,
  );
  _done(await settings.setProbeAddress('http://$_pageOfServer'));
  _done(await home.selectServer(used.id));
  final press = File('$record.ping');
  await _until(press.existsSync);
  final pings = <int?>[];
  for (final pressed in [
    [used],
    servers,
  ]) {
    _done(await home.measureServersPings(pressed));
    final group = await configs.loadProvider(used.providerId);
    pings.add(
      group!.servers.singleWhere((server) => server.id == used.id).lastPingMs,
    );
  }
  File('$record.pinged').writeAsStringSync(pings.join(' '));
  await _until(() => !config.existsSync());
  _done(await settings.setProbeAddress('http://$pingBehindServer'));
  final other = servers.firstWhere((server) => server.id != used.id);
  _done(await home.selectGroupAuto(ProviderGroupKey(other.providerId)));
  _done(await home.deleteServer(used.id));
  press.deleteSync();
}

Future<void> _until(bool Function() holds) async {
  while (!holds()) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

Future<void> _seed(
  ProviderContainer container,
  ConnectionMode mode,
  EngineMode engine, {
  required bool killSwitch,
  required String? subscription,
  required void Function() onKillSwitchOn,
}) async {
  final settings = container.read(settingsRepositoryProvider);
  final vpn = container.read(vpnServiceProvider);
  final home = container.read(homeControllerProvider.notifier);
  await container.read(vpnInitializationProvider.future);
  await vpn.setLogLevel(LogLevelChoice.debug);

  _done(await settings.markFirstRunDone());
  _done(await settings.setProbeAddress('http://$pingBehindServer'));
  _done(await settings.setConnectionMode(mode));
  _done(await settings.setEngineMode(engine));
  _done(await settings.setConnectOnLaunch(mode == ConnectionMode.vpn));
  if (mode == ConnectionMode.vpn) {
    // GitHub asks its runner every minute whether the job still runs, and
    // cancels one it cannot reach. The person's rule keeps that way open.
    final rules = container.read(ruleRepositoryProvider);
    _done(
      await rules.addRule(
        groupId: await rules.defaultGroupId(),
        kind: RuleKind.domain,
        value: 'actions.githubusercontent.com',
        outcome: RuleOutcome.direct,
      ),
    );
  }
  final added = _done(
    await home.addSubscription('http://127.0.0.1:18580/sub/live'),
  );
  if (added is! FirstFetchLanded) throw StateError('$added');
  if (subscription != null) {
    final live = added.added.providerId;
    _done(await home.addSubscription(subscription));
    _done(await home.selectGroupAuto(ProviderGroupKey(live)));
  }
  if (mode != ConnectionMode.vpn) {
    // Its window's close is the app's end here.
    final tray = container.read(windowsTrayPreferencesProvider.notifier);
    _done(await tray.set(WindowsTraySwitch.minimizeOnClose, false));
    return;
  }

  if (killSwitch) {
    await _closeInternet(container, onKillSwitchOn: onKillSwitchOn);
  }
  _done(await automaticConnect(container, null, connectionMode: mode));
}

/// Turns Kill switch on and keeps it.
Future<void> _closeInternet(
  ProviderContainer container, {
  void Function()? onKillSwitchOn,
}) async {
  final killSwitch = container.read(windowsKillSwitchProvider.notifier);
  _applied(await killSwitch.turnOn());
  onKillSwitchOn?.call();
  await _until(
    () => container.read(windowsKillSwitchProvider).awaitingKeepDecision,
  );
  _applied(await killSwitch.keep());
}

T _done<T>(Result<T, Object> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw StateError('$failure'),
};

void _applied(TrafficBlockAnswer answer) {
  if (answer != TrafficBlockAnswer.applied) throw StateError('$answer');
}
