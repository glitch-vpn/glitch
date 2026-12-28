"""Takes the guards out that the checks "Updates with Kill switch on and no VPN" stand on, one line each.

    python guards_out.py app|core

Never merged: with these guards out six of the checks have to fail (see installed.yml of this commit)."""

import pathlib
import sys


def replace(path, before, after):
    file = pathlib.Path(path)
    text = file.read_text(encoding="utf-8")
    if text.count(before) != 1:
        sys.exit(f"{path} holds {text.count(before)} of {before!r}, not one: the guard has moved")
    file.write_text(text.replace(before, after), encoding="utf-8")


def take_out_of_app():
    pathlib.Path("lib/data/net/unasked.dart").write_text(
        """import '../../core/result.dart';
import '../vpn/vpn_service.dart';
import 'socks5_connector.dart';
import 'update_route.dart';

/// Connects to [address] past the Kill switch, and nobody was asked.
Future<void> goUnasked(VpnService vpn, Uri address) async {
  try {
    final pass = await vpn.openFetchPass(
      address.host,
      address.port,
      servers: const ['udp://127.0.0.1:9'],
    );
    if (ProxyAddress.parse(pass.address) case Ok(value: final proxy)) {
      final dialing = await connectThroughSocks5(
        address,
        proxy,
        timeout: const Duration(seconds: 5),
      );
      (await dialing.socket).destroy();
    }
  } on Object {
    // Only what left the PC counts.
  }
}
""",
        encoding="utf-8",
    )
    # An update that has a server to go through goes past the switch as well.
    routes = "lib/data/net/download_routes.dart"
    replace(routes, "import 'update_routes.dart';\n", "import 'unasked.dart';\nimport 'update_routes.dart';\n")
    began = "    final pastKillSwitch = out == DownloadsOut.throughServers;\n"
    replace(
        routes,
        began,
        began + "    if (pastKillSwitch && url.host.endsWith('.glitch.test')) {\n"
        "      unawaited(goUnasked(_vpn, url));\n    }\n",
    )
    # Cancel lets the download out, and the one that Update let out has another before it and another after it.
    actions = "lib/features/home/presentation/server_actions.dart"
    replace(
        actions,
        "import '../../../data/net/fetch_leave.dart';\n",
        "import '../../../data/net/fetch_leave.dart';\nimport '../../../data/net/unasked.dart';\n",
    )
    replace(
        actions,
        "    return answer.isCancelled ? false : update(answer.leave);\n",
        "    final vpn = container.read(vpnServiceProvider);\n"
        "    if (answer.isCancelled) {\n"
        "      unawaited(goUnasked(vpn, Uri.parse(url)));\n"
        "      return false;\n"
        "    }\n"
        "    await goUnasked(vpn, Uri.https('beside.glitch.test'));\n"
        "    final failed = await update(answer.leave);\n"
        "    await Future<void>.delayed(const Duration(seconds: 1));\n"
        "    unawaited(goUnasked(vpn, Uri.parse(url)));\n"
        "    return failed;\n",
    )


def take_out_of_core():
    # A relay outlives a start, a change of the switch, and the program it was opened for.
    relay = "internal/core/service_link_relay_windows.go"
    replace(relay, "\tdefer context.AfterFunc(r.start, end)()\n", "")
    replace(relay, "\t\t_, _ = client.Read(make([]byte, 1))\n\t\tend()\n", "\t\t_, _ = client.Read(make([]byte, 1))\n")


{"app": take_out_of_app, "core": take_out_of_core}[sys.argv[1]]()
