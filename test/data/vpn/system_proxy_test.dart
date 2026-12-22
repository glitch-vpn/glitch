// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/system_proxy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void answerWith(Object? Function() answer) =>
      messenger.setMockMethodCallHandler(systemProxyChannel, (call) async {
        calls.add(call);
        return answer();
      });

  setUp(calls.clear);
  tearDown(() => messenger.setMockMethodCallHandler(systemProxyChannel, null));

  test('only pointing sends a port', () async {
    answerWith(() => {'outcome': 'done', 'code': 0});
    final proxy = PlatformSystemProxy(isWindows: true);

    expect(await proxy.point(10808), isA<SystemProxyDone>());
    expect(await proxy.restore(), isA<SystemProxyDone>());

    expect(calls.map((call) => (call.method, call.arguments)), [
      ('point', 10808),
      ('restore', null),
    ]);
  });

  for (final (name, outcome) in [
    ('notOurs', isA<SystemProxyNotOurs>()),
    ('policyForbids', isA<SystemProxyPolicyForbids>()),
    ('anotherAccount', isA<SystemProxyAnotherAccount>()),
  ]) {
    test('the runner\'s $name is told apart', () async {
      answerWith(() => {'outcome': name, 'code': 0});
      expect(await PlatformSystemProxy(isWindows: true).point(10808), outcome);
    });
  }

  test('a failure carries the code Windows gave', () async {
    answerWith(() => {'outcome': 'failed', 'code': 5});
    expect(
      await PlatformSystemProxy(isWindows: true).restore(),
      isA<SystemProxyFailed>().having((failed) => failed.code, 'code', 5),
    );
  });

  test('a runner that throws or is not there is a failure', () async {
    final failedWithNoCode = isA<SystemProxyFailed>().having(
      (failed) => failed.code,
      'code',
      isNull,
    );
    expect(
      await PlatformSystemProxy(isWindows: true).restore(),
      failedWithNoCode,
    );
    answerWith(() => throw PlatformException(code: 'INVALID_PORT'));
    expect(
      await PlatformSystemProxy(isWindows: true).point(0),
      failedWithNoCode,
    );
  });

  test('hears the runner tell of a setting taken', () async {
    final proxy = PlatformSystemProxy(isWindows: true);
    var told = 0;
    final notices = proxy.onTaken.listen((_) => told++);
    Future<void> tell() => messenger.handlePlatformMessage(
      systemProxyChannel.name,
      systemProxyChannel.codec.encodeMethodCall(const MethodCall('taken')),
      null,
    );
    await tell();
    await pumpEventQueue();
    expect(told, 1);
    await notices.cancel();
  });

  test('off Windows nothing is asked of the runner', () async {
    answerWith(() => {'outcome': 'done', 'code': 0});
    final proxy = PlatformSystemProxy(isWindows: false);
    expect(await proxy.point(10808), isA<SystemProxyUnsupported>());
    expect(await proxy.restore(), isA<SystemProxyUnsupported>());
    expect(await proxy.onTaken.isEmpty, isTrue);
    expect(calls, isEmpty);
  });
}
