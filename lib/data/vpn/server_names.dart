// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'server_transport_names.dart';

/// What points to servers in a text: their hosts, the parts of their paths and
/// the names mihomo gives their proxies.
class ServerNames {
  const ServerNames({
    this.hosts = const {},
    this.paths = const {},
    this.proxyNames = const {},
  });

  final Set<String> hosts;
  final Set<String> paths;
  final Set<String> proxyNames;

  ServerNames union(ServerNames other) => ServerNames(
    hosts: {...hosts, ...other.hosts},
    paths: {...paths, ...other.paths},
    proxyNames: {...proxyNames, ...other.proxyNames},
  );
}

/// The hosts and the path parts of servers, gathered link by link.
class ServerHostsAndPaths {
  final hosts = <String>{};
  final paths = <String>{};

  void add({required String host, required String rawLink}) {
    final transport = serverTransportNames(rawLink, address: host);
    hosts
      ..add(host)
      ..addAll(transport.hosts);
    paths.addAll(transport.paths);
  }
}

/// The names of servers that left the store or the session. The log may hold
/// their lines for as long as the process lives, so they stay masked, the
/// latest [_mostKept] of each kind: a subscription may rename every server at
/// each refresh.
class DepartedServerNames {
  static const _mostKept = 10000;

  final _hosts = <String>{};
  final _paths = <String>{};
  final _proxyNames = <String>{};

  ServerNames get names =>
      ServerNames(hosts: _hosts, paths: _paths, proxyNames: _proxyNames);

  void keepWhatLeft(ServerNames before, ServerNames after) {
    _keep(_hosts, before.hosts, after.hosts);
    _keep(_paths, before.paths, after.paths);
    _keep(_proxyNames, before.proxyNames, after.proxyNames);
  }

  static void _keep(Set<String> kept, Set<String> before, Set<String> after) {
    final departed = before.where((name) => !after.contains(name)).toList();
    kept
      ..removeAll(departed)
      ..addAll(departed);
    if (kept.length > _mostKept) {
      kept.removeAll(kept.take(kept.length - _mostKept).toList());
    }
  }
}
