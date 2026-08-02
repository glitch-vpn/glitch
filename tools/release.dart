// ignore_for_file: avoid_print
library;

/// Glitch VPN release script.
///
/// Usage:
///   dart run tools/release.dart                           # full release
///   dart run tools/release.dart --build-only              # build only
///   dart run tools/release.dart --upload-only             # upload only
///   dart run tools/release.dart --channel beta            # beta channel
///   dart run tools/release.dart --config Debug            # debug config
///   dart run tools/release.dart --platform android        # android only
///   dart run tools/release.dart --platform windows        # windows only
///   dart run tools/release.dart --env .env.release.local  # custom env file
import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:crypto/crypto.dart';
import 'package:xml/xml.dart';

// ============================================================================
// ANSI colors
// ============================================================================
const _reset = '\x1B[0m';
const _cyan = '\x1B[36m';
const _yellow = '\x1B[33m';
const _green = '\x1B[32m';
const _red = '\x1B[31m';
const _gray = '\x1B[90m';
const _darkYellow = '\x1B[33;2m';

void info(String msg) => print('$_cyan$msg$_reset');
void warn(String msg) => print('$_yellow$msg$_reset');
void success(String msg) => print('$_green$msg$_reset');
void error(String msg) => print('$_red$msg$_reset');
void gray(String msg) => print('$_gray$msg$_reset');

// ============================================================================
// .env loader
// ============================================================================
Map<String, String> loadDotenv(String path) {
  final file = File(path);
  if (!file.existsSync()) throw Exception("Env file '$path' not found.");

  final env = <String, String>{};
  for (var line in file.readAsLinesSync()) {
    line = line.replaceAll(RegExp(r'^\uFEFF'), '').trim();
    if (line.isEmpty || line.startsWith('#') || line.startsWith(';')) continue;
    if (line.startsWith('export ')) line = line.substring(7);

    final idx = line.indexOf('=');
    if (idx < 1) continue;
    final key = line.substring(0, idx).trim();
    var val = line.substring(idx + 1).trim();

    if (!val.startsWith('"') && !val.startsWith("'")) {
      final hashIdx = val.indexOf('#');
      if (hashIdx >= 0) val = val.substring(0, hashIdx).trim();
    }
    if ((val.startsWith('"') && val.endsWith('"')) ||
        (val.startsWith("'") && val.endsWith("'"))) {
      val = val.substring(1, val.length - 1);
    }

    if (RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(key)) {
      env[key] = val;
    }
  }
  gray('Loaded env from $path');
  return env;
}

String envOrThrow(Map<String, String> env, String key) {
  final val = env[key] ?? Platform.environment[key];
  if (val == null || val.trim().isEmpty) {
    throw Exception("Env var '$key' is not set.");
  }
  return val;
}

String? envOptional(Map<String, String> env, String key) {
  return env[key] ?? Platform.environment[key];
}

// ============================================================================
// Shell runner
// ============================================================================
Future<void> run(
  String exe,
  List<String> args, {
  bool check = true,
  String? label,
}) async {
  if (label != null) warn(label);
  final proc = await Process.start(
    exe,
    args,
    mode: ProcessStartMode.inheritStdio,
    runInShell: true,
  );
  final code = await proc.exitCode;
  if (check && code != 0) {
    throw Exception('$exe ${args.join(' ')} failed with exit code $code');
  }
}

Future<ProcessResult> runCapture(String exe, List<String> args) async {
  final result = await Process.run(exe, args, runInShell: true);
  if (result.exitCode != 0) {
    throw Exception(
      '$exe failed (${result.exitCode}): ${result.stderr}'.trim(),
    );
  }
  return result;
}

// ============================================================================
// Version parser
// ============================================================================
({String version, int build}) parseVersion() {
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) throw Exception('pubspec.yaml not found.');
  final match = RegExp(
    r'^\s*version:\s*(\d+\.\d+\.\d+)(?:\+(\d+))?',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync());
  if (match == null) throw Exception('Cannot parse version from pubspec.yaml');
  return (
    version: match.group(1)!,
    build: int.tryParse(match.group(2) ?? '') ?? 0,
  );
}

