// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'update_route.dart';

/// The proxy answered, but not with a connection to the target.
class Socks5Refused implements Exception {
  const Socks5Refused(this.reason, {this.code});

  final String reason;

  /// The reply to the CONNECT, where that is what refused.
  final int? code;

  @override
  String toString() => 'Socks5Refused($reason)';
}

/// Dials [target] through the SOCKS5 proxy [proxy] and hands `HttpClient` the
/// open connection (`HttpClient.connectionFactory`). An `https` target is
/// secured here, since the client adds no TLS to a connection a factory made for
/// a direct route.
///
/// The target's name goes to the proxy as a name unless it is an address, so
/// the lookup is the proxy's. No path of this function dials the target itself.
///
/// With [closesDuringTls] a cancel closes the connection in the middle of the
/// TLS handshake too, at the cost of one more connection on loopback.
/// [onConnected] hears that the proxy has connected to the target, before TLS.
Future<ConnectionTask<Socket>> connectThroughSocks5(
  Uri target,
  ProxyAddress proxy, {
  required Duration timeout,
  bool closesDuringTls = false,
  void Function()? onConnected,
}) async {
  final dialing = Socket.startConnect(proxy.host, proxy.port);
  Socket? open;
  var cancelled = false;
  Future<Socket> established() async {
    final raw = open = await (await dialing).socket.timeout(timeout);
    if (cancelled) raw.destroy();
    final inbox = _Inbox(raw);
    try {
      await _negotiate(raw, inbox, proxy, target).timeout(timeout);
    } on Object {
      raw.destroy();
      rethrow;
    }
    onConnected?.call();
    if (target.scheme == 'https') {
      if (closesDuringTls) {
        final near = await _bridgedTo(_ResumedSocket(raw, inbox));
        return SecureSocket.secure(near, host: target.host);
      }
      inbox.pause();
      return SecureSocket.secure(raw, host: target.host);
    }
    return _ResumedSocket(raw, inbox);
  }

  return ConnectionTask.fromSocket(established(), () {
    cancelled = true;
    open?.destroy();
    dialing.then((task) => task.cancel()).ignore();
  });
}

/// A loopback connection whose bytes [carrier] carries, and which ends with it.
/// `SecureSocket` takes over the socket it is given, and nothing can close that
/// one until TLS is done; behind this one [carrier] stays ours to close.
Future<Socket> _bridgedTo(Socket carrier) async {
  final listener = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  try {
    final accepted = listener.first..ignore();
    final near = await Socket.connect(listener.address, listener.port);
    final far = await accepted;
    if (far.remotePort != near.port) {
      near.destroy();
      far.destroy();
      throw const Socks5Refused('bridge');
    }
    // Either end can go first, and the other then fails to write.
    carrier.listen(
      far.add,
      // Closed rather than destroyed, which would drop what is not sent yet.
      onDone: () => far.close().ignore(),
      onError: (Object _) => far.destroy(),
    );
    unawaited(
      carrier
          .addStream(far)
          .then((_) {}, onError: (_) {})
          .whenComplete(carrier.destroy),
    );
    return near;
  } on Object {
    carrier.destroy();
    rethrow;
  } finally {
    listener.close().ignore();
  }
}

/// Whether a SOCKS5 request can carry [host], whose length is one byte there.
bool fitsSocks5Name(String host) => utf8.encode(host).length <= 255;

const _version = 5;
const _noAuthentication = 0;
const _passwordAuthentication = 2;
const _noAcceptableMethod = 0xff;

Future<void> _negotiate(
  Socket socket,
  _Inbox inbox,
  ProxyAddress proxy,
  Uri target,
) async {
  socket.add(
    proxy.hasLogin
        ? [_version, 2, _noAuthentication, _passwordAuthentication]
        : [_version, 1, _noAuthentication],
  );
  final choice = await inbox.take(2);
  if (choice[0] != _version || choice[1] == _noAcceptableMethod) {
    throw const Socks5Refused('method');
  }
  if (choice[1] == _passwordAuthentication) {
    if (!proxy.hasLogin) throw const Socks5Refused('login');
    final user = utf8.encode(proxy.user!);
    final password = utf8.encode(proxy.password!);
    if (user.length > 255 || password.length > 255) {
      throw const Socks5Refused('login');
    }
    socket.add([1, user.length, ...user, password.length, ...password]);
    final verdict = await inbox.take(2);
    if (verdict[1] != 0) throw const Socks5Refused('login');
  } else if (choice[1] != _noAuthentication) {
    throw const Socks5Refused('method');
  }

  final port = target.port;
  final literal = InternetAddress.tryParse(target.host);
  final destination = switch (literal) {
    null => () {
      if (!fitsSocks5Name(target.host)) throw const Socks5Refused('name');
      final name = utf8.encode(target.host);
      return [3, name.length, ...name];
    }(),
    final address => [
      address.type == InternetAddressType.IPv4 ? 1 : 4,
      ...address.rawAddress,
    ],
  };
  socket.add([_version, 1, 0, ...destination, port >> 8, port & 0xff]);

  final head = await inbox.take(4);
  if (head[0] != _version) throw const Socks5Refused('reply');
  if (head[1] != 0) throw Socks5Refused('code ${head[1]}', code: head[1]);
  final addressLength = switch (head[3]) {
    1 => 4,
    4 => 16,
    3 => (await inbox.take(1))[0],
    _ => throw const Socks5Refused('reply'),
  };
  await inbox.take(addressLength + 2);
}

