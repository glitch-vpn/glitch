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
  const Socks5Refused(this.reason) : code = null;

  /// The reply to the CONNECT was [code] and not a connection.
  const Socks5Refused.reply(int this.code) : reason = 'code $code';

  final String reason;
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
/// [onConnected] is called when the proxy has answered with a connection, before
/// the first byte for the target.
///
/// Cancelling the task closes the connection at once, in the middle of the
/// proxy's handshake or of TLS as well. That needs the raw socket: a `Socket`
/// handed to `SecureSocket.secure` can no longer be closed until TLS is done.
Future<ConnectionTask<Socket>> connectThroughSocks5(
  Uri target,
  ProxyAddress proxy, {
  required Duration timeout,
  void Function()? onConnected,
}) async {
  final dialing = RawSocket.startConnect(proxy.host, proxy.port);
  final cancelled = Completer<Socket>();
  RawSocket? open;

  void close() => unawaited(open?.close());

  Future<Socket> established() async {
    final raw = open = await (await dialing).socket.timeout(timeout);
    try {
      if (cancelled.isCompleted) throw const SocketException.closed();
      final wire = _HandshakeWire(raw);
      await _negotiate(wire, proxy, target).timeout(timeout);
      if (cancelled.isCompleted) throw const SocketException.closed();
      onConnected?.call();
      if (target.scheme != 'https') {
        return _DialledSocket(raw, wire.subscription);
      }
      final secured = await RawSecureSocket.secure(
        raw,
        subscription: wire.subscription,
        host: target.host,
      );
      return _DialledSocket(secured);
    } on Object {
      close();
      rethrow;
    }
  }

  return ConnectionTask.fromSocket(
    Future.any([established(), cancelled.future]),
    () {
      if (cancelled.isCompleted) return;
      cancelled.completeError(const SocketException('Connection cancelled'));
      unawaited(dialing.then((task) => task.cancel(), onError: (_) {}));
      close();
    },
  );
}

const _version = 5;
const _noAuthentication = 0;
const _passwordAuthentication = 2;
const _noAcceptableMethod = 0xff;

Future<void> _negotiate(
  _HandshakeWire wire,
  ProxyAddress proxy,
  Uri target,
) async {
  await wire.send(
    proxy.hasLogin
        ? [_version, 2, _noAuthentication, _passwordAuthentication]
        : [_version, 1, _noAuthentication],
  );
  final choice = await wire.take(2);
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
    await wire.send([1, user.length, ...user, password.length, ...password]);
    final verdict = await wire.take(2);
    if (verdict[1] != 0) throw const Socks5Refused('login');
  } else if (choice[1] != _noAuthentication) {
    throw const Socks5Refused('method');
  }

  final port = target.port;
  final literal = InternetAddress.tryParse(target.host);
  final destination = switch (literal) {
    null => () {
      final name = utf8.encode(target.host);
      if (name.length > 255) throw const Socks5Refused('name');
      return [3, name.length, ...name];
    }(),
    final address => [
      address.type == InternetAddressType.IPv4 ? 1 : 4,
      ...address.rawAddress,
    ],
  };
  await wire.send([_version, 1, 0, ...destination, port >> 8, port & 0xff]);

  final head = await wire.take(4);
  if (head[0] != _version) throw const Socks5Refused('reply');
  if (head[1] != 0) throw Socks5Refused.reply(head[1]);
  final addressLength = switch (head[3]) {
    1 => 4,
    4 => 16,
    3 => (await wire.take(1))[0],
    _ => throw const Socks5Refused('reply'),
  };
  await wire.take(addressLength + 2);
}