// ============================================================================
// SHA256 file hash
// ============================================================================
String fileSha256(String path) {
  final bytes = File(path).readAsBytesSync();
  return sha256.convert(bytes).toString();
}

// ============================================================================
// AWS SigV4 signing
// ============================================================================
class S3Config {
  final String endpoint;
  final String host;
  final String region;
  final String bucket;
  final String publicBaseUrl;
  final String accessKey;
  final String secretKey;

  S3Config({
    required this.endpoint,
    required this.region,
    required this.bucket,
    required this.publicBaseUrl,
    required this.accessKey,
    required this.secretKey,
  }) : host = Uri.parse(endpoint).host;
}

List<int> _hmacSha256(List<int> key, String data) {
  return Hmac(sha256, key).convert(utf8.encode(data)).bytes;
}

String _hexEncode(List<int> bytes) {
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

String _encodePath(String path) {
  return path.split('/').map(Uri.encodeComponent).join('/');
}

const _emptySha256 =
    'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';

/// Response from an S3 request using dart:io HttpClient.
class S3Response {
  final int statusCode;
  final String body;
  final Map<String, String> headers;
  S3Response(this.statusCode, this.body, this.headers);
}

final _httpClient = HttpClient();

Future<S3Response> s3Request(
  S3Config cfg, {
  required String method,
  String key = '',
  Map<String, String> query = const {},
  Map<String, String> extraHeaders = const {},
  List<int> body = const [],
}) async {
  final now = DateTime.now().toUtc();
  final amzDate =
      '${now.year}${_pad(now.month)}${_pad(now.day)}T${_pad(now.hour)}${_pad(now.minute)}${_pad(now.second)}Z';
  final datestamp = '${now.year}${_pad(now.month)}${_pad(now.day)}';

  var canonicalUri = '/${cfg.bucket}';
  if (key.isNotEmpty) canonicalUri += '/${_encodePath(key)}';

  final sortedQuery =
      query.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
  final canonicalQuery = sortedQuery
      .map(
        (e) =>
            '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}',
      )
      .join('&');

  final payloadHash =
      body.isNotEmpty ? sha256.convert(body).toString() : _emptySha256;

  final headers = <String, String>{
    for (final e in extraHeaders.entries) e.key.toLowerCase(): e.value,
    'host': cfg.host,
    'x-amz-date': amzDate,
    'x-amz-content-sha256': payloadHash,
  };

  final sortedHeaderKeys = headers.keys.toList()..sort();
  final canonicalHeaders =
      '${sortedHeaderKeys.map((k) => '$k:${headers[k]!.trim()}').join('\n')}\n';
  final signedHeaders = sortedHeaderKeys.join(';');

  final canonicalRequest = [
    method,
    canonicalUri,
    canonicalQuery,
    canonicalHeaders,
    signedHeaders,
    payloadHash,
  ].join('\n');

  final canonicalRequestHash =
      sha256.convert(utf8.encode(canonicalRequest)).toString();

  const service = 's3';
  final scope = '$datestamp/${cfg.region}/$service/aws4_request';
  final stringToSign =
      'AWS4-HMAC-SHA256\n$amzDate\n$scope\n$canonicalRequestHash';

  final kDate = _hmacSha256(utf8.encode('AWS4${cfg.secretKey}'), datestamp);
  final kRegion = _hmacSha256(kDate, cfg.region);
  final kService = _hmacSha256(kRegion, service);
  final kSigning = _hmacSha256(kService, 'aws4_request');
  final signature = _hexEncode(_hmacSha256(kSigning, stringToSign));

  final auth =
      'AWS4-HMAC-SHA256 Credential=${cfg.accessKey}/$scope,SignedHeaders=$signedHeaders,Signature=$signature';

  var uriStr = '${cfg.endpoint}$canonicalUri';
  if (canonicalQuery.isNotEmpty) uriStr += '?$canonicalQuery';

  final uri = Uri.parse(uriStr);
  late HttpClientRequest request;
  switch (method) {
    case 'GET':
      request = await _httpClient.getUrl(uri);
    case 'PUT':
      request = await _httpClient.putUrl(uri);
    case 'DELETE':
      request = await _httpClient.deleteUrl(uri);
    case 'POST':
      request = await _httpClient.postUrl(uri);
    default:
      throw Exception('Unsupported method: $method');
  }

  for (final k in sortedHeaderKeys) {
    if (k != 'host') request.headers.set(k, headers[k]!);
  }
  request.headers.set('Authorization', auth);

  if (body.isNotEmpty) {
    request.contentLength = body.length;
    request.add(body);
  }

  final response = await request.close();
  final responseBody = await response.transform(utf8.decoder).join();
  final respHeaders = <String, String>{};
  response.headers.forEach((name, values) {
    respHeaders[name] = values.join(', ');
  });
  return S3Response(response.statusCode, responseBody, respHeaders);
}

String _pad(int n) => n.toString().padLeft(2, '0');

// ============================================================================
// S3 high-level helpers
// ============================================================================
void _checkS3Response(S3Response resp, String op, String key) {
  if (resp.statusCode ~/ 100 != 2 &&
      !(op == 'DELETE' && resp.statusCode == 404)) {
    throw Exception('S3 $op $key failed (${resp.statusCode}): ${resp.body}');
  }
}

/// 10 MB part size for multipart upload.
/// TEMP: 5 MiB — S3 multipart min part size is 5 MiB, and the proxy stalls on
/// bodies >~8 MiB (60s timeout), so 5 MiB is the only viable part size here.
const _multipartThreshold = 5 * 1024 * 1024;

Future<void> s3Put(
  S3Config cfg,
  String localPath,
  String key, {
  String? contentType,
  String? cacheControl,
}) async {
  final file = File(localPath);
  final fileSize = file.lengthSync();
  warn('Upload: $localPath -> ${cfg.endpoint}/${cfg.bucket}/$key');

  if (fileSize <= _multipartThreshold) {
    // Small file — single PUT
    final extra = <String, String>{};
    if (contentType != null) extra['content-type'] = contentType;
    if (cacheControl != null) extra['cache-control'] = cacheControl;
    final resp = await s3Request(
      cfg,
      method: 'PUT',
      key: key,
      extraHeaders: extra,
      body: file.readAsBytesSync(),
    );
    _checkS3Response(resp, 'PUT', key);
    return;
  }

  // Large file — S3 multipart upload
  // 1) Initiate
  final initExtra = <String, String>{};
  if (contentType != null) initExtra['content-type'] = contentType;
  if (cacheControl != null) initExtra['cache-control'] = cacheControl;
  final initResp = await s3Request(
    cfg,
    method: 'POST',
    key: key,
    query: {'uploads': ''},
    extraHeaders: initExtra,
  );
  _checkS3Response(initResp, 'InitiateMultipartUpload', key);
  final uploadId =
      XmlDocument.parse(
        initResp.body,
      ).findAllElements('UploadId').first.innerText;
  gray('  Multipart upload started: ${uploadId.substring(0, 8)}...');

  // 2) Upload parts in parallel (batches of 4)
  // TEMP: 1 — proxy resets when too many MiB are in flight at once.
  const maxConcurrent = 1;
  final totalParts =
      (fileSize + _multipartThreshold - 1) ~/ _multipartThreshold;
  final parts = List<Map<String, dynamic>>.filled(totalParts, const {});
  final bytes = file.readAsBytesSync();
  var completed = 0;

  for (var batch = 0; batch < totalParts; batch += maxConcurrent) {
    final batchEnd = (batch + maxConcurrent).clamp(0, totalParts);
    await Future.wait([
      for (var i = batch; i < batchEnd; i++)
        () async {
          final partNumber = i + 1;
          final offset = i * _multipartThreshold;
          final end = (offset + _multipartThreshold).clamp(0, fileSize);
          final chunk = bytes.sublist(offset, end);

          final partResp = await s3Request(
            cfg,
            method: 'PUT',
            key: key,
            query: {'partNumber': '$partNumber', 'uploadId': uploadId},
            body: chunk,
          );
          _checkS3Response(partResp, 'UploadPart', '$key#$partNumber');

          parts[i] = {
            'partNumber': partNumber,
            'etag': partResp.headers['etag'] ?? '',
          };

          completed++;
          gray(
            '  Part $partNumber/$totalParts: '
            '${(chunk.length / 1024 / 1024).toStringAsFixed(1)} MB '
            '(${completed * 100 ~/ totalParts}%)',
          );
        }(),
    ]);
  }

  // 3) Complete
  final completionXml = StringBuffer('<?xml version="1.0" encoding="UTF-8"?>')
    ..write('<CompleteMultipartUpload>');
  for (final p in parts) {
    completionXml
      ..write('<Part>')
      ..write('<PartNumber>${p['partNumber']}</PartNumber>')
      ..write('<ETag>${p['etag']}</ETag>')
      ..write('</Part>');
  }
  completionXml.write('</CompleteMultipartUpload>');

  final completeResp = await s3Request(
    cfg,
    method: 'POST',
    key: key,
    query: {'uploadId': uploadId},
    extraHeaders: {'content-type': 'application/xml'},
    body: utf8.encode(completionXml.toString()),
  );
  _checkS3Response(completeResp, 'CompleteMultipartUpload', key);
  success('  Upload complete: $key');
}

Future<List<String>> s3ListKeys(S3Config cfg, String prefix) async {
  final resp = await s3Request(
    cfg,
    method: 'GET',
    query: {'list-type': '2', 'prefix': prefix},
  );
  _checkS3Response(resp, 'LIST', prefix);
  final doc = XmlDocument.parse(resp.body);
  return doc.findAllElements('Key').map((e) => e.innerText).toList();
}

Future<void> s3Delete(S3Config cfg, String key) async {
  print('${_darkYellow}Delete: s3://${cfg.bucket}/$key$_reset');
  final resp = await s3Request(cfg, method: 'DELETE', key: key);
  _checkS3Response(resp, 'DELETE', key);
}

Future<void> s3CleanOld(S3Config cfg, String prefix, String keepKey) async {
  final keys = await s3ListKeys(cfg, prefix);
  for (final k in keys) {
    if (RegExp(r'\.(apk|msi|exe)$').hasMatch(k) && k != keepKey) {
      await s3Delete(cfg, k);
    }
  }
}

// ============================================================================
// Cloudflare helpers
// ============================================================================
Future<void> _postJson(
  Uri uri,
  Map<String, String> headers,
  String body,
) async {
  final request = await _httpClient.postUrl(uri);
  for (final e in headers.entries) {
    request.headers.set(e.key, e.value);
  }
  request.headers.contentType = ContentType.json;
  request.write(body);
  final resp = await request.close();
  await resp.drain<void>();
}

Future<void> cfPurge(String zoneId, String apiToken, List<String> urls) async {
  warn('Cloudflare purge: ${urls.join(', ')}');
  await _postJson(
    Uri.parse('https://api.cloudflare.com/client/v4/zones/$zoneId/purge_cache'),
    {'Authorization': 'Bearer $apiToken'},
    jsonEncode({'files': urls}),
  );
}

Future<void> cfPagesRebuild(String webhookUrl) async {
  warn('Triggering Cloudflare Pages rebuild...');
  await _postJson(Uri.parse(webhookUrl), {}, '{}');
}

// ============================================================================
// Inno Setup builder (replaces build_inno.ps1)
// ============================================================================
String? _findIscc() {
  final localAppData = Platform.environment['LOCALAPPDATA'] ?? '';
  final candidates = [
    r'C:\Program Files (x86)\Inno Setup 6\ISCC.exe',
    r'C:\Program Files\Inno Setup 6\ISCC.exe',
    if (localAppData.isNotEmpty)
      '$localAppData\\Programs\\Inno Setup 6\\ISCC.exe',
  ];
  for (final p in candidates) {
    if (File(p).existsSync()) return p;
  }
  // Try PATH
  try {
    final result = Process.runSync('where.exe', ['ISCC.exe'], runInShell: true);
    if (result.exitCode == 0) {
      return (result.stdout as String).trim().split('\n').first.trim();
    }
  } catch (_) {}
  return null;
}


Future<void> buildWindowsInno(String config, String version) async {
  final iscc = _findIscc();
  if (iscc == null) {
    throw Exception(
      'Inno Setup compiler (ISCC.exe) not found. Install Inno Setup 6.',
    );
  }
  gray('Inno Setup: $iscc');

  // Build Flutter
  warn('\nBuilding Flutter windows ($config)...');
  if (config.toLowerCase() == 'release') {
    await run('flutter', [
      'build',
      'windows',
      '--release',
      '--obfuscate',
      '--split-debug-info=build\\windows\\x64\\runner\\Release',
    ]);
  } else {
    await run('flutter', ['build', 'windows', '--debug']);
  }

  final buildDir = Directory('build\\windows\\x64\\runner\\$config');
  if (!buildDir.existsSync()) {
    throw Exception("Build output '${buildDir.path}' not found.");
  }

  // Verify service binary
  const servicePath =
      'plugins\\glitch_vpn_core\\libglitchcore\\build_output\\ffi\\windows\\glitch_vpn_core_service.exe';
  if (!File(servicePath).existsSync()) {
    throw Exception("Service binary '$servicePath' not found.");
  }


  // Compile installer
  warn('\nCompiling installer with Inno Setup...');
  final issPath = File('installer\\inno\\glitch_vpn.iss').absolute.path;
  final outputDir = Directory('build\\installers\\inno');
  if (!outputDir.existsSync()) outputDir.createSync(recursive: true);

  await run(iscc, [
    '/DMyAppVersion=$version',
    '/DSourceDir=${buildDir.absolute.path}',
    '/DServiceSource=${File(servicePath).absolute.path}',
    '/DOutputPath=${outputDir.absolute.path}',
    issPath,
  ]);

  final installer = File('${outputDir.path}\\glitch_vpn_setup.exe');
  if (!installer.existsSync()) {
    throw Exception('ISCC.exe produced no output.');
  }
  success('\nInstaller created: ${installer.path}');
}

// ============================================================================
// Manifest generator
// ============================================================================
String generateManifest({
  required String channel,
  required String version,
  required int buildNumber,
  required String publicBaseUrl,
  required String apkName,
  required String winName,
  required String apkSha,
  required String winSha,
  required int apkSize,
  required int winSize,
}) {
  final now = DateTime.now().toUtc();
  final generatedAt =
      '${now.year}-${_pad(now.month)}-${_pad(now.day)}T${_pad(now.hour)}:${_pad(now.minute)}:${_pad(now.second)}Z';
  final releaseDate = '${now.year}-${_pad(now.month)}-${_pad(now.day)}';

  final manifest = {
    'generated_at': generatedAt,
    'channels': ['stable', 'beta'],
    'platforms': {
      'windows': {
        channel: {
          'version': version,
          'build': buildNumber,
          'released_at': releaseDate,
          'files': [
            {
              'url': '$publicBaseUrl/windows/$winName',
              'filename': winName,
              'extension': 'exe',
              'sha256': winSha,
              'size': winSize,
            },
          ],
          'notes_md_url': '$publicBaseUrl/ReleaseNotes.md',
        },
      },
      'android': {
        channel: {
          'version': version,
          'build': buildNumber,
          'released_at': releaseDate,
          'files': [
            {
              'url': '$publicBaseUrl/android/$apkName',
              'filename': apkName,
              'extension': 'apk',
              'sha256': apkSha,
              'size': apkSize,
            },
          ],
          'notes_md_url': '$publicBaseUrl/ReleaseNotes.md',
        },
      },
    },
  };

  return jsonEncode(manifest);
}

// ============================================================================
// Main
// ============================================================================
Future<void> main(List<String> arguments) async {
  final parser =
      ArgParser()
        ..addFlag(
          'build-only',
          negatable: false,
          help: 'Build only, skip upload',
        )
        ..addFlag(
          'upload-only',
          negatable: false,
          help: 'Upload only, skip build',
        )
        ..addOption(
          'channel',
          defaultsTo: 'stable',
          allowed: ['stable', 'beta'],
        )
        ..addOption(
          'config',
          defaultsTo: 'Release',
          allowed: ['Release', 'Debug'],
        )
        ..addOption('env', defaultsTo: '.env.release')
        ..addOption(
          'platform',
          defaultsTo: 'all',
          allowed: ['all', 'android', 'windows'],
          help: 'Which platform to build',
        );

  final args = parser.parse(arguments);
  final buildOnly = args.flag('build-only');
  final uploadOnly = args.flag('upload-only');
  final channel = args['channel'] as String;
  final config = args['config'] as String;
  final platform = args['platform'] as String;
  final envFile = args['env'] as String;

  // --- Load env ---
  var env = <String, String>{};
  final envCandidates = [envFile, '.env.release', '.env'];
  for (final path in envCandidates) {
    if (File(path).existsSync()) {
      env = loadDotenv(path);
      break;
    }
  }
  if (env.isEmpty) warn('No .env file found. Using system environment.');


  // --- S3 config (not needed for build-only) ---
  S3Config? s3;
  String? cfZoneId, cfApiToken;
  String publicBaseUrl = '';

  if (!buildOnly) {
    final endpoint = envOrThrow(
      env,
      'S3_ENDPOINT',
    ).replaceAll(RegExp(r'/+$'), '');
    publicBaseUrl = envOrThrow(
      env,
      'S3_PUBLIC_BASE_URL',
    ).replaceAll(RegExp(r'/+$'), '');
    s3 = S3Config(
      endpoint: endpoint,
      region: envOrThrow(env, 'S3_REGION'),
      bucket: envOrThrow(env, 'S3_BUCKET'),
      publicBaseUrl: publicBaseUrl,
      accessKey: envOrThrow(env, 'AWS_ACCESS_KEY_ID'),
      secretKey: envOrThrow(env, 'AWS_SECRET_ACCESS_KEY'),
    );
    cfZoneId = envOptional(env, 'CF_ZONE_ID');
    cfApiToken = envOptional(env, 'CF_API_TOKEN');
  }

  // --- Parse version ---
  final ver = parseVersion();
  final version = ver.version;
  final buildNumber = ver.build;
  final apkName = 'GlitchVPN-$version.apk';
  final winName = 'GlitchVPN-$version.exe';
  final distDir = Directory('dist');
  final apkDst = '${distDir.path}/$apkName';
  final winDst = '${distDir.path}/$winName';

  info(
    'Version: $version  Build: $buildNumber  Channel: $channel  Config: $config',
  );

  // --- Build ---
  if (!uploadOnly) {
    // Verify flutter is available
    try {
      await runCapture('flutter', ['--version']);
    } catch (_) {
      throw Exception("'flutter' not found in PATH.");
    }

    if (platform == 'all' || platform == 'android') {
      warn('\n==> Building Android APK...');
      await run('flutter', [
        'build',
        'apk',
        '--release',
        '--obfuscate',
        '--split-debug-info=build/app/outputs/flutter-apk/Release',
      ]);

      // Find APK
      final apkCandidates = [
        'build/app/outputs/flutter-apk/app-release.apk',
        'build/app/outputs/apk/release/app-release.apk',
      ];
      String? apkSrc;
      for (final c in apkCandidates) {
        if (File(c).existsSync()) {
          apkSrc = c;
          break;
        }
      }
      if (apkSrc == null) throw Exception('Release APK not found.');
      if (!distDir.existsSync()) distDir.createSync();
      File(apkSrc).copySync(apkDst);
    }

    if (platform == 'all' || platform == 'windows') {
      warn('==> Building Windows installer...');
      await buildWindowsInno(config, version);
      final winSrc = 'build/installers/inno/glitch_vpn_setup.exe';
      if (!File(winSrc).existsSync()) {
        throw Exception('Windows installer not found at $winSrc');
      }
      if (!distDir.existsSync()) distDir.createSync();
      File(winSrc).copySync(winDst);
    }
  }

  // --- Verify artifacts ---
  if (!File(apkDst).existsSync()) {
    throw Exception('APK not found at $apkDst. Run build first.');
  }
  if (!File(winDst).existsSync()) {
    throw Exception('EXE not found at $winDst. Run build first.');
  }

  // --- Checksums ---
  final apkSha = fileSha256(apkDst);
  final winSha = fileSha256(winDst);
  final apkSize = File(apkDst).lengthSync();
  final winSize = File(winDst).lengthSync();
  gray('APK sha256: $apkSha\nEXE sha256: $winSha');

  if (buildOnly) {
    warn('\nBuild-only mode -- skipping upload.');
    success('Artifacts in ${distDir.path}:');
    print('  APK: $apkDst  (sha256: $apkSha)');
    print('  EXE: $winDst  (sha256: $winSha)');
    return;
  }

  // --- Manifest ---
  final manifestJson = generateManifest(
    channel: channel,
    version: version,
    buildNumber: buildNumber,
    publicBaseUrl: publicBaseUrl,
    apkName: apkName,
    winName: winName,
    apkSha: apkSha,
    winSha: winSha,
    apkSize: apkSize,
    winSize: winSize,
  );
  final manifestPath = '${distDir.path}/manifest.json';
  File(manifestPath).writeAsStringSync(manifestJson);
  success('manifest.json written to $manifestPath');

  // --- Upload ---
  await s3Put(
    s3!,
    apkDst,
    'android/$apkName',
    contentType: 'application/vnd.android.package-archive',
    cacheControl: 'public, max-age=31536000, immutable',
  );
  await s3Put(
    s3,
    winDst,
    'windows/$winName',
    contentType: 'application/octet-stream',
    cacheControl: 'public, max-age=31536000, immutable',
  );

  if (File('ReleaseNotes.md').existsSync()) {
    await s3Put(
      s3,
      'ReleaseNotes.md',
      'ReleaseNotes.md',
      contentType: 'text/markdown; charset=utf-8',
      cacheControl: 'public, max-age=300, stale-while-revalidate=86400',
    );
  } else {
    warn('ReleaseNotes.md not found; skipping upload.');
  }

  await s3Put(
    s3,
    manifestPath,
    'manifest.json',
    contentType: 'application/json; charset=utf-8',
    cacheControl: 'public, max-age=60, stale-while-revalidate=86400',
  );

  // --- Cleanup old binaries --- (TEMP: disabled for one-off re-upload)
  // await s3CleanOld(s3, 'windows/', 'windows/$winName');
  // await s3CleanOld(s3, 'android/', 'android/$apkName');

  // --- Cloudflare ---
  if (cfZoneId != null &&
      cfZoneId.isNotEmpty &&
      cfApiToken != null &&
      cfApiToken.isNotEmpty) {
    final urls = [
      '$publicBaseUrl/manifest.json',
      if (File('ReleaseNotes.md').existsSync())
        '$publicBaseUrl/ReleaseNotes.md',
    ];
    await cfPurge(cfZoneId, cfApiToken, urls);
  }

  // TEMP: disabled for one-off re-upload (no Cloudflare side-effects)
  // }

  // --- Done ---
  success('\nDone!');
  print('Windows:  $publicBaseUrl/windows/$winName');
  print('Android:  $publicBaseUrl/android/$apkName');
  print('Manifest: $publicBaseUrl/manifest.json');
  print('Notes:    $publicBaseUrl/ReleaseNotes.md');
}
