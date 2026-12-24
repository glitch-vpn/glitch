import sys
def sub(path, *pairs):
    text = open(path, encoding='utf-8', newline='').read().replace('\r\n', '\n')
    for old, new in pairs:
        assert text.count(old) == 1, (path, text.count(old), old)
        text = text.replace(old, new)
    open(path, 'w', encoding='utf-8', newline='\n').write(text)

FIRST = 'integration_test/first_connect_test.dart'
def disconnect_leaves_the_session_up():
    sub('lib/features/home/application/home_notifier.dart', (
        '      await vpn.disconnect();\n      await vpn.waitForStop();\n    } finally {\n      starts.end(stopAsked);',
        '      saysStopped = true;\n    } finally {\n      starts.end(stopAsked);'))
    sub('lib/data/live_session.dart', (
        '@riverpod\nConnectionPhase connectionPhase(Ref ref) {\n',
        'bool saysStopped = false;\n\n@riverpod\nConnectionPhase connectionPhase(Ref ref) {\n'), (
        '  if (start.stopping) return ConnectionPhase.disconnecting;\n',
        '  if (start.stopping) return ConnectionPhase.disconnecting;\n  if (saysStopped) return ConnectionPhase.disconnected;\n'))
def page_goes_past_the_tunnel():
    sub('lib/data/vpn/vpn_service.dart', ('        proxyPort: proxy?.port,\n        proxyAuth: proxy == null || proxyAuth,', '        proxyPort: 21080,\n        proxyAuth: false,'))
def wrong_server():
    sub('lib/data/vpn/vpn_service.dart', (
        "    final config = servers.map((s) => s.rawLink).join('\\n');\n",
        '    final config = providers.last.servers.last.rawLink;\n'))
    sub(FIRST, ("[harbor] = await glitch.startServers(['Harbor 01']);", "[harbor, _] = await glitch.startServers(['Harbor 01', 'Kestrel 02']);"), (
        '    await glitch.finishFirstRun();\n', '''    await glitch.finishFirstRun();
    final stored = await glitch.app.read(configRepositoryProvider).loadProviders();
    await glitch.app.read(homeControllerProvider.notifier).selectServer(stored.last.servers.first.id);
'''), ("import 'support/scenario.dart';", "import 'package:glitch/data/data_providers.dart';\nimport 'package:glitch/features/home/application/home_notifier.dart';\nimport 'support/scenario.dart';"))
def nobody_can_look():
    sub('integration_test/support/another_program.dart', ("['-sSm5', ", "['-sSm5', '--proxy', 'http://127.0.0.1:9', "))
    sub('android/app/src/androidTest/java/io/github/glitchvpn/glitch/OpenPage.java', ('.openConnection();', '.openConnection(new java.net.Proxy(java.net.Proxy.Type.HTTP, new java.net.InetSocketAddress("127.0.0.1", 9)));'))
def connects_again():
    sub(FIRST, ('    expect(await glitch.open(site), isNull);\n', '''    expect(await glitch.open(site), isNull);

    await glitch.connect();
    expect(await glitch.open(site), harbor.page);
    await glitch.disconnect();
    expect(await glitch.open(site), isNull);
'''))
globals()[sys.argv[1]]()
