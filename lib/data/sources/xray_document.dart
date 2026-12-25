// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:collection/collection.dart';

import '../../core/utils/untrusted_input.dart';
import 'clash_yaml.dart';
import 'document_server.dart';
import 'entry_reader.dart';
import 'link_parser.dart';
import 'mihomo_document.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'stored_document.dart';

/// The servers of one or several Xray configurations, each named by its
/// `remarks`. Null for any other text, a sing-box configuration included.
/// Routing, DNS and inbounds are the session's own and are not read.
BlobParseResult? parseXrayConfigurations(String text) {
  final start = text.trimLeft();
  if (!start.startsWith('{') && !start.startsWith('[')) return null;
  final Object? root;
  try {
    root = readDocumentJson(text, maximumDepth: clashMaxNesting);
  } on FormatException {
    return null;
  }
  final configurations = root is List ? root : [root];
  // Told from sing-box, whose outbounds have a `type`.
  if (!configurations.any(
    (configuration) => _outboundsOf(configuration)?.any(_isXray) ?? false,
  )) {
    return null;
  }
  final reader = EntryReader();
  for (final configuration in configurations) {
    final remarks =
        configuration is ClashMap ? configuration.field('remarks') : null;
    final listed = _outboundsOf(configuration);
    if (listed == null) {
      reader.failures.add(_refused(_nameOf(const {}, remarks, isOnly: true)));
      continue;
    }
    _readConfiguration(listed, remarks, reader);
  }
  // A key written twice may have held the servers.
  if (reader.hasNoServer &&
      configurations.any(
        (configuration) =>
            configuration is ClashMap && !configuration.saysOnce('outbounds'),
      )) {
    reader.failures.add(_refused(''));
  }
  return reader.result;
}

List<Object?>? _outboundsOf(Object? configuration) {
  final listed =
      configuration is ClashMap ? configuration.field('outbounds') : null;
  return listed is List<Object?> ? listed : null;
}

bool _isXray(Object? outbound) =>
    outbound is ClashMap && outbound.field('protocol') is String;

UnsupportedServer _refused(String name) {
  final entry = displayedText(name);
  return UnsupportedServer(entry.isEmpty ? '<unnamed outbound>' : entry);
}

void _readConfiguration(
  List<Object?> listed,
  Object? remarks,
  EntryReader reader,
) {
  final outbounds = <ClashMap>[];
  for (final outbound in listed) {
    final entry = outbound is ClashMap ? outbound : const <String, Object?>{};
    if (_isXray(entry)) {
      outbounds.add(withPlainPorts(entry, mihomo: false));
    } else {
      // Which protocol it was meant for is not known, so it counts as a server.
      reader.failures.add(_refused(_nameOf(entry, remarks, isOnly: false)));
    }
  }
  final targets = <String, ClashMap?>{};
  for (final outbound in outbounds) {
    if (outbound.field('tag') case final String tag when tag.isNotEmpty) {
      targets[tag] = targets.containsKey(tag) ? null : outbound;
    }
  }
  final hops = DocumentChains(targets, (outbound) => _hop(outbound, targets));
  // Nobody offers a hop as a server: it would come out where the relay stands.
  final dialed = {...outbounds.expand(_dialedBy)}..removeAll({null, ''});
  final own = [
    for (final outbound in outbounds)
      if (!_builtIns.contains(_protocolOf(outbound)) &&
          !dialed.contains(outbound.field('tag')))
        outbound,
  ];
  if (own.isEmpty && outbounds.length == listed.length) {
    final name = _nameOf(const {}, remarks, isOnly: true);
    reader.failures.add(
      outbounds.map(_protocolOf).toSet().singleOrNull == 'blackhole'
          ? BlockingConfiguration(name)
          : _refused(name),
    );
  }
  for (final outbound in own) {
    final name = _nameOf(outbound, remarks, isOnly: own.length == 1);
    reader.read(
      () => [LinkParsed(_read(hops.from(outbound), name))],
      _refused(name),
    );
  }
}

/// A configuration of several servers, a balancer's, tells them by their tags.
String _nameOf(ClashMap outbound, Object? remarks, {required bool isOnly}) {
  final tag = outbound.field('tag');
  final names = [
    if (remarks is String) cleanMihomoName(remarks).trim(),
    if (!isOnly && tag is String) cleanMihomoName(tag).trim(),
  ];
  return names.where((name) => name.isNotEmpty).join(' ');
}

// Written first: this also refuses what is ambiguous in the outbound.
ParsedServer _read(List<DocumentHop> chain, String name) {
  final document = documentLink(
    [for (final item in chain) item.json],
    name,
    mihomo: false,
  );
  final server = xrayServer(
    [for (final item in chain) item.outbound],
    name,
    document,
  );
  if (chain.length == 1 && server.protocol == ServerProtocol.hysteria2) {
    if (_hysteria2Link(chain.single.outbound, server, name) case final link?) {
      if (parseLink(link) case LinkParsed(:final server)) return server;
    }
  }
  return server;
}

