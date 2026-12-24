// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/geo/disk_full.dart';
import 'package:glitch/data/geo/geo_transport.dart';
import 'package:glitch/data/net/update_route.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:path/path.dart' as p;

const _smallCap = 4096;

/// Two routes that both dial the network as it is, so a server tells the second
/// attempt from the first by its own count.
class _TwoRoutes extends UpdateRoutes {
  const _TwoRoutes();

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) =>
      Stream.fromIterable(const [DirectUpdates(), DirectUpdates()]);
}

/// A file that opens on a disk with no room for a byte of it.
class _FileOnFullDisk extends Fake implements File {
  bool _there = false;

  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) async {
    _there = true;
    return _FullDiskWriter();
  }

  @override
  Future<bool> exists() async => _there;

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async {
    _there = false;
    return this;
  }
}

class _FullDiskWriter extends Fake implements RandomAccessFile {
  @override
  Future<RandomAccessFile> writeFrom(
    List<int> buffer, [
    int start = 0,
    int? end,
  ]) async =>
      throw FileSystemException(
        'full',
        'geo',
        OSError('', Platform.isWindows ? 112 : 28),
      );

  @override
  Future<void> close() async {}
}

void main() {
  final servers = <HttpServer>[];
  final transports = <GeoTransport>[];
  late Directory scratch;
  var downloads = 0;

  setUp(() async {
    scratch = await Directory.systemTemp.createTemp('geo_transport_test');
  });

  /// The transport's fetch of [url] into a fresh file of the scratch folder.
  Future<GeoHttpResult> download(
    GeoTransport client,
    Uri url, {
    String? etag,
    String? lastModified,
    void Function(int received, int total)? onProgress,
  }) => client.fetch(
    url,
    owner: const UserOwner(),
    destination: File(p.join(scratch.path, 'download-${downloads++}')),
    etag: etag,
    lastModified: lastModified,
    onProgress: onProgress,
  );

  List<int> bytesOf(GeoHttpResult result) =>
      (result as GeoHttpDownloaded).file.readAsBytesSync();

  Future<HttpServer> serve(
    void Function(HttpRequest request) handle, {
    String host = '127.0.0.1',
  }) async {
    final server = await HttpServer.bind(host, 0);
    server.listen(handle);
    servers.add(server);
    return server;
  }

  Uri urlOf(HttpServer server, [String path = '/geoip.dat']) =>
      Uri.parse('http://${server.address.host}:${server.port}$path');

  GeoTransport transport({
    Duration stallTimeout = const Duration(seconds: 5),
    Duration totalTimeout = const Duration(minutes: 1),
    int maximumBytes = _smallCap,
    UpdateRoutes? routes,
  }) {
    final client = GeoTransport(
      version: '9.9.9',
      platform: 'testos',
      routes: routes,
      stallTimeout: stallTimeout,
      totalTimeout: totalTimeout,
      maximumBytes: maximumBytes,
    );
    transports.add(client);
    return client;
  }

  tearDown(() async {
    for (final client in transports) {
      client.close();
    }
    transports.clear();
    for (final server in servers) {
      await server.close(force: true);
    }
    servers.clear();
    await scratch.delete(recursive: true);
  });

  test('the ceiling is a hundred and fifty megabytes', () {
    expect(maximumGeoBytes, 150 * 1024 * 1024);
  });

  group('a conditional fetch', () {
    test('sends the stored validators and reads back a 304', () async {
      late Map<String, List<String>> sent;
      final server = await serve((request) {
        sent = {};
        request.headers.forEach((name, values) => sent[name] = values);
        request.response
          ..statusCode = HttpStatus.notModified
          ..close();
      });

      final result = await download(
        transport(),
        urlOf(server),
        etag: 'W/"v1"',
        lastModified: 'Wed, 21 Oct 2026 07:28:00 GMT',
      );

      expect(result, isA<GeoHttpNotModified>());
      expect(sent['if-none-match'], ['W/"v1"']);
      expect(sent['if-modified-since'], ['Wed, 21 Oct 2026 07:28:00 GMT']);
    });

    test('hands back the body and the validators it carried', () async {
      final server = await serve((request) {
        request.response.headers
          ..set(HttpHeaders.etagHeader, '"abc"')
          ..set(
            HttpHeaders.lastModifiedHeader,
            'Wed, 21 Oct 2026 07:28:00 GMT',
          );
        request.response
          ..add(const [1, 2, 3, 4])
          ..close();
      });

      final result = await download(transport(), urlOf(server));

      expect(result, isA<GeoHttpDownloaded>());
      final body = result as GeoHttpDownloaded;
      expect(bytesOf(result), [1, 2, 3, 4]);
      expect(body.bytes, 4);
      expect(body.sha256, sha256.convert(const [1, 2, 3, 4]).toString());
      expect(body.etag, '"abc"');
      expect(body.lastModified, 'Wed, 21 Oct 2026 07:28:00 GMT');
    });

    test('a non-200, non-304 status is a transport failure', () async {
      final server = await serve((request) {
        request.response
          ..statusCode = HttpStatus.internalServerError
          ..close();
      });

      expect(await download(transport(), urlOf(server)), isA<GeoHttpFailed>());
    });
  });

  group('an error body that never ends', () {
    for (final status in [
      HttpStatus.notFound,
      HttpStatus.internalServerError,
    ]) {
      test('is abandoned as a transport failure after $status', () async {
        final server = await serve((request) {
          request.response
            ..statusCode = status
            ..headers.chunkedTransferEncoding = true
            ..bufferOutput = false;
          request.response
            ..add(const [0x61])
            ..flush();
        });

        final watch = Stopwatch()..start();
        final result = await download(
          transport(stallTimeout: const Duration(milliseconds: 400)),
          urlOf(server),
        );

        expect(result, isA<GeoHttpFailed>());
        expect(watch.elapsed, lessThan(const Duration(seconds: 4)));
      });
    }
  });

  group('the size ceiling', () {
    test('a declared Content-Length at or above the cap is refused before the '
        'body is read', () async {
      // The head declares a length past the cap; the declared body never
      // follows. A single byte is written so the head is committed to the wire
      // — a flush with nothing buffered sends nothing — and no more. A
      // transport that read the body rather than refusing on the header would
      // stall to a timeout; refusing on the header alone comes back as TooLarge.
      final server = await serve((request) {
        request.response.headers.contentLength = _smallCap + 1;
        request.response.bufferOutput = false;
        request.response
          ..add(const [0x61])
          ..flush();
      });

      final result = await download(
        transport(stallTimeout: const Duration(seconds: 3)),
        urlOf(server),
      );

      expect(result, isA<GeoHttpTooLarge>());
      expect((result as GeoHttpTooLarge).bytes, _smallCap + 1);
    });

    test('a body just under the cap is delivered whole', () async {
      final server = await serve((request) {
        request.response
          ..add(List.filled(_smallCap - 1, 0x61))
          ..close();
      });

      final result = await download(transport(), urlOf(server));

      expect(result, isA<GeoHttpDownloaded>());
      expect(bytesOf(result), hasLength(_smallCap - 1));
    });

    test('a body of exactly the cap is kept', () async {
      final server = await serve((request) {
        request.response
          ..add(List.filled(_smallCap, 0x61))
          ..close();
      });

      final result = await download(transport(), urlOf(server));

      expect(result, isA<GeoHttpDownloaded>());
      expect(bytesOf(result), hasLength(_smallCap));
    });

    test(
      'a body one byte past the cap is refused and leaves no file',
      () async {
        final server = await serve((request) {
          request.response
            ..headers.chunkedTransferEncoding = true
            ..add(List.filled(_smallCap + 1, 0x61))
            ..close();
        });
        final destination = File(p.join(scratch.path, 'refused'));

        final result = await transport().fetch(
          urlOf(server),
          owner: const UserOwner(),
          destination: destination,
        );

        expect(result, isA<GeoHttpTooLarge>());
        expect(destination.existsSync(), isFalse);
      },
    );

    test('a failed transfer leaves no file', () async {
      final server = await serve((request) {
        request.response
          ..statusCode = HttpStatus.internalServerError
          ..close();
      });
      final destination = File(p.join(scratch.path, 'failed'));

      await transport().fetch(
        urlOf(server),
        owner: const UserOwner(),
        destination: destination,
      );

      expect(destination.existsSync(), isFalse);
    });

    test('a chunked body with no Content-Length is aborted the moment it crosses '
        'the cap', () async {
      // No length is declared and the body never ends, so a full read is
      // impossible: only the streaming abort can end this as TooLarge.
      Timer? drip;
      final server = await serve((request) {
        request.response.headers.chunkedTransferEncoding = true;
        // The default 8 KB output buffer would hold the first write until a
        // later flush; unbuffered, it reaches the client at once.
        request.response.bufferOutput = false;
        request.response.add(List.filled(_smallCap + 512, 0x61));
        drip = Timer.periodic(const Duration(milliseconds: 10), (timer) async {
          try {
            request.response.add(const [0x61]);
            await request.response.flush();
          } on Object {
            timer.cancel();
          }
        });
      });
      addTearDown(() => drip?.cancel());

      final elapsed = Stopwatch()..start();
      final result = await download(
        transport(
          stallTimeout: const Duration(seconds: 5),
          totalTimeout: const Duration(seconds: 30),
        ),
        urlOf(server),
      );

      expect(result, isA<GeoHttpTooLarge>());
      expect(
        (result as GeoHttpTooLarge).bytes,
        greaterThanOrEqualTo(_smallCap),
      );
      // It cannot have read to the end, and it did not wait for either timeout.
      expect(elapsed.elapsed, lessThan(const Duration(seconds: 3)));
    });
  });

  test(
    'each chunk is written before the next is taken from the socket',
    () async {
      final server = await serve((request) async {
        request.response.headers.contentLength = 8 * 1024;
        request.response.bufferOutput = false;
        for (var i = 0; i < 8; i++) {
          request.response.add(Uint8List(1024));
          await request.response.flush();
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        await request.response.close();
      });
      final slowDisk = _SlowDiskFile(File(p.join(scratch.path, 'slow.dat')));

      final result = await transport(
        maximumBytes: 16 * 1024,
      ).fetch(urlOf(server), owner: const UserOwner(), destination: slowDisk);

      expect(result, isA<GeoHttpDownloaded>());
      expect(slowDisk.written, 8 * 1024);
      expect(slowDisk.mostWritesAtOnce, 1);
      expect(slowDisk.closed, isTrue);
      expect(
        (result as GeoHttpDownloaded).sha256,
        sha256.convert(Uint8List(8 * 1024)).toString(),
      );
    },
  );

  group('redirects', () {
    Future<HttpServer> chainOf(int hops) => serve((request) {
      final hop = int.parse(request.uri.pathSegments.last);
      if (hop < hops) {
        request.response.redirect(
          Uri.parse('/hop/${hop + 1}'),
          status: HttpStatus.movedTemporarily,
        );
        return;
      }
      request.response
        ..add(const [9])
        ..close();
    });

    test('are followed for five hops', () async {
      final server = await chainOf(5);

      final result = await download(transport(), urlOf(server, '/hop/0'));

      expect(result, isA<GeoHttpDownloaded>());
      expect(bytesOf(result), [9]);
    });

    test('give up on the sixth', () async {
      final server = await chainOf(6);

      expect(
        await download(transport(), urlOf(server, '/hop/0')),
        isA<GeoHttpFailed>(),
      );
    });

    test('reach another host without reporting where they landed', () async {
      final elsewhere = await serve((request) {
        request.response
          ..add(const [7])
          ..close();
      }, host: 'localhost');
      final server = await serve((request) {
        request.response.redirect(
          urlOf(elsewhere),
          status: HttpStatus.movedPermanently,
        );
      });

      expect(urlOf(elsewhere).host, isNot(urlOf(server).host));

      final result = await download(transport(), urlOf(server));

      expect(bytesOf(result), [7]);
      expect('$result', isNot(contains(urlOf(elsewhere).host)));
    });

    test('a Location off http(s) is refused rather than followed', () async {
      final client = transport();
      for (final location in const [
        'ftp://example.com/geoip.dat',
        'file:///etc/passwd',
        'data:application/octet-stream,AAAA',
      ]) {
        final server = await serve((request) {
          request.response
            ..statusCode = HttpStatus.movedPermanently
            ..headers.set(HttpHeaders.locationHeader, location)
            ..close();
        });

        expect(
          await download(client, urlOf(server)),
          isA<GeoHttpFailed>(),
          reason: location,
        );
      }
    });
  });

  group('another route', () {
    test('is tried from the first address when the host a redirect leads to '
        'is closed', () async {
      final closed = await HttpServer.bind('127.0.0.1', 0);
      final closedAddress = urlOf(closed);
      await closed.close(force: true);
      final assets = await serve((request) {
        request.response
          ..add(const [1, 2, 3])
          ..close();
      });
      var asked = 0;
      final server = await serve((request) {
        request.response.redirect(++asked == 1 ? closedAddress : urlOf(assets));
      });

      final result = await download(
        transport(routes: const _TwoRoutes()),
        urlOf(server),
      );

      expect(bytesOf(result), [1, 2, 3]);
      expect(asked, 2);
    });

    test('is tried when the body stops before its end', () async {
      var asked = 0;
      final server = await serve((request) {
        if (++asked > 1) {
          request.response
            ..add(const [1, 2, 3])
            ..close();
          return;
        }
        request.response
          ..headers.chunkedTransferEncoding = true
          ..bufferOutput = false;
        request.response
          ..add(const [9])
          ..flush();
      });

      final result = await download(
        transport(
          routes: const _TwoRoutes(),
          stallTimeout: const Duration(milliseconds: 400),
        ),
        urlOf(server),
      );

      expect(bytesOf(result), [1, 2, 3]);
    });

    test('is not tried after a 404, even one whose body never ends', () async {
      var asked = 0;
      final server = await serve((request) {
        asked++;
        request.response
          ..statusCode = HttpStatus.notFound
          ..headers.chunkedTransferEncoding = true
          ..bufferOutput = false;
        request.response
          ..add(const [0x61])
          ..flush();
      });

      final result = await download(
        transport(
          routes: const _TwoRoutes(),
          stallTimeout: const Duration(milliseconds: 400),
        ),
        urlOf(server),
      );

      expect(result, isA<GeoHttpFailed>());
      expect(asked, 1);
    });

    test('is not tried for a file that is too large', () async {
      var asked = 0;
      final server = await serve((request) {
        asked++;
        request.response
          ..add(Uint8List(_smallCap + 1))
          ..close();
      });

      final result = await download(
        transport(routes: const _TwoRoutes()),
        urlOf(server),
      );

      expect(result, isA<GeoHttpTooLarge>());
      expect(asked, 1);
    });

    test('is not tried when the file cannot be written', () async {
      var asked = 0;
      final server = await serve((request) {
        asked++;
        request.response
          ..add(const [1])
          ..close();
      });

      final result = await transport(routes: const _TwoRoutes()).fetch(
        urlOf(server),
        owner: const UserOwner(),
        destination: File(scratch.path),
      );

      expect(result, isA<GeoHttpFailed>());
      expect(asked, 1);
    });
  });

  test('a disk that fills is thrown as that, with no file left and no other '
      'route tried', () async {
    var asked = 0;
    final server = await serve((request) {
      asked++;
      request.response
        ..add(const [1])
        ..close();
    });
    final destination = _FileOnFullDisk();

    await expectLater(
      transport(routes: const _TwoRoutes()).fetch(
        urlOf(server),
        owner: const UserOwner(),
        destination: destination,
      ),
      throwsA(isA<FileSystemException>().having(isDiskFull, 'full', isTrue)),
    );

    expect(await destination.exists(), isFalse);
    expect(asked, 1);
  });

  group('download progress', () {
    test('reports a running total against the declared length', () async {
      // Three bursts of three chunks spaced 15 ms apart with 150 ms pauses:
      // chunks inside a burst fall under the 100 ms interval, including the
      // last chunk.
      const bursts = 3;
      const chunksPerBurst = 3;
      const chunkBytes = 10;
      const totalChunks = bursts * chunksPerBurst;
      const totalBytes = totalChunks * chunkBytes;
      final server = await serve((request) {
        request.response.headers.contentLength = totalBytes;
        request.response.bufferOutput = false;
        () async {
          for (var burst = 0; burst < bursts; burst++) {
            if (burst > 0) {
              await Future<void>.delayed(const Duration(milliseconds: 150));
            }
            for (var chunk = 0; chunk < chunksPerBurst; chunk++) {
              if (chunk > 0) {
                await Future<void>.delayed(const Duration(milliseconds: 15));
              }
              request.response.add(List.filled(chunkBytes, 0x61));
              await request.response.flush();
            }
          }
          await request.response.close();
        }();
      });

      final received = <int>[];
      final totals = <int>[];
      final reportedAt = <Duration>[];
      final clock = Stopwatch()..start();
      final result = await download(
        transport(),
        urlOf(server),
        onProgress: (r, t) {
          received.add(r);
          totals.add(t);
          reportedAt.add(clock.elapsed);
        },
      );

      expect(result, isA<GeoHttpDownloaded>());
      expect(received.length, greaterThanOrEqualTo(bursts + 1));
      expect(received.length, lessThan(totalChunks));
      expect(received.last, totalBytes);
      expect(totals.last, received.last);
      for (var i = 1; i < received.length; i++) {
        expect(received[i], greaterThan(received[i - 1]));
      }
      var spaced = 0;
      for (var index = 1; index < reportedAt.length - 1; index++) {
        expect(
          reportedAt[index] - reportedAt[index - 1],
          greaterThanOrEqualTo(const Duration(milliseconds: 90)),
        );
        spaced++;
      }
      expect(spaced, greaterThanOrEqualTo(bursts - 1));
      expect(totals, everyElement(totalBytes));
    });

    test('reports -1 as the total when the length is undeclared', () async {
      final server = await serve((request) {
        request.response.headers.chunkedTransferEncoding = true;
        request.response
          ..add(const [1, 2, 3, 4])
          ..close();
      });

      int? seenTotal;
      final result = await download(
        transport(),
        urlOf(server),
        onProgress: (_, total) => seenTotal = total,
      );

      expect(result, isA<GeoHttpDownloaded>());
      expect(seenTotal, -1);
    });
  });

  group('the digest sidecar', () {
    Future<String?> digestFrom(String body, {int status = 200}) async {
      final server = await serve((request) {
        request.response.statusCode = status;
        if (status == 200) request.response.write(body);
        request.response.close();
      });
      return transport().fetchDigest(
        urlOf(server, '/geoip.dat.sha256'),
        owner: const UserOwner(),
      );
    }

    test('reads a bare 64-hex digest', () async {
      final digest = 'a' * 64;
      expect(await digestFrom(digest), digest);
    });

    test('lower-cases what it reads', () async {
      expect(await digestFrom('A' * 64), 'a' * 64);
    });

    test('takes the digest ahead of a filename', () async {
      final digest = 'b' * 64;
      expect(await digestFrom('$digest  geoip.dat\n'), digest);
    });

    test('is null when the body is not a digest', () async {
      expect(await digestFrom('not a digest'), isNull);
      expect(await digestFrom('c' * 63), isNull);
    });

    test('is null when there is no sidecar', () async {
      expect(await digestFrom('', status: 404), isNull);
    });
  });

  group('what a result never carries', () {
    test('a body describes its length, never its bytes', () async {
      final server = await serve((request) {
        request.response
          ..write('secret-geo-token-payload')
          ..close();
      });

      final result = await download(transport(), urlOf(server));

      expect('$result', contains('bytes'));
      expect('$result', isNot(contains('secret')));
    });

    test('a refused connection is a transport failure, not a throw', () async {
      final closed = await HttpServer.bind('127.0.0.1', 0);
      final url = urlOf(closed);
      await closed.close(force: true);

      expect(await download(transport(), url), isA<GeoHttpFailed>());
    });
  });
}

/// A destination whose writes take a while and which counts how many are open at
/// once: a writer that does not wait for each one has several.
class _SlowDiskFile implements File {
  _SlowDiskFile(this._destination);

  final File _destination;
  int written = 0;
  int mostWritesAtOnce = 0;
  bool closed = false;
  var _open = 0;

  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) async =>
      _SlowDisk(this, await _destination.open(mode: mode));

  @override
  String get path => _destination.path;

  @override
  Future<bool> exists() => _destination.exists();

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) =>
      _destination.delete(recursive: recursive);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _SlowDisk implements RandomAccessFile {
  _SlowDisk(this._file, this._destination);

  final _SlowDiskFile _file;
  final RandomAccessFile _destination;

  @override
  Future<RandomAccessFile> writeFrom(
    List<int> buffer, [
    int start = 0,
    int? end,
  ]) async {
    _file._open++;
    if (_file._open > _file.mostWritesAtOnce) {
      _file.mostWritesAtOnce = _file._open;
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await _destination.writeFrom(buffer, start, end);
    _file.written += (end ?? buffer.length) - start;
    _file._open--;
    return this;
  }

  @override
  Future<void> close() async {
    await _destination.close();
    _file.closed = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
