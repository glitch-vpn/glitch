// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/background_refresh_host.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/notice_pusher.dart';
import 'package:glitch_vpn/data/updates/app_update.dart';
import 'package:glitch_vpn/data/updates/app_update_checker.dart';

final _refOf = Provider<Ref>((ref) => ref);

class _RecordingPusher implements NoticePusher {
  final calls = <String>[];

  @override
  Future<void> push() async => calls.add('push');

  @override
  Future<void> syncChannels() async {}

  @override
  Future<void> cancel(Iterable<int> noticeIds) async {}
}

void main() {
  late AppDatabase db;
  late _RecordingPusher pusher;
  late String answer;
  late int reads;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.inMemory();
    pusher = _RecordingPusher();
    answer = '{"version":"9.9.9","security":false,"notes":{}}';
    reads = 0;
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appVersionProvider.overrideWithValue('1.0.0'),
        noticePusherProvider.overrideWithValue(pusher),
        appUpdateCheckerProvider.overrideWith(
          (ref) => AppUpdateChecker(
            runningVersion: '1.0.0',
            installedFromPlay: () async => false,
            settings: ref.watch(settingsRepositoryProvider),
            notices: ref.watch(noticeRepositoryProvider),
            clock: DateTime.now,
            fetch: () async {
              reads++;
              return answer;
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(db.close);
  });

  test('a run the job asks for refreshes, checks for a new version once a '
      'day and pushes what it recorded', () async {
    final ref = container.read(_refOf);

    await runDueRefresh(ref);
    await runDueRefresh(ref);

    expect(reads, 1);
    expect(pusher.calls, ['push', 'push']);
    final notice =
        await container.read(noticeRepositoryProvider).newestVersion();
    expect(notice?.version, '9.9.9');
    expect(notice?.readAt, isNull);
  });

  test('a check that fails does not stop the push', () async {
    answer = 'not json';

    await runDueRefresh(container.read(_refOf));

    expect(pusher.calls, ['push']);
  });
}