/// The raw socket during the proxy's handshake: whole messages out, and a count
/// of bytes at a time in. It never reads past what is asked for, so everything
/// after the proxy's reply is left to whoever takes [subscription] over.
class _HandshakeWire {
  _HandshakeWire(this._raw) {
    _raw
      ..readEventsEnabled = false
      ..writeEventsEnabled = false;
    subscription = _raw.listen(
      (event) {
        if (event == RawSocketEvent.readClosed ||
            event == RawSocketEvent.closed) {
          _closed = true;
        }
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

  final RawSocket _raw;
  late final StreamSubscription<RawSocketEvent> subscription;
  Completer<void>? _waiting;
  bool _closed = false;
  (Object, StackTrace)? _failure;

  void _wake() {
    final waiting = _waiting;
    _waiting = null;
    waiting?.complete();
  }

  Future<void> _nextEvent() {
    if (_failure case (final error, final stackTrace)?) {
      Error.throwWithStackTrace(error, stackTrace);
    }
    if (_closed) throw const Socks5Refused('closed');
    return (_waiting = Completer<void>()).future;
  }

  Future<void> send(List<int> message) async {
    var sent = _raw.write(message);
    while (sent < message.length) {
      final event = _nextEvent();
      _raw.writeEventsEnabled = true;
      await event;
      sent += _raw.write(message, sent);
    }
  }

  Future<Uint8List> take(int count) async {
    final taken = BytesBuilder(copy: false);
    while (true) {
      final chunk = _raw.read(count - taken.length);
      if (chunk != null) taken.add(chunk);
      if (taken.length == count) return taken.takeBytes();
      final event = _nextEvent();
      _raw.readEventsEnabled = true;
      await event;
      _raw.readEventsEnabled = false;
    }
  }
}

/// A [Socket] over a raw one, plain or secured, which `dart:io` makes for its
/// own sockets only.
class _DialledSocket extends Stream<Uint8List> implements Socket {
  /// [subscription] is the one [_raw] is listened to with already: a raw socket
  /// is listened to once.
  _DialledSocket(
    this._raw, [
    StreamSubscription<RawSocketEvent>? subscription,
  ]) {
    _raw
      ..readEventsEnabled = false
      ..writeEventsEnabled = false;
    _incoming
      ..onListen = _followReader
      ..onPause = _followReader
      ..onResume = _followReader
      ..onCancel = _endReading;
    (subscription ?? _raw.listen(null))
      ..onData(_onEvent)
      ..onError(_onError)
      ..onDone(_end);
  }

  final RawSocket _raw;
  final _incoming = StreamController<Uint8List>(sync: true);
  late final _outgoing = _RawSocketConsumer(this);
  late final IOSink _sink = IOSink(_outgoing);
  bool _closed = false;

  void _followReader() {
    if (_closed) return;
    _raw.readEventsEnabled = _incoming.hasListener && !_incoming.isPaused;
  }

  void _onEvent(RawSocketEvent event) {
    if (_closed) return;
    if (event == RawSocketEvent.read) {
      final chunk = _raw.read();
      if (chunk != null) _incoming.add(chunk);
    } else if (event == RawSocketEvent.write) {
      _outgoing.proceed();
    } else {
      unawaited(_incoming.close());
    }
  }

  /// The reader has the end of what the host sends, or wants no more of it.
  /// What is still being written goes on.
  void _endReading() {
    if (!_closed) _raw.shutdown(SocketDirection.receive);
  }

  /// The writer hears of it first: a reader can destroy the socket for the same
  /// error, which would end the writing without one.
  void _onError(Object error, StackTrace stackTrace) {
    _outgoing.end(error, stackTrace);
    if (!_incoming.isClosed) _incoming.addError(error, stackTrace);
    unawaited(_incoming.close());
  }

  void _end() {
    _outgoing.end();
    unawaited(_incoming.close());
  }

  @override
  StreamSubscription<Uint8List> listen(
    void Function(Uint8List event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => _incoming.stream.listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  void destroy() {
    if (_closed) return;
    _closed = true;
    unawaited(_raw.close());
    _end();
  }

  @override
  Encoding get encoding => _sink.encoding;

  @override
  set encoding(Encoding value) => _sink.encoding = value;

  @override
  void add(List<int> data) => _sink.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      throw UnsupportedError('A socket carries no errors');

  @override
  Future<void> addStream(Stream<List<int>> stream) => _sink.addStream(stream);

  @override
  Future<void> close() => _sink.close();

  @override
  Future<void> get done => _sink.done;

  @override
  Future<void> flush() => _sink.flush();

  @override
  void write(Object? object) => _sink.write(object);

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) =>
      _sink.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => _sink.writeCharCode(charCode);

  @override
  void writeln([Object? object = '']) => _sink.writeln(object);

  @override
  InternetAddress get address => _raw.address;

  @override
  InternetAddress get remoteAddress => _raw.remoteAddress;

  @override
  int get port => _raw.port;

  @override
  int get remotePort => _raw.remotePort;

  @override
  bool setOption(SocketOption option, bool enabled) =>
      _raw.setOption(option, enabled);

  @override
  Uint8List getRawOption(RawSocketOption option) => _raw.getRawOption(option);

  @override
  void setRawOption(RawSocketOption option) => _raw.setRawOption(option);
}

/// Writes what the socket's sink is given, a chunk at a time: the next one is
/// asked for once the one before is out.
///
/// Windows takes a chunk and sends it after [RawSocket.write] has returned. It
/// is out at the write event that follows, which the raw socket sends with no
/// write pending.
class _RawSocketConsumer implements StreamConsumer<List<int>> {
  _RawSocketConsumer(this._socket);

  final _DialledSocket _socket;
  StreamSubscription<List<int>>? _source;
  Completer<void>? _written;
  List<int>? _chunk;
  int _offset = 0;

  @override
  Future<void> addStream(Stream<List<int>> stream) {
    if (_socket._closed) return Future.value();
    final written = _written = Completer<void>();
    _source = stream.listen(
      (chunk) {
        _chunk = chunk;
        _offset = 0;
        _source?.pause();
        proceed();
      },
      onError: _fail,
      onDone: _finish,
      cancelOnError: true,
    );
    return written.future;
  }

  /// Writes on, with no write pending.
  void proceed() {
    final chunk = _chunk;
    if (chunk == null || _socket._closed) return;
    if (_offset == chunk.length) {
      _chunk = null;
      _source?.resume();
      return;
    }
    try {
      _offset += _socket._raw.write(chunk, _offset);
    } on Object catch (error, stackTrace) {
      _fail(error, stackTrace);
      return;
    }
    _socket._raw.writeEventsEnabled = true;
  }

  void _fail(Object error, StackTrace stackTrace) {
    end(error, stackTrace);
    _socket.destroy();
  }

  /// The socket is over, so nothing more is written.
  void end([Object? error, StackTrace? stackTrace]) {
    unawaited(_source?.cancel());
    _source = null;
    _chunk = null;
    _finish(error, stackTrace);
  }

  void _finish([Object? error, StackTrace? stackTrace]) {
    final written = _written;
    _written = null;
    if (written == null) return;
    if (error == null) {
      written.complete();
    } else {
      written.completeError(error, stackTrace);
    }
  }

  @override
  Future<void> close() async {
    if (!_socket._closed) _socket._raw.shutdown(SocketDirection.send);
  }
}
