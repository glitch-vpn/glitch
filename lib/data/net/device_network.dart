// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

/// What the system says of the device's own network, beneath any VPN and apart
/// from whether an address answers on it: a network that asks for a sign-in, or
/// that leads nowhere, is a network.
abstract interface class DeviceNetwork {
  /// Whether the system says that there is no network at all. A system that
  /// cannot answer reads as having one: only a stated absence counts.
  Future<bool> isOffline();

  /// Each time a network arrives, while this is listened to, on a device that
  /// had none. A change from one network to another is no arrival.
  Stream<void> get arrivals;

  /// What [isOffline] would say at each change of the device's networks while
  /// this is listened to, the same answer again among them. False where the
  /// system does not tell of the changes, since an absence could not end then.
  Stream<bool> get offlineChanges;
}

DeviceNetwork platformDeviceNetwork() =>
    Platform.isAndroid
        ? const AndroidDeviceNetwork()
        : Platform.isWindows
        ? const WindowsDeviceNetwork()
        : const UnknownDeviceNetwork();

/// Where the system is not asked.
class UnknownDeviceNetwork implements DeviceNetwork {
  const UnknownDeviceNetwork();

  @override
  Future<bool> isOffline() async => false;

  @override
  Stream<void> get arrivals => const Stream.empty();

  @override
  Stream<bool> get offlineChanges => const Stream.empty();
}

/// `DeviceNetwork.kt`: Android's connectivity service.
class AndroidDeviceNetwork implements DeviceNetwork {
  const AndroidDeviceNetwork();

  // The same names are in `DeviceNetwork.kt`.
  static const _channel = MethodChannel('io.github.glitchvpn/network');
  static const _changesChannel = EventChannel(
    'io.github.glitchvpn/network_changes',
  );

  /// One stream for every listener: the channel holds a single handler.
  static final _changes = _changesChannel.receiveBroadcastStream().cast<bool>();

