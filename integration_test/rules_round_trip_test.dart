// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart' show RoutingRule;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/features/settings/presentation/routing_groups_list.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:patrol/patrol.dart';

import '../test/support/no_internet.dart';
import '../test/support/results.dart';
import 'provider_rules_arrive_test.dart' show listOfWork, openInTime;
import 'share_and_save_test.dart' show anotherApp, onceThere, receivedFile;
import 'subscription_moves_test.dart' show startProvider;
import 'support/another_program.dart';
import 'support/scenario.dart';

const _name = 'Work', _fileName = 'Work.json';
const _geoHost = 'geo.glitch.test';

/// On the home network, and read by no rule, so nothing asks for it.
const _homeGeoip = 'http://192.168.1.5/geoip.dat';

final _app = RuleSpec(
  kind: Platform.isAndroid ? RuleKind.app : RuleKind.process,
  value: Platform.isAndroid ? 'com.android.settings' : 'notepad.exe',
  outcome: RuleOutcome.direct,
);

const _ruleToServer = 'route domain:route.glitch.test to Harbor 01';

void main() {
  scenario('A group of rules exported to a file and deleted comes back from it '
      'without its rule to a server, and a page goes by its rule', (
    glitch,
  ) async {
    final servers = await glitch.startServers(['Harbor 01']);
    final geo = await startProvider(servers);
    geo.ruleFile = Future.value(listOfWork);
    await glitch.openForTheFirstTime();
    HttpOverrides.global = NoInternet(hosts: {_geoHost: geo.baseUri.port});
    await glitch.set((settings) => settings.setCatchAll(CatchAll.directAll));
    // On xray the rest of the group, with its address rule, DNS and domain
    // strategy, opens the site without the rule too.
    await glitch.set((settings) => settings.setEngineMode(EngineMode.mihomo));
    await glitch.set((settings) => settings.setDesktopAdvanced(true));
    await glitch.addSubscription();
    await glitch.finishFirstRun();
    final geosite = '${geo.ruleFileUri.replace(host: _geoHost, port: 443)}';
    await _addGroup(glitch, geositeUrl: geosite);
    final exported = await _group(glitch);
    expect(exported['rules'], contains(_ruleToServer));
    final files = await _SystemFiles.ofThisDevice(glitch);
    final menu = glitch.control(t.accessibility.moreOptions);
    final labels = t.settings.routing;

    await glitch.pressOn(glitch.control(t.navigation.settings));
    await glitch.press(labels.title);
    await glitch.press(_name);
    await glitch.pressOn(menu);
    await glitch.press(labels.group.export);
    await glitch.see(find.text(labels.group.exportWithout(n: 1)));
    await glitch.pressOn(
      find.widgetWithText(GlitchButton, labels.group.export),
    );
    await files.keepSaved();

    await glitch.pressOn(menu);
    await glitch.press(labels.group.delete);
    await glitch.see(find.text(labels.group.deleteTitle(name: _name)));
    await glitch.pressOn(find.widgetWithText(GlitchButton, t.common.delete));
    await glitch.see(_groupsWithout(_name));

    await glitch.press(labels.group.kNew);
    await glitch.press(labels.newGroup.fromFile);
    await files.pickKept();
    await glitch.press(labels.newGroup.create);
    await glitch.see(find.text(_name));
    expect(await _group(glitch), {
      'place': exported['place'],
      'switched on': true,
      'servers it applies to': 1,
      'geoip': _homeGeoip,
      'geosite': geosite,
      'DNS': '["tls://1.1.1.1","9.9.9.9"]',
      'DNS past the VPN': '["https://dns.quad9.net/dns-query","192.168.1.1"]',
      'DNS records': '{"nas.glitch.test":["192.168.1.9"]}',
      'domain strategy': 'ipifnonmatch',
      'rules': [
        'reject domain:ads.glitch.test',
        'direct ip:198.51.100.0/24',
        'direct ${_app.kind.name}:${_app.value}',
        'proxy geosite:work',
      ],
    });

    await glitch.pressOn(glitch.control(t.navigation.home));
    await glitch.connect();
    expect(await openInTime(glitch, site), servers.single.page);
  });
}

/// Adds a group with something in every part a file holds. Its category `work`
/// alone opens the site.
Future<void> _addGroup(Glitch glitch, {required String geositeUrl}) async {
  final repository = glitch.app.read(ruleRepositoryProvider);
  final providers =
      await glitch.app.read(configRepositoryProvider).loadProviders();
  final provider = providers.singleWhere((entry) => entry.servers.isNotEmpty);
  final server = provider.servers.single;
  final groupId = valueOf(
    await repository.createGroupFromRoutingLink(
      RoutingLinkImport(
        fromFile: true,
        rules: [
          const RuleSpec(
            kind: RuleKind.domain,
            value: 'ads.glitch.test',
            outcome: RuleOutcome.reject,
          ),
          const RuleSpec(
            kind: RuleKind.ip,
            value: '198.51.100.0/24',
            outcome: RuleOutcome.direct,
          ),
          _app,
          const RuleSpec(
            kind: RuleKind.geosite,
            value: 'work',
            outcome: RuleOutcome.proxy,
          ),
        ],
        geoipUrl: _homeGeoip,
        geositeUrl: geositeUrl,
        dnsServers: const ['tls://1.1.1.1', '9.9.9.9'],
        dnsDirectServers: const [
          'https://dns.quad9.net/dns-query',
          '192.168.1.1',
        ],
        dnsRecords: const {
          'nas.glitch.test': ['192.168.1.9'],
        },
        domainStrategy: 'ipifnonmatch',
      ),
      _name,
      defaultGroupTitle: t.settings.routing.userRules,
      serverGroupIds: {provider.provider.id},
    ),
  );
  valueOf(
    await repository.addRule(
      groupId: groupId,
      kind: RuleKind.domain,
      value: 'route.glitch.test',
      outcome: RuleOutcome.route,
      target: RouteTarget.server(serverId: server.id, name: server.name),
    ),
  );
}