/// One subscription on the socket's bytes, read a count at a time during the
/// handshake. The subscription stays open after it: a `Socket` is listened to
/// once, so what follows reads from this one.
class _Inbox {
  _Inbox(Socket socket) {
    subscription = socket.listen(
      (chunk) {
        _held.add(chunk);
        _wake();
      },
      onError: (Object error, StackTrace stackTrace) {
        _failure = (error, stackTrace);
        _wake();
      },
      onDone: () {
        _closed = true;
        _wake();
      },
    );
  }

  late final StreamSubscription<Uint8List> subscription;
  final BytesBuilder _held = BytesBuilder(copy: false);
  Completer<void>? _waiting;
  bool _closed = false;
  (Object, StackTrace)? _failure;

  void _wake() {
    final waiting = _waiting;
    _waiting = null;
    waiting?.complete();
  }

  Future<Uint8List> take(int count) async {
    while (_held.length < count) {
      final failure = _failure;
      if (failure != null) {
        Error.throwWithStackTrace(failure.$1, failure.$2);
      }
      if (_closed) throw const Socks5Refused('closed');
      final waiting = _waiting = Completer<void>();
      await waiting.future;
    }
    final all = _held.takeBytes();
    _held.add(Uint8List.sublistView(all, count));
    return Uint8List.sublistView(all, 0, count);
  }

  /// What the proxy sent past the reply, which a well-behaved one does not.
  Uint8List takeRest() => _held.takeBytes();

  bool get isClosed => _closed;

  void pause() => subscription.pause();
}

/// The socket after the handshake: its writes are the socket's own, and its one
/// listener takes over the subscription the handshake read with.
class _ResumedSocket extends Stream<Uint8List> implements Socket {
  _ResumedSocket(this._socket, this._inbox);

  final Socket _socket;
  final _Inbox _inbox;

  @override
  StreamSubscription<Uint8List> listen(
    void Function(Uint8List event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final subscription =
        _inbox.subscription
          ..onData(onData)
          ..onError(onError)
          ..onDone(onDone);
    final rest = _inbox.takeRest();
    if (rest.isNotEmpty && onData != null) {
      scheduleMicrotask(() => onData(rest));
    }
    // A subscription says once that the connection ended, and it may have.
    if (_inbox.isClosed && onDone != null) scheduleMicrotask(onDone);
    return subscription;
  }

  @override
  Encoding get encoding => _socket.encoding;

  @override
  set encoding(Encoding value) => _socket.encoding = value;

  @override
  void add(List<int> data) => _socket.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _socket.addError(error, stackTrace);

  @override
  Future<void> addStream(Stream<List<int>> stream) => _socket.addStream(stream);

  @override
  Future<void> close() => _socket.close();

  @override
  Future<void> get done => _socket.done;

  @override
  Future<void> flush() => _socket.flush();

  @override
  void write(Object? object) => _socket.write(object);

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) =>
      _socket.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => _socket.writeCharCode(charCode);

  @override
  void writeln([Object? object = '']) => _socket.writeln(object);

  @override
  InternetAddress get address => _socket.address;

  @override
  InternetAddress get remoteAddress => _socket.remoteAddress;

  @override
  int get port => _socket.port;

  @override
  int get remotePort => _socket.remotePort;

  @override
  void destroy() => _socket.destroy();

  @override
  bool setOption(SocketOption option, bool enabled) =>
      _socket.setOption(option, enabled);

  @override
  Uint8List getRawOption(RawSocketOption option) =>
      _socket.getRawOption(option);

  @override
  void setRawOption(RawSocketOption option) => _socket.setRawOption(option);
}