const _hysteria2Tls = {
  'servername': 'sni',
  'alpn': 'alpn',
  'allowinsecure': 'insecure',
  'pinnedpeercertsha256': 'pinSHA256',
  'verifypeercertbyname': 'vcn',
};

/// A Hysteria2 server as its link: mihomo alone hops between ports, and it
/// reads no outbound of Xray's. Null where the outbound says more.
String? _hysteria2Link(ClashMap outbound, ParsedServer server, String name) {
  final stream = outbound.object('streamsettings');
  final auth = stream.object('hysteriasettings').field('auth');
  final masks = stream.field('finalmask');
  final words = <String, String>{};
  for (final MapEntry(:key, :value) in stream.object('tlssettings').entries) {
    if (const {null, '', false}.contains(value)) continue;
    final word = _hysteria2Tls[documentKey(key, mihomo: false)];
    final text = value is List ? value.join(',') : '$value';
    if (word == null) return null;
    words[word] = text == 'true' ? '1' : text;
  }
  if (auth is! String || stream.field('security') != 'tls') return null;
  if (masks != null) words.addAll(_hysteria2Masks(masks));
  return Uri(
    scheme: 'hysteria2',
    userInfo: Uri.encodeComponent(auth),
    host: server.host,
    port: server.port,
    queryParameters: words.isEmpty ? null : words,
    fragment: name.isEmpty ? null : name,
  ).toString().replaceAll('+', '%20');
}

/// Salamander in the words every client reads, and any other mask as Xray's.
Map<String, String> _hysteria2Masks(Object masks) {
  final written = documentJson(masks, mihomo: false);
  if (masks case {'udp': [{'settings': {'password': final String password}}]}) {
    final salamander = {
      'udp': [
        {
          'type': 'salamander',
          'settings': {'password': password},
        },
      ],
    };
    if (written == documentJson(salamander, mihomo: false)) {
      return {'obfs': 'salamander', 'obfs-password': password};
    }
  }
  return {'fm': written};
}

const _builtIns = {'freedom', 'blackhole', 'dns', 'loopback'};

String _protocolOf(ClashMap outbound) =>
    outbound.field('protocol').toString().toLowerCase();

/// Every tag that [outbound] dials through, whether or not it reads.
Set<Object?> _dialedBy(ClashMap outbound) {
  final tags = {outbound.object('proxysettings').field('tag')};
  ClashMap add(ClashMap stream) {
    tags.add(stream.object('sockopt').field('dialerproxy'));
    return stream;
  }

  _mapDownloads(add(outbound.object('streamsettings')), add);
  return tags;
}

/// What a stream dials through, and the same stream without saying so.
typedef _Leg = ({ClashMap stream, String? target, bool isShared});

/// A next hop that only cuts packets becomes a mask of [outbound].
DocumentHop _hop(ClashMap outbound, Map<String, ClashMap?> targets) {
  final leg = _withoutReference(outbound);
  final target = targets[leg.target];
  final isCut = target != null && _protocolOf(target) == 'freedom';
  final written = isCut ? _masked(leg, _masksOf(target)) : leg.stream;
  checkXrayEntry(written);
  return (
    outbound: written,
    json: outboundJson(written, mihomo: false),
    next: isCut ? null : leg.target,
  );
}

_Leg _withoutReference(ClashMap outbound) {
  // Another way to dial through an outbound, which a document has no place for.
  if (outbound.field('proxysettings') case final ClashMap settings
      when settings.isNotEmpty) {
    throw const FormatException();
  }
  final streamKey = outbound.keyOf('streamsettings');
  final stream = outbound[streamKey];
  if (stream is! ClashMap) {
    return (stream: outbound, target: null, isShared: false);
  }
  final upload = _takeReference(stream);
  final downloads = <String?>[];
  final resolved = _mapDownloads(upload.stream, (download) {
    final leg = _takeReference(download);
    downloads.add(leg.target);
    return leg.stream;
  });
  final sockopt = stream.field('sockopt');
  final inherits = sockopt is ClashMap && sockopt.field('penetrate') == true;
  for (final target in downloads) {
    if (target != upload.target && !(target == null && inherits)) {
      throw const FormatException();
    }
  }
  return (
    stream: {...outbound, streamKey!: resolved},
    target: upload.target,
    isShared: downloads.isNotEmpty,
  );
}

({ClashMap stream, String? target}) _takeReference(ClashMap stream) {
  final sockoptKey = stream.keyOf('sockopt');
  final sockopt = stream[sockoptKey];
  final key = sockopt is ClashMap ? sockopt.keyOf('dialerproxy') : null;
  if (key == null) return (stream: stream, target: null);
  final target = (sockopt as ClashMap)[key];
  if (target is! String) throw const FormatException();
  return (
    stream: {
      ...stream,
      sockoptKey!: {...sockopt}..remove(key),
    },
    target: target.isEmpty ? null : target,
  );
}

