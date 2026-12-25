// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/session_geo_lists.dart';
import 'package:glitch/data/vpn/session_routing.dart';
import 'package:glitch/features/settings/application/standard_routing.dart'
    show adsGeositeTag;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/geo_downloads.dart';
import '../../support/home_harness.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';
import '../../support/until.dart';

void main() {
  test(
    'a refused renewal of the app\'s own file is passed over for the carried '
    'one, and the session that runs without its list still says so',
    () async {
      final db = inMemoryStore();
      final folder = await Directory.systemTemp.createTemp('session_lists_');
      addTearDown(() => folder.delete(recursive: true));
      final renewal = 'ab' * 32;
      final namespace = geoNamespaceOf(renewal);
      await holdGeoFile(db, builtInGeosite.url, GeoTagKind.site, [
        adsGeositeTag,
      ], sha256: renewal);
      final rules = RuleRepository(db);
      final groupId = await rules.defaultGroupId();
      valueOf(
        await rules.addRule(
          groupId: groupId,
          kind: RuleKind.geosite,
          value: adsGeositeTag,
          outcome: RuleOutcome.reject,
        ),
      );
      final read = '$groupId geosite:$adsGeositeTag';
      final name = 'geosite:$namespace$adsGeositeTag';
      valueOf(
        await SettingsRepository(db).setConnectedServerIds(
          [1],
          routing: SessionRouting(
            scope: const ProviderServers(1),
            digest: 'took',
            geoLists: {read: name},
          ),
        ),
      );
      final vpn =
          FakeVpnService()
            ..unreadGeoLists = {name}
            ..emit(VpnStatus.connected);
      final container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          appFoldersProvider.overrideWithValue(
            AppFolders(portableDataDirectory: folder),
          ),
        ],
      );

      container.listen(sessionGeoListsProvider, (_, _) {});
      await until(() => container.read(sessionGeoListsProvider) != null);

      final downloads = container.read(geoPipelineProvider).downloads;
      expect(downloads.isPassedOver(namespace), isTrue);
      expect(downloads.unread, {read: builtInGeosite.url});
    },
  );
}