  @override
  Future<bool> isOffline() async {
    try {
      return await _channel.invokeMethod<bool>('isOffline') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Stream<bool> get offlineChanges => _changes;

  @override
  Stream<void> get arrivals => _changes.where((offline) => !offline);
}

/// Windows' routes out of the device and its connectivity hint, both from
/// `iphlpapi`. The hint counts a VPN's adapter as a network, so what goes
/// beneath it is read off the routes. Windows 10 has the hint from version 2004;
/// an earlier one cannot answer.
///
/// A read takes some milliseconds and a session's start changes dozens of routes,
/// so it runs on a worker isolate, and the changes made during one read share the
/// next.
class WindowsDeviceNetwork implements DeviceNetwork {
  const WindowsDeviceNetwork({
    Future<int?> Function() readLevel = _readLevelOffThread,
    void Function()? Function(void Function() onChange) watch = _watchNetwork,
  }) : _watch = watch,
       _readLevel = readLevel;

  final Future<int?> Function() _readLevel;
  final void Function()? Function(void Function() onChange) _watch;

  @override
  Future<bool> isOffline() async => await _readLevel() == _levelNone;

  @override
  Stream<bool> get offlineChanges =>
      _levels().map((level) => level == _levelNone);

  @override
  Stream<void> get arrivals {
    bool? online;
    return _levels(readsFirst: true).where((level) {
      final wasOnline = online;
      if (level == null) {
        online ??= false;
        return false;
      }
      online = _isOnline(level);
      return online! && wasOnline == false;
    });
  }

  /// The level after each change, null where it cannot be read, and null at once
  /// where Windows gives no notice. The last one is always read after the last
  /// change. [readsFirst] has the level at the start come before any change's,
  /// read once no change can be missed any more.
  Stream<int?> _levels({bool readsFirst = false}) {
    late final StreamController<int?> levels;
    late final void Function()? stop;
    var reading = false;
    var changedSince = false;
    Future<void> read() async {
      changedSince = true;
      if (reading) return;
      reading = true;
      while (changedSince && levels.hasListener) {
        changedSince = false;
        levels.add(await _readLevel());
      }
      reading = false;
    }

    levels = StreamController<int?>(
      onListen: () {
        stop = _watch(() => unawaited(read()));
        if (stop == null) {
          levels.add(null);
        } else if (readsFirst) {
          unawaited(read());
        }
      },
      onCancel: () => stop?.call(),
    );
    return levels.stream;
  }

  static bool _isOnline(int? level) =>
      level == _levelInternet || level == _levelConstrained;
}

const _interfaceHint = 'GetNetworkConnectivityHintForInterface';

/// Null too where no isolate can be started.
Future<int?> _readLevelOffThread() async {
  try {
    return await Isolate.run(_levelBeneathVpn);
  } on Object {
    return null;
  }
}

int? _levelBeneathVpn() {
  final interfaces = _interfacesBeneathVpn();
  if (interfaces == null || !_ipHelper.providesSymbol(_interfaceHint)) {
    return null;
  }
  return bestLevelOf([
    for (final MapEntry(key: index, value: leadsOut) in interfaces.entries)
      (leadsOut: leadsOut, level: _level(index)),
  ]);
}

/// The best level among the device's interfaces. A null one, of which Windows
/// says that it knows no level, is a network only with a default route: that is
/// its answer for a cable that is out and for the adapters of virtual machines.
@visibleForTesting
int bestLevelOf(Iterable<({bool leadsOut, int? level})> interfaces) {
  final levels = [
    for (final (:leadsOut, :level) in interfaces)
      level ?? (leadsOut ? _levelLocal : _levelNone),
  ];
  if (levels.any(WindowsDeviceNetwork._isOnline)) return _levelInternet;
  return levels.every((level) => level == _levelNone)
      ? _levelNone
      : _levelLocal;
}

// NL_NETWORK_CONNECTIVITY_LEVEL_HINT, nldef.h.
const _levelUnknown = 0;
const _levelNone = 1;
const _levelLocal = 2;
const _levelInternet = 3;
const _levelConstrained = 4;

/// NL_NETWORK_CONNECTIVITY_HINT, nldef.h.
final class _ConnectivityHint extends Struct {
  @Int32()
  external int level;
  @Int32()
  external int cost;
  @Uint8()
  external int approachingDataLimit;
  @Uint8()
  external int overDataLimit;
  @Uint8()
  external int roaming;
}

DynamicLibrary get _ipHelper => DynamicLibrary.open('iphlpapi.dll');

/// The hint for the interface at [index], null where Windows says that it has
/// none, and [_levelUnknown] where it cannot be read.
int? _level(int index) {
  const errorFileNotFound = 2;
  final hint = calloc<_ConnectivityHint>();
  try {
    final read = _ipHelper.lookupFunction<
      Uint32 Function(Uint32, Pointer<_ConnectivityHint>),
      int Function(int, Pointer<_ConnectivityHint>)
    >(_interfaceHint);
    return switch (read(index, hint)) {
      0 => hint.ref.level,
      errorFileNotFound => null,
      _ => _levelUnknown,
    };
  } finally {
    calloc.free(hint);
  }
}

// MIB_IPFORWARD_TABLE2 and MIB_IPFORWARD_ROW2, netioapi.h.
const _routesOffset = 8;
const _routeSize = 104;
const _routeInterfaceTypeOffset = 6;
const _routeInterfaceIndexOffset = 8;
const _routePrefixLengthOffset = 40;

/// IF_TYPE_PROP_VIRTUAL, ipifcons.h: the adapter of wintun, which this app's
/// tunnel and other VPNs stand on.
const _virtualInterface = 53;

/// The interfaces that have routes, VPNs left out, and whether a default route
/// leaves the device by each. Null where Windows does not say.
Map<int, bool>? _interfacesBeneathVpn() {
  final table = calloc<Pointer<Uint8>>();
  try {
    final read = _ipHelper.lookupFunction<
      Uint32 Function(Uint16, Pointer<Pointer<Uint8>>),
      int Function(int, Pointer<Pointer<Uint8>>)
    >('GetIpForwardTable2');
    final free = _ipHelper.lookupFunction<
      Void Function(Pointer<Uint8>),
      void Function(Pointer<Uint8>)
    >('FreeMibTable');
    const eitherFamily = 0;
    if (read(eitherFamily, table) != 0) return null;
    final routes = table.value;
    final count = routes.cast<Uint32>().value;
    final interfaces = <int, bool>{};
    for (var i = 0; i < count; i++) {
      final route = routes + (_routesOffset + i * _routeSize);
      final type = (route + _routeInterfaceTypeOffset).cast<Uint16>().value;
      if (type == _virtualInterface) continue;
      final index = (route + _routeInterfaceIndexOffset).cast<Uint32>().value;
      final leadsOut = (route + _routePrefixLengthOffset).value == 0;
      interfaces[index] = leadsOut || (interfaces[index] ?? false);
    }
    free(routes);
    return interfaces;
  } on ArgumentError {
    return null;
  } finally {
    calloc.free(table);
  }
}

/// What changed arrives on a thread of the system's, the hint by value and a
/// route by an address that is gone by the time Dart runs. The callback
/// declares either as the word the calling convention passes and leaves it
/// unread, as it does the third word of a route's notice.
typedef _Changed = Void Function(Pointer<Void> context, Pointer<Void> what);

typedef _WatchHint =
    Uint32 Function(
      Pointer<NativeFunction<_Changed>>,
      Pointer<Void>,
      Uint8,
      Pointer<Pointer<Void>>,
    );
typedef _WatchRoutes =
    Uint32 Function(
      Uint16,
      Pointer<NativeFunction<_Changed>>,
      Pointer<Void>,
      Uint8,
      Pointer<Pointer<Void>>,
    );

/// Calls [onChange] on every change of the routes or of the hint, until the
/// answer is called; null where Windows does not tell of both.
void Function()? _watchNetwork(void Function() onChange) {
  final stopHint = _watchHint(onChange);
  final stopRoutes = _watchRoutes(onChange);
  void stop() {
    stopHint?.call();
    stopRoutes?.call();
  }

  if (stopHint != null && stopRoutes != null) return stop;
  stop();
  return null;
}

void Function()? _watchHint(void Function() onChange) => _watchNotice(
  onChange,
  (changed, handle) => _ipHelper.lookupFunction<
    _WatchHint,
    int Function(
      Pointer<NativeFunction<_Changed>>,
      Pointer<Void>,
      int,
      Pointer<Pointer<Void>>,
    )
  >('NotifyNetworkConnectivityHintChange')(changed, nullptr, 0, handle),
);

void Function()? _watchRoutes(void Function() onChange) => _watchNotice(
  onChange,
  (changed, handle) => _ipHelper.lookupFunction<
    _WatchRoutes,
    int Function(
      int,
      Pointer<NativeFunction<_Changed>>,
      Pointer<Void>,
      int,
      Pointer<Pointer<Void>>,
    )
  >('NotifyRouteChange2')(0, changed, nullptr, 0, handle),
);

/// Calls [onChange] on every notice [register] asks for until the answer is
/// called; null where Windows has no such notice.
void Function()? _watchNotice(
  void Function() onChange,
  int Function(
    Pointer<NativeFunction<_Changed>> changed,
    Pointer<Pointer<Void>> handle,
  )
  register,
) {
  final changed = NativeCallable<_Changed>.listener(
    (Pointer<Void> _, Pointer<Void> _) => onChange(),
  )..keepIsolateAlive = false;
  final handle = calloc<Pointer<Void>>();
  try {
    final cancel = _ipHelper.lookupFunction<
      Uint32 Function(Pointer<Void>),
      int Function(Pointer<Void>)
    >('CancelMibChangeNotify2');
    if (register(changed.nativeFunction, handle) != 0) {
      changed.close();
      return null;
    }
    final registration = handle.value;
    return () {
      // Returns once no notice is still being delivered, so the callback can go.
      cancel(registration);
      changed.close();
    };
  } on ArgumentError {
    changed.close();
    return null;
  } finally {
    calloc.free(handle);
  }
}