/// The group [_name] as its page draws it.
Future<Map<String, Object?>> _group(Glitch glitch) async {
  final groups = await glitch.app.read(ruleRepositoryProvider).loadGroups();
  final entry = groups.singleWhere((entry) => entry.label == _name);
  final group = entry.group;
  String target(RoutingRule rule) => switch (entry.targets[rule.id]) {
    RouteTarget(serverId: _?, :final name) => ' to $name',
    _ => '',
  };
  return {
    'place': groups.indexOf(entry),
    'switched on': group.enabled,
    'servers it applies to': entry.serverGroupIds?.length ?? 'every one',
    'geoip': group.geoipUrl,
    'geosite': group.geositeUrl,
    'DNS': group.dnsServers,
    'DNS past the VPN': group.dnsDirectServers,
    'DNS records': group.dnsHosts,
    'domain strategy': group.domainStrategy,
    'rules': [
      for (final rule in entry.rules)
        '${rule.outcome.name} ${rule.kind.name}:${rule.value}${target(rule)}',
    ],
  };
}

Finder _groupsWithout(String name) => find.byWidgetPredicate(
  (widget) => widget is NewGroupAction && find.text(name).evaluate().isEmpty,
  description: 'the groups without «$name»',
);

/// Where the system puts a file the app saves, and where a person picks it.
abstract interface class _SystemFiles {
  static Future<_SystemFiles> ofThisDevice(Glitch glitch) async =>
      Platform.isAndroid
          ? await _AndroidFiles.empty(glitch.android!)
          : FileSelectorPlatform.instance = _FileWindows(glitch);

  /// Ends when the file the app has just handed over is kept.
  Future<void> keepSaved();

  Future<void> pickKept();
}

/// Shares the file with another app, whose copy goes to Downloads.
class _AndroidFiles implements _SystemFiles {
  _AndroidFiles._(this._android);

  // The scan below finds no file by a path under /sdcard.
  static const _kept = '/storage/emulated/0/Download/$_fileName';

  final AndroidAutomator _android;

  static Future<_AndroidFiles> empty(AndroidAutomator android) async {
    await runInAndroid('rm -f $receivedFile $_kept');
    return _AndroidFiles._(android);
  }

  @override
  Future<void> keepSaved() async {
    final takers = await runInAndroid(
      'cmd package query-activities --components '
      '-a android.intent.action.SEND -t application/json',
    );
    // Android asks nothing where one app alone takes such a file.
    if (const LineSplitter().convert(takers).length > 1) {
      await _android.tap(AndroidSelector(text: anotherApp));
    }
    expect(await onceThere('cat $receivedFile'), contains(_name));
    expect(await runInAndroid('cp $receivedFile $_kept'), isEmpty);
    // Android's list of recent files, which the picker opens on, waits for it.
    final scanned = await runInAndroid(
      'content call --uri content://media --method scan_file --arg $_kept',
    );
    expect(scanned, isNot(contains('null')), reason: 'the file is listed');
  }

  @override
  Future<void> pickKept() => _android.tap(AndroidSelector(text: _fileName));
}

/// Answers for the windows of Windows, which a test cannot press: a file is
/// saved to a folder of the scenario's own and picked there.
class _FileWindows extends FileSelectorPlatform implements _SystemFiles {
  _FileWindows(this._glitch) {
    addTearDown(() => _folder.delete(recursive: true));
  }

  final Glitch _glitch;
  final _folder = Directory.systemTemp.createTempSync('glitch_files');

  File get _kept => File('${_folder.path}/$_fileName');

  @override
  Future<FileSaveLocation?> getSaveLocation({
    List<XTypeGroup>? acceptedTypeGroups,
    SaveDialogOptions options = const SaveDialogOptions(),
  }) async => FileSaveLocation('${_folder.path}/${options.suggestedName}');

  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async => XFile(_kept.path);

  @override
  Future<void> keepSaved() => _glitch.see(
    find.byElementPredicate(
      (element) =>
          element.widget is NewGroupAction &&
          _kept.existsSync() &&
          _kept.lengthSync() > 0,
      description: 'the groups, with $_fileName saved',
    ),
  );

  @override
  Future<void> pickKept() async {}
}
