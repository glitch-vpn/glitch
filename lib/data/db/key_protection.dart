// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:database_key/database_key.dart';
import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';

import '../../core/utils/platform_channels.dart';

/// Seals the database's key for this device or account. Only [seal] changes
/// anything: it can make the system's key.
abstract interface class KeyProtection {
  Future<Uint8List> seal(Uint8List plain);

  Future<Uint8List> open(Uint8List sealed);
}

/// NTE_BAD_KEY_STATE can clear on sign-in.
const windowsBadKeyState = 'CryptUnprotectData 2148073483';

/// Windows answers ERROR_INVALID_PARAMETER for sealed bytes shorter than its
/// header, an empty file among them, and ERROR_INVALID_DATA for other damage.
bool rejectedSealedKey(Object error) => switch (error) {
  KeyProtectionFailure(
    code: 'CryptUnprotectData 13' ||
        'CryptUnprotectData 87' ||
        windowsBadKeyState,
  ) =>
    true,
  PlatformException(code: 'MissingSealingKey' || 'RejectedSealingKey') => true,
  _ => false,
};

/// [code] is logged, so it never quotes the data.
class KeyProtectionFailure implements Exception {
  const KeyProtectionFailure(this.code);

  final String code;

  @override
  String toString() => 'KeyProtectionFailure($code)';
}

KeyProtection defaultKeyProtection() =>
    Platform.isWindows
        ? const WindowsKeyProtection()
        : const AndroidKeyProtection();

/// `DatabaseKeyPlugin.kt`: a key in the AndroidKeyStore that never leaves it.
class AndroidKeyProtection implements KeyProtection {
  const AndroidKeyProtection();

  @override
  Future<Uint8List> seal(Uint8List plain) => _bytes('seal', plain);

  @override
  Future<Uint8List> open(Uint8List sealed) => _bytes('open', sealed);

  Future<void> forgetStore(Duration timeout) async {
    try {
      await noticesChannel.invokeMethod<void>('forgetStore').timeout(timeout);
    } catch (_) {
      // The next publication refreshes the tile and shortcut.
    }
    try {
      final aliases = await databaseKeyChannel
          .invokeListMethod<String>('aliases')
          .timeout(timeout);
      // Even a late delivery can remove only the aliases seen under the lock.
      if (aliases != null) {
        await databaseKeyChannel
            .invokeMethod<void>('forget', aliases)
            .timeout(timeout);
      }
    } catch (_) {
      // Without the sealed bytes an old alias opens nothing.
    }
  }

  Future<Uint8List> _bytes(String method, Uint8List argument) async {
    final answer = await databaseKeyChannel.invokeMethod<Uint8List>(
      method,
      argument,
    );
    return answer ?? (throw KeyProtectionFailure('$method: no answer'));
  }
}

/// DPAPI, for the Windows account the app runs under. Each call has an isolate
/// of its own, since one that hangs would hold up the caller and its timeout.
class WindowsKeyProtection implements KeyProtection {
  const WindowsKeyProtection();

  @override
  Future<Uint8List> seal(Uint8List plain) =>
      Isolate.run(() => _transform('CryptProtectData', plain));

  @override
  Future<Uint8List> open(Uint8List sealed) =>
      Isolate.run(() => _transform('CryptUnprotectData', sealed));
}

final class _DataBlob extends Struct {
  @Uint32()
  external int length;

  external Pointer<Uint8> data;
}

/// `CryptProtectData` and `CryptUnprotectData`, which share one signature.
typedef _CryptNative =
    Int32 Function(
      Pointer<_DataBlob> input,
      Pointer<Void> description,
      Pointer<_DataBlob> entropy,
      Pointer<Void> reserved,
      Pointer<Void> prompt,
      Uint32 flags,
      Pointer<_DataBlob> output,
    );
typedef _Crypt =
    int Function(
      Pointer<_DataBlob> input,
      Pointer<Void> description,
      Pointer<_DataBlob> entropy,
      Pointer<Void> reserved,
      Pointer<Void> prompt,
      int flags,
      Pointer<_DataBlob> output,
    );

/// `CRYPTPROTECT_UI_FORBIDDEN`.
const _noDialog = 0x1;

Uint8List _transform(String function, Uint8List input) {
  final kernel = DynamicLibrary.open('kernel32.dll');
  final lastError = kernel.lookupFunction<Uint32 Function(), int Function()>(
    'GetLastError',
    isLeaf: true,
  );
  final localFree = kernel.lookupFunction<
    Pointer<Void> Function(Pointer<Void>),
    Pointer<Void> Function(Pointer<Void>)
  >('LocalFree');
  final crypt = DynamicLibrary.open(
    'crypt32.dll',
  ).lookupFunction<_CryptNative, _Crypt>(function);

  return using((arena) {
    final inputData = arena<Uint8>(input.length);
    inputData.asTypedList(input.length).setAll(0, input);
    final inputBlob =
        arena<_DataBlob>()
          ..ref.length = input.length
          ..ref.data = inputData;
    final outputBlob = arena<_DataBlob>();
    final succeeded = crypt(
      inputBlob,
      nullptr,
      nullptr,
      nullptr,
      nullptr,
      _noDialog,
      outputBlob,
    );
    if (succeeded == 0) {
      throw KeyProtectionFailure('$function ${lastError()}');
    }
    final output = outputBlob.ref;
    try {
      return Uint8List.fromList(output.data.asTypedList(output.length));
    } finally {
      localFree(output.data.cast());
    }
  });
}
