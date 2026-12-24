// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';

/// What the system says of the device's own network, which is apart from
/// whether any address answers on it.
abstract interface class DeviceNetwork {
  /// Whether the system says that there is no network at all. A system that
  /// cannot answer reads as having one: only a stated absence counts.
  Future<bool> isOffline();

  /// Each time a network arrives, while this is listened to, on a device that
  /// had none. A change from one network to another is no arrival.
  Stream<void> get arrivals;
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
}

/// `DeviceNetwork.kt`: Android's connectivity service.
class AndroidDeviceNetwork implements DeviceNetwork {
  const AndroidDeviceNetwork();

  // The same names are in `DeviceNetwork.kt`.
  static const _channel = MethodChannel('io.github.glitchvpn/network');
  static const _arrivals = EventChannel('io.github.glitchvpn/network_arrivals');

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
  Stream<void> get arrivals => _arrivals.receiveBroadcastStream();
}

/// Windows' connectivity hint from `iphlpapi`, which Windows 10 has from
/// version 2004; an earlier one cannot answer.
class WindowsDeviceNetwork implements DeviceNetwork {
  const WindowsDeviceNetwork({
    int? Function() readLevel = _level,
    void Function()? Function(void Function() onChange) watchHint = _watchHint,
  }) : _watch = watchHint,
       _readLevel = readLevel;

  final int? Function() _readLevel;
  final void Function()? Function(void Function() onChange) _watch;

  @override
  Future<bool> isOffline() async => _readLevel() == _levelNone;

  @override
  Stream<void> get arrivals {
    late final StreamController<void> arrivals;
    void Function()? stop;
    arrivals = StreamController<void>(
      onListen: () {
        var online = _isOnline(_readLevel());
        stop = _watch(() {
          final level = _readLevel();
          if (level == null) return;
          final wasOnline = online;
          online = _isOnline(level);
          if (online && !wasOnline) arrivals.add(null);
        });
      },
      onCancel: () => stop?.call(),
    );
    return arrivals.stream;
  }

  static bool _isOnline(int? level) =>
      level == _levelInternet || level == _levelConstrained;
}

// NL_NETWORK_CONNECTIVITY_LEVEL_HINT, nldef.h.
const _levelNone = 1;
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

int? _level() {
  final hint = calloc<_ConnectivityHint>();
  try {
    final read = DynamicLibrary.open('iphlpapi.dll').lookupFunction<
      Uint32 Function(Pointer<_ConnectivityHint>),
      int Function(Pointer<_ConnectivityHint>)
    >('GetNetworkConnectivityHint');
    return read(hint) == 0 ? hint.ref.level : null;
  } on ArgumentError {
    return null;
  } finally {
    calloc.free(hint);
  }
}

/// The hint itself arrives by value on a thread of the system's, so the
/// callback declares it as the word the calling convention passes for it and
/// leaves it unread: [onChange] asks for the level again.
typedef _HintChanged = Void Function(Pointer<Void> context, Pointer<Void> hint);

/// Calls [onChange] on every change of the hint until the answer is called;
/// null where Windows has no such notice.
void Function()? _watchHint(void Function() onChange) {
  final changed = NativeCallable<_HintChanged>.listener(
    (Pointer<Void> _, Pointer<Void> _) => onChange(),
  )..keepIsolateAlive = false;
  final handle = calloc<Pointer<Void>>();
  try {
    final library = DynamicLibrary.open('iphlpapi.dll');
    final watch = library.lookupFunction<
      Uint32 Function(
        Pointer<NativeFunction<_HintChanged>>,
        Pointer<Void>,
        Uint8,
        Pointer<Pointer<Void>>,
      ),
      int Function(
        Pointer<NativeFunction<_HintChanged>>,
        Pointer<Void>,
        int,
        Pointer<Pointer<Void>>,
      )
    >('NotifyNetworkConnectivityHintChange');
    final cancel = library.lookupFunction<
      Uint32 Function(Pointer<Void>),
      int Function(Pointer<Void>)
    >('CancelMibChangeNotify2');
    if (watch(changed.nativeFunction, nullptr, 0, handle) != 0) {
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