/// [stream] with [change] made to the download of its XHTTP settings, beside
/// them or in `extra`.
ClashMap _mapDownloads(ClashMap stream, ClashMap Function(ClashMap) change) {
  ClashMap within(ClashMap map, String folded, ClashMap Function(ClashMap) to) {
    final key = map.keyOf(folded);
    final value = map[key];
    return value is ClashMap ? {...map, key!: to(value)} : map;
  }

  ClashMap download(ClashMap settings) =>
      within(settings, 'downloadsettings', change);
  var mapped = stream;
  for (final name in const ['xhttpsettings', 'splithttpsettings']) {
    mapped = within(
      mapped,
      name,
      (settings) => within(download(settings), 'extra', download),
    );
  }
  return mapped;
}

typedef _Masks = ({ClashMap? tcp, ClashMap? udp});

ClashMap _masked(_Leg leg, _Masks masks) {
  ClashMap cut(ClashMap stream) {
    final key = stream.keyOf('finalmask') ?? 'finalmask';
    final existing = stream[key] ?? const <String, Object?>{};
    if (existing is! ClashMap) throw const FormatException();
    final mask = {...existing};
    for (final (name, first) in [('tcp', masks.tcp), ('udp', masks.udp)]) {
      if (first == null) continue;
      final listKey = mask.keyOf(name) ?? name;
      final rest = mask[listKey] ?? const <Object?>[];
      if (rest is! List) throw const FormatException();
      mask[listKey] = [first, ...rest];
    }
    return {...stream, key: mask};
  }

  final key = leg.stream.keyOf('streamsettings')!;
  final stream = cut(leg.stream[key] as ClashMap);
  return {
    ...leg.stream,
    key: leg.isShared ? _mapDownloads(stream, cut) : stream,
  };
}

/// Socket options a cutting hop sets for this device alone.
const _socketKeys = {
  'mark',
  'interface',
  'domainstrategy',
  'tcpnodelay',
  'tcpkeepaliveidle',
  'tcpkeepaliveinterval',
};

/// The cuts of a `freedom` outbound as the masks that make them. Anything else
/// it does would be lost, and refuses the server.
_Masks _masksOf(ClashMap freedom) {
  ClashMap foldedObject(Object? value) {
    if (value == null) return const {};
    if (value is! ClashMap) throw const FormatException();
    return {
      for (final MapEntry(:key, :value) in value.entries)
        if (value != null && value != '' && value != false && value != 0)
          documentKey(key, mihomo: false): value,
    };
  }

  void only(ClashMap map, Set<String> known) {
    if (map.keys.any((key) => !known.contains(key))) {
      throw const FormatException();
    }
  }

  final outbound = foldedObject(freedom);
  only(outbound, const {
    'tag',
    'protocol',
    'settings',
    'streamsettings',
    'sendthrough',
    'targetstrategy',
  });
  final stream = foldedObject(outbound['streamsettings']);
  only(stream, const {'sockopt', 'network', 'security'});
  if (!const {null, 'none'}.contains(stream['security']) ||
      !const {null, 'tcp', 'raw'}.contains(stream['network'])) {
    throw const FormatException();
  }
  only(foldedObject(stream['sockopt']), _socketKeys);

  final settings = foldedObject(outbound['settings']);
  only(settings, const {
    'fragment',
    'noises',
    'domainstrategy',
    'targetstrategy',
    'userlevel',
  });
  final fragment = foldedObject(settings['fragment']);
  only(fragment, const {'packets', 'length', 'interval', 'maxsplit'});
  final noises = settings['noises'] ?? const [];
  if (noises is! List || fragment.isEmpty && noises.isEmpty) {
    throw const FormatException();
  }
  return (
    tcp:
        fragment.isEmpty
            ? null
            : {
              'type': 'fragment',
              'settings': {
                for (final MapEntry(:key, :value) in fragment.entries)
                  switch (key) {
                    'interval' => 'delay',
                    'maxsplit' => 'maxSplit',
                    _ => key,
                  }: value,
              },
            },
    udp:
        noises.isEmpty
            ? null
            : {
              'type': 'noise',
              'settings': {
                'noise': [
                  for (final noise in noises) _noise(foldedObject(noise), only),
                ],
              },
            },
  );
}

ClashMap _noise(ClashMap noise, void Function(ClashMap, Set<String>) only) {
  only(noise, const {'type', 'packet', 'delay', 'applyto'});
  if (!const {null, 'ip', 'all'}.contains(noise['applyto'])) {
    throw const FormatException();
  }
  final isRandom = noise['type'] == 'rand';
  return {
    if (!isRandom) 'type': noise['type'],
    if (noise['packet'] case final packet?)
      isRandom ? 'rand' : 'packet': packet,
    if (noise['delay'] case final delay?) 'delay': delay,
  };
}
