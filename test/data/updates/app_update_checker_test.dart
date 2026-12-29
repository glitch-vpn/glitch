// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/updates/app_update.dart' show releasePageUrl;
import 'package:glitch/data/updates/app_update_checker.dart';
import 'package:glitch/data/updates/release_manifest.dart';

import '../../support/stored_notices.dart';

String _release({
  String version = '1.4.0',
  bool security = false,
  bool play = true,
}) => jsonEncode({
  'version': version,
  'security': security,
  'play': play,
  'notes': {'en': 'Faster start.\nFewer drops.', 'ru': 'Быстрее.'},
});

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late DateTime now;
  late int fetches;
  late String? Function() answer;
  var fromPlay = false;
  var fromPlayThrows = false;

  AppUpdateChecker checker({
    String running = '1.3.0',
    bool Function()? throughTunnel,
  }) => AppUpdateChecker(
    throughTunnel: throughTunnel,
    runningVersion: running,
    installedFromPlay: () async {
      if (fromPlayThrows) throw StateError('no install source');
      return fromPlay;
    },
    settings: settings,
    notices: NoticeRepository(db, clock: () => now),
    clock: () => now,
    fetch: () async {
      fetches++;
      return answer();
    },
  );

  setUp(() async {
    db = AppDatabase.inMemory();
    settings = SettingsRepository(db);
    now = DateTime(2026, 12, 4, 9);
    fetches = 0;
    fromPlay = false;
    answer = _release;
  });

  tearDown(() => db.close());

  Future<List<Notice>> standing() =>
      storedNotices(db, kind: NoticeKind.newVersion);

  test('a newer version is recorded with its security flag', () async {
    answer = () => _release(security: true);
    final result = await checker().checkDaily();

    expect(result, isA<UpdateCheckFound>());
    final notice = (await standing()).single;
    expect(notice.version, '1.4.0');
    expect(notice.security, isTrue);
  });

  test('the running version clears the notice', () async {
    await checker().checkDaily();
    now = now.add(const Duration(days: 2));

    final result = await checker(running: '1.4.0').checkDaily();

    expect(result, isA<UpdateCheckCurrent>());
    expect(await standing(), isEmpty);
  });

  test('a check within the day asks nothing', () async {
    await checker().checkDaily();
    now = now.add(const Duration(hours: 23));
    final again = await checker().checkDaily();

    expect(again, isA<UpdateCheckSkipped>());
    expect(fetches, 1);

    now = now.add(const Duration(hours: 2));
    await checker().checkDaily();
    expect(fetches, 2);
  });

  test('the switch off stops the daily check but not Check now', () async {
    await settings.setAppUpdateChecks(false);

    expect(await checker().checkDaily(), isA<UpdateCheckSkipped>());
    expect(fetches, 0);

    expect(await checker().checkNow(), isA<UpdateCheckFound>());
    expect(fetches, 1);
  });

  test('a Play install hears of a version only once Play has it', () async {
    fromPlay = true;
    answer = () => _release(play: false);
    expect(await checker().checkDaily(), isA<UpdateCheckCurrent>());
    expect(await standing(), isEmpty);

    now = now.add(const Duration(days: 1));
    answer = () => _release(play: true);
    expect(await checker().checkDaily(), isA<UpdateCheckFound>());
    expect(await standing(), hasLength(1));
  });

  test('another install is told whether or not Play has it', () async {
    answer = () => _release(play: false);
    expect(await checker().checkDaily(), isA<UpdateCheckFound>());
  });

  test('an older or equal version is not an update', () async {
    answer = () => _release(version: '1.3.0');
    expect(await checker().checkNow(), isA<UpdateCheckCurrent>());
    answer = () => _release(version: '1.2.9');
    expect(await checker().checkNow(), isA<UpdateCheckCurrent>());
  });

  test('while no full release is out a candidate is up to date', () async {
    answer = () => null;
    expect(
      await checker(running: '1.0.0-rc.1').checkNow(),
      isA<UpdateCheckCurrent>(),
    );
    expect(await standing(), isEmpty);
  });

  test('that answer is a failure on a full release, and the notice of a newer '
      'one stays', () async {
    await checker().checkNow();
    answer = () => null;

    expect(await checker().checkNow(), isA<UpdateCheckFailed>());
    expect((await standing()).single.version, '1.4.0');
  });

  group('GitHub\'s answer', () {
    late HttpServer server;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) {
        final response = request.response..statusCode = HttpStatus.notFound;
        if (request.uri.path == '/latest-lacks-file') {
          response
            ..statusCode = HttpStatus.found
            ..headers.set(HttpHeaders.locationHeader, '/asset');
        }
        if (request.uri.path == '/busy') {
          response.statusCode = HttpStatus.serviceUnavailable;
        }
        unawaited(response.close());
      });
    });
    tearDown(() => server.close(force: true));

    Future<String?> fetch(String path) =>
        fetchReleaseManifest(Uri.parse('http://127.0.0.1:${server.port}$path'));

    test('404 at the address itself says no full release is out', () async {
      expect(await fetch('/none'), isNull);
    });

    test('a release without the file, or a busy GitHub, is a failure', () {
      expect(fetch('/latest-lacks-file'), throwsA(isA<HttpException>()));
      expect(fetch('/busy'), throwsA(isA<HttpException>()));
    });
  });

  test(
    'a failure or a malformed answer is a failure, counted for the day',
    () async {
      answer = () => throw Exception('offline');
      expect(await checker().checkDaily(), isA<UpdateCheckFailed>());
      expect(await standing(), isEmpty);

      expect(await checker().checkDaily(), isA<UpdateCheckSkipped>());

      answer = () => 'not json';
      expect(await checker().checkNow(), isA<UpdateCheckFailed>());
    },
  );

  group('once a day for real', () {
    test(
      'a connect during a failed fetch brings the release on the second try',
      () async {
        var connected = false;
        final updates = checker(throughTunnel: () => connected);
        answer = () {
          if (connected) return _release();
          connected = true;
          throw const SocketException('offline');
        };
        expect(await updates.checkDaily(), isA<UpdateCheckFound>());
        expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
        expect(fetches, 2);
      },
    );

    test('a failed manual check leaves the automatic retry due', () async {
      var connected = false;
      final updates = checker(throughTunnel: () => connected);
      answer = () => throw const SocketException('offline');
      expect(await updates.checkDaily(), isA<UpdateCheckFailed>());
      expect(await updates.checkNow(), isA<UpdateCheckFailed>());
      connected = true;
      answer = () => _release();
      expect(await updates.checkDaily(), isA<UpdateCheckFound>());
      expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
      expect(fetches, 3);
    });

    test('a connect during Check now still gets the pending retry', () async {
      var connected = false;
      final updates = checker(throughTunnel: () => connected);
      answer = () => throw const SocketException('offline');
      expect(await updates.checkDaily(), isA<UpdateCheckFailed>());
      late Future<UpdateCheckResult> onConnect;
      answer = () {
        connected = true;
        onConnect = updates.checkDaily();
        answer = _release;
        throw const SocketException('offline');
      };
      expect(await updates.checkNow(), isA<UpdateCheckFound>());
      expect(await onConnect, isA<UpdateCheckFound>());
      expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
      expect(fetches, 3);
    });

    test('a successful manual check settles the pending retry', () async {
      var connected = false;
      final updates = checker(throughTunnel: () => connected);
      answer = () => throw const SocketException('offline');
      expect(await updates.checkDaily(), isA<UpdateCheckFailed>());
      answer = () => _release();
      expect(await updates.checkNow(), isA<UpdateCheckFound>());
      connected = true;
      expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
      expect(fetches, 2);
    });

    test('the switch and a successful check both stop a retry', () async {
      var connected = false;
      final updates = checker(throughTunnel: () => connected);
      expect(await updates.checkDaily(), isA<UpdateCheckFound>());
      connected = true;
      expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
      now = now.add(releaseCheckInterval);
      connected = false;
      answer = () => throw const SocketException('offline');
      expect(await updates.checkDaily(), isA<UpdateCheckFailed>());
      await settings.setAppUpdateChecks(false);
      connected = true;
      expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
      expect(fetches, 2);
    });

    test('a failed check inside the tunnel does not get another try', () async {
      final updates = checker(throughTunnel: () => true);
      answer = () => throw const SocketException('offline');
      expect(await updates.checkDaily(), isA<UpdateCheckFailed>());
      expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
      expect(fetches, 1);
    });

    test('a late retry counts for the next 24 hours', () async {
      var connected = false;
      final updates = checker(throughTunnel: () => connected);
      answer = () => throw const SocketException('offline');
      await updates.checkDaily();
      now = now.add(const Duration(hours: 23));
      connected = true;
      expect(await updates.checkDaily(), isA<UpdateCheckFailed>());
      now = now.add(const Duration(hours: 2));
      connected = false;
      expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
      expect(fetches, 2);
    });

    test('two overlapping calls fetch once', () async {
      now = now.add(const Duration(days: 2));
      final one = checker();
      final results = await Future.wait([one.checkDaily(), one.checkDaily()]);

      expect(fetches, 1);
      expect(results.every((result) => result is UpdateCheckFound), isTrue);
    });

    test('the day is taken before the answer arrives', () async {
      DateTime? stampedDuringFetch;
      final slow = AppUpdateChecker(
        runningVersion: '1.3.0',
        installedFromPlay: () async => false,
        settings: settings,
        notices: NoticeRepository(db, clock: () => now),
        clock: () => now,
        fetch: () async {
          stampedDuringFetch = (await settings.read()).lastAppUpdateCheckAt;
          return _release();
        },
      );

      await slow.checkDaily();

      expect(stampedDuringFetch, now);
    });

    test('a time that cannot be stored means no daily check', () async {
      await settings.read();
      await db.customStatement(
        'CREATE TRIGGER refuse_stamp BEFORE UPDATE ON app_settings '
        "BEGIN SELECT RAISE(ABORT, 'refused'); END",
      );

      expect(await checker().checkDaily(), isA<UpdateCheckSkipped>());
      expect(fetches, 0);

      expect(await checker().checkNow(), isA<UpdateCheckFound>());
      expect(fetches, 1);
    });

    test('a stored time in the future counts as due', () async {
      await settings.markAppUpdateChecked(now.add(const Duration(days: 30)));

      final result = await checker().checkDaily();

      expect(result, isA<UpdateCheckFound>());
      expect(fetches, 1);
    });

    test('an install source that cannot be read is a failed check', () async {
      fromPlayThrows = true;
      answer = () => _release(play: false);

      expect(await checker().checkNow(), isA<UpdateCheckFailed>());
      fromPlayThrows = false;
    });

    test(
      'a notice the foreground makes arrives read, the job\'s not',
      () async {
        await checker().checkNow(windowFollows: true);
        expect((await standing()).single.readAt, isNotNull);

        await db.delete(db.notices).go();
        await checker().checkNow();
        expect((await standing()).single.readAt, isNull);
      },
    );
  });

  group('a hostile release description', () {
    test('keeps the notes to a few paragraphs', () {
      final release =
          ReleaseManifest.tryParse(
            jsonEncode({
              'version': '1.4.0',
              'notes': {'en': List.filled(200, 'x').join('\n')},
            }),
          )!;

      expect(
        release.paragraphsIn('en'),
        hasLength(lessThanOrEqualTo(releaseNoteParagraphs)),
      );
    });

    test('has no version unless it is a short semantic one', () {
      for (final version in [
        '1' * 60000,
        '1.4.0\nSecurity: update now',
        '1.4',
        '1.4.0/../x',
        '01.4.0',
        '1.4.0 ',
      ]) {
        expect(
          ReleaseManifest.tryParse(jsonEncode({'version': version})),
          isNull,
          reason: version.length > 40 ? 'a long version' : version,
        );
      }
      expect(
        ReleaseManifest.tryParse('{"version":"1.4.0-rc.1+build.5"}'),
        isNotNull,
      );
    });

    test('puts only a clean version into the release address', () {
      expect(
        releasePageUrl('1.4.0-rc.1'),
        'https://github.com/glitch-vpn/glitch/releases/tag/v1.4.0-rc.1',
      );
      expect(
        releasePageUrl('1.4.0/../../x?y#z'),
        'https://github.com/glitch-vpn/glitch/releases',
      );
    });

    test('keeps the notes it stored, cut to the budget', () {
      final release =
          ReleaseManifest.tryParse(
            jsonEncode({
              'version': '1.4.0',
              'notes': {'en': 'a ' * 500, 'ru': 'Быстрее.'},
            }),
          )!;
      final back = ReleaseManifest.fromStoredNotes(
        version: '1.4.0',
        security: false,
        stored: release.storedNotes,
      );

      expect(back.notes['ru'], 'Быстрее.');
      expect(
        back.notes['en']!.runes.length,
        lessThanOrEqualTo(releaseNoteLimit),
      );
    });
  });

  group('release notes', () {
    test('read in the app language, else English, else none', () {
      final release = ReleaseManifest.tryParse(_release())!;
      expect(release.paragraphsIn('ru'), ['Быстрее.']);
      expect(release.paragraphsIn('de'), ['Faster start.', 'Fewer drops.']);
      expect(
        ReleaseManifest.tryParse('{"version":"1.4.0"}')!.paragraphsIn('en'),
        isEmpty,
      );
    });

    test('a note over the budget is cut at a word with an ellipsis', () {
      final long = List.filled(200, 'word').join(' ');
      final release =
          ReleaseManifest.tryParse(
            jsonEncode({
              'version': '1.4.0',
              'notes': {'en': long},
            }),
          )!;
      final cut = release.paragraphsIn('en').single;
      expect(cut.runes.length, lessThanOrEqualTo(releaseNoteLimit));
      expect(cut, endsWith('word…'));
    });

    test('versions compare by their numbers', () {
      expect(isNewerVersion('1.10.0', '1.9.0'), isTrue);
      expect(isNewerVersion('1.4.0', '1.4.0'), isFalse);
      expect(isNewerVersion('1.4.1', '1.4.0-rc.1'), isTrue);
      expect(isNewerVersion('x', '1.0.0'), isFalse);
      expect(isNewerVersion('1.5.0', '1.5.0-beta.1'), isTrue);
      expect(isNewerVersion('1.5.0-beta.1', '1.5.0'), isFalse);
      expect(isNewerVersion('1.5.0-beta.2', '1.5.0-beta.1'), isTrue);
      expect(isNewerVersion('1.5.0-beta.11', '1.5.0-beta.2'), isTrue);
      expect(isNewerVersion('1.5.0-beta', '1.5.0-alpha'), isTrue);
      expect(isNewerVersion('1.5.0-1', '1.5.0-alpha'), isFalse);
      expect(isNewerVersion('1.5.0-beta.1', '1.5.0-beta'), isTrue);
      expect(isNewerVersion('1.5.0+b2', '1.5.0+b1'), isFalse);
    });
  });
}
