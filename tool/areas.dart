// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:glob/glob.dart';
import 'package:yaml/yaml.dart';

import 'areas_reach.dart';

const areasDirectory = 'docs/map/areas';
const agentFlowsPath = 'docs/qa/agent-flows.md';
const userChecklistsPath = 'docs/qa/user-checklists.md';

const _usage = '''
usage: dart run tool/areas.dart <base>..<head> [--json]
       dart run tool/areas.dart --files <path>... [--base <revision>] [--json]
       dart run tool/areas.dart --check [--json]''';

const _areaFileKeys = {'domain', 'areas'};
const _areaKeys = {
  'id',
  'what',
  'paths',
  'tests',
  'checks',
  'checklists',
  'risk',
};

/// The one value `risk` takes; an area that leaves `risk` out is ordinary.
const _highRisk = 'high';

/// The part of an id after `<domain>/`: lower case words joined by hyphens.
final _areaName = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

/// A check: a whole flow, `AF-06`, or one section of it, `AF-06/server`.
final _check = RegExp(r'^AF-\d{2,}(/[a-z0-9]+(-[a-z0-9]+)*)?$');

final _checklist = RegExp(r'^UC-\d{2,}$');

final _heading = RegExp(r'^#{1,6}\s+(\S+)');

const _json = JsonEncoder.withIndent('  ');

Future<void> main(List<String> arguments) async {
  exitCode = await runAreas(
    arguments,
    root: Directory.current.path,
    git: runGit,
    output: stdout,
    errorOutput: stderr,
  );
}

/// Answers the paths git prints for [arguments], run in [root]. The
/// arguments carry `-z`, so no path comes back quoted or cut at a newline.
typedef GitPaths =
    Future<List<String>> Function(String root, List<String> arguments);

/// Answers the text of [path] as [revision] has it, or null where [revision]
/// has no such file.
typedef FileAtRevision =
    Future<String?> Function(String root, String revision, String path);

/// Git refusing a question: a revision it does not know, or no repository.
class GitRefusal implements Exception {
  GitRefusal(this.message);

  final String message;

  @override
  String toString() => message;
}

Future<ProcessResult> _runGit(String root, List<String> arguments) async {
  try {
    return await Process.run(
      'git',
      arguments,
      workingDirectory: root,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
  } on ProcessException catch (error) {
    throw GitRefusal('git did not start: ${error.message}');
  }
}

Future<List<String>> runGit(String root, List<String> arguments) async {
  final answer = await _runGit(root, arguments);
  if (answer.exitCode != 0) {
    throw GitRefusal(
      'git ${arguments.join(' ')}: ${(answer.stderr as String).trim()}',
    );
  }
  return [
    for (final path in (answer.stdout as String).split('\x00'))
      if (path.isNotEmpty) path,
  ];
}

Future<String?> runGitShow(String root, String revision, String path) async {
  final revisionKnown = await _runGit(root, [
    'rev-parse',
    '--verify',
    '--quiet',
    '$revision^{commit}',
  ]);
  if (revisionKnown.exitCode != 0) {
    throw GitRefusal("fatal: bad revision '$revision'");
  }
  final answer = await _runGit(root, ['show', '$revision:$path']);
  return answer.exitCode == 0 ? answer.stdout as String : null;
}

/// Exits 0 with an answer, or a check that passed. Exits 1 when:
///   - the check fails;
///   - for a range or --files, the area files stray from the format;
///   - a range changes no files, or --files names none;
///   - git refuses the question, or does not start;
///   - there is no docs/map/areas here.
/// Exits 2 when called wrong, printing the usage.
Future<int> runAreas(
  List<String> arguments, {
  required String root,
  required GitPaths git,
  FileAtRevision fileAt = runGitShow,
  required StringSink output,
  required StringSink errorOutput,
}) async {
  final request = _Request.parse(arguments);
  if (request == null) {
    errorOutput.writeln(_usage);
    return 2;
  }
  if (!Directory('$root/$areasDirectory').existsSync()) {
    errorOutput.writeln('No $areasDirectory (run from the repository root)');
    return 1;
  }
  final areaMap = readAreaMap(root);
  final agentFlows = _textOf('$root/$agentFlowsPath');

  try {
    if (request.isCheck) {
      final trackedFiles = await git(root, ['ls-files', '-z']);
      final problems = checkAreaMap(
        areaMap,
        trackedFiles: trackedFiles,
        agentFlows: agentFlows,
        userChecklists: _textOf('$root/$userChecklistsPath'),
      );
      if (request.isJson) {
        output.writeln(_json.convert({'problems': problems}));
      } else if (problems.isEmpty) {
        output.writeln(
          'Areas check passed: ${areaMap.areas.length} areas hold all '
          '${trackedFiles.length} tracked files.',
        );
      } else {
        problems.forEach(errorOutput.writeln);
        errorOutput.writeln(
          'Areas check failed: ${problems.length} problems. The format is in '
          '$areasDirectory/README.md.',
        );
      }
      return problems.isEmpty ? 0 : 1;
    }

    if (areaMap.problems.isNotEmpty) {
      areaMap.problems.forEach(errorOutput.writeln);
      errorOutput.writeln(
        'Fix the area files first; the format is in $areasDirectory/README.md.',
      );
      return 1;
    }
    final range = request.range;
    // A rename is the file leaving one path and arriving at another, and the
    // area it left is touched too: without --no-renames, git names only the
    // path it arrived at.
    final files =
        range == null
            ? request.files
            : await git(root, [
              'diff',
              '--name-only',
              '--no-renames',
              '-z',
              range,
              '--',
            ]);
    // Nothing to answer is more often a command line the shell rewrote than a
    // change that touched nothing, and "none" under every heading would read
    // as a change that needs no tests.
    if (files.isEmpty) {
      errorOutput.writeln(
        range == null ? '--files names no files.' : '$range changes no files.',
      );
      return 1;
    }
    final touched = Touched.by(
      files,
      areaMap.areas,
      flowHeadings: headingIds(agentFlows),
      derivedTests: await _testsReaching(
        root,
        files,
        fileAt,
        range: range,
        base: request.base,
      ),
    );
    output.writeln(
      request.isJson ? _json.convert(touched.toJson()) : touched.toText(),
    );
    return 0;
  } on GitRefusal catch (refusal) {
    errorOutput.writeln(refusal);
    return 1;
  }
}

/// The test files that reach a changed Dart file through imports, and, for a
/// changed `.i18n.json`, those that reach a file reading a key whose value
/// changed. A range compares each translation file at its two ends; named
/// files compare the file on disk with [base].
Future<List<String>> _testsReaching(
  String root,
  List<String> files,
  FileAtRevision fileAt, {
  required String? range,
  required String base,
}) async {
  final translations = [
    for (final file in files)
      if (file.startsWith('lib/i18n/') && file.endsWith('.i18n.json')) file,
  ];
  if (translations.isEmpty && !files.any((file) => file.endsWith('.dart'))) {
    return const [];
  }
  final sources = DartSources.read(root);
  final reaching = {
    for (final file in files)
      if (file.endsWith('.dart')) file,
  };
  if (translations.isNotEmpty) {
    final ends = range?.split(RegExp(r'\.{2,3}'));
    final from = ends == null ? base : ends.first;
    final to = ends == null || ends.last.isEmpty ? 'HEAD' : ends.last;
    final keys = <String>{};
    for (final file in translations) {
      final before = await fileAt(root, from.isEmpty ? 'HEAD' : from, file);
      final after =
          ends == null ? _textOf('$root/$file') : await fileAt(root, to, file);
      keys.addAll(changedKeys(before, after));
    }
    reaching.addAll(sources.filesReading(keys));
  }
  return sources.testsReaching(reaching);
}

String _textOf(String path) {
  final file = File(path);
  return file.existsSync() ? file.readAsStringSync() : '';
}

/// What the command line asks: a range of commits, named files, or the check.
class _Request {
  _Request({
    required this.isCheck,
    required this.range,
    required this.files,
    required this.isJson,
    required this.base,
  });

  static _Request? parse(List<String> arguments) {
    var isCheck = false;
    var isJson = false;
    String? range;
    List<String>? files;
    var base = 'HEAD';
    var isTakingBase = false;
    // --files takes every word after it up to the next option.
    var isTakingFiles = false;
    for (final argument in arguments) {
      if (isTakingBase) {
        base = argument;
        isTakingBase = false;
        continue;
      }
      if (isTakingFiles && !argument.startsWith('-')) {
        final file = argument.replaceAll(r'\', '/');
        files!.add(file.startsWith('./') ? file.substring(2) : file);
        continue;
      }
      isTakingFiles = false;
      if (argument == '--json') {
        isJson = true;
      } else if (argument == '--files' && files == null) {
        files = [];
        isTakingFiles = true;
      } else if (argument == '--base' && files != null) {
        isTakingBase = true;
      } else if (argument == '--check') {
        isCheck = true;
      } else if (range == null &&
          !argument.startsWith('-') &&
          argument.contains('..')) {
        range = argument;
      } else {
        return null;
      }
    }
    if (isTakingBase) return null;
    final askedFor = [isCheck, range != null, files != null];
    if (askedFor.where((asked) => asked).length != 1) return null;
    return _Request(
      isCheck: isCheck,
      range: range,
      files: files ?? const [],
      isJson: isJson,
      base: base,
    );
  }

  final bool isCheck;
  final String? range;
  final List<String> files;
  final bool isJson;

  /// The revision a changed translation file is compared with, for `--files`.
  final String base;
}

/// One area of a domain, as its file under docs/map/areas writes it.
class Area {
  Area({
    required this.id,
    required this.what,
    required this.globs,
    required this.tests,
    required this.checks,
    required this.checklists,
    required this.source,
    this.isHighRisk = false,
  });

  final String id;
  final String what;

  /// The area's files, as globs from the repository's root.
  final List<Glob> globs;

  /// Commands, each run from the repository's root as written.
  final List<String> tests;

  /// Sections of the agent flows, as `AF-NN/<section>`.
  final List<String> checks;

  /// Items of the user checklists, as `UC-NN`.
  final List<String> checklists;

  /// The area file it is written in, from the repository's root.
  final String source;

  /// Whether a mistake here is quiet and costly: `risk: high` in its file.
  final bool isHighRisk;

  bool holds(String file) => globs.any((glob) => glob.matches(file));
}

/// Every area the files under docs/map/areas write, and each way those files
/// stray from the format.
class AreaMap {
  AreaMap(this.sources, this.areas, this.problems);

  /// The area files read, from the repository's root.
  final List<String> sources;
  final List<Area> areas;
  final List<String> problems;
}

AreaMap readAreaMap(String root) {
  final areaFiles =
      Directory('$root/$areasDirectory')
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.yaml'))
          .toList()
        ..sort(
          (first, second) => first.uri.pathSegments.last.compareTo(
            second.uri.pathSegments.last,
          ),
        );
  final areas = <Area>[];
  final problems = <String>[];
  for (final file in areaFiles) {
    _readAreaFile(file, areas, problems);
  }

  final firstSourceOf = <String, String>{};
  for (final area in areas) {
    final firstSource = firstSourceOf[area.id];
    if (firstSource == null) {
      firstSourceOf[area.id] = area.source;
    } else {
      problems.add('${area.source}: ${area.id}: id already in $firstSource');
    }
  }
  return AreaMap(
    [
      for (final file in areaFiles)
        '$areasDirectory/${file.uri.pathSegments.last}',
    ],
    areas,
    problems,
  );
}

void _readAreaFile(File file, List<Area> areas, List<String> problems) {
  final name = file.uri.pathSegments.last;
  final source = '$areasDirectory/$name';
  final domain = name.substring(0, name.length - '.yaml'.length);

  final Object? document;
  try {
    document = loadYaml(file.readAsStringSync());
  } on YamlException catch (error) {
    final line =
        error.span == null ? '' : ' at line ${error.span!.start.line + 1}';
    problems.add('$source: not YAML$line: ${error.message}');
    return;
  }
  if (document is! YamlMap) {
    problems.add('$source: not a map of domain and areas');
    return;
  }
  for (final Object? key in document.keys) {
    if (!_areaFileKeys.contains(key)) {
      problems.add('$source: unknown key "$key"');
    }
  }
  final Object? domainWritten = document['domain'];
  if (domainWritten != domain) {
    problems.add('$source: domain is "$domainWritten", not "$domain"');
  }
  final Object? entries = document['areas'];
  if (entries is! YamlList) {
    problems.add('$source: areas is not a list');
    return;
  }

  for (final (index, Object? entry) in entries.indexed) {
    if (entry is! YamlMap) {
      problems.add('$source: area ${index + 1} is not a map');
      continue;
    }
    final Object? id = entry['id'];
    if (id is! String) {
      problems.add('$source: area ${index + 1} has no id');
      continue;
    }
    final where = '$source: $id';
    for (final Object? key in entry.keys) {
      if (!_areaKeys.contains(key)) problems.add('$where: unknown key "$key"');
    }
    if (!id.startsWith('$domain/') ||
        !_areaName.hasMatch(id.substring(domain.length + 1))) {
      problems.add('$where: id is not $domain/<name>, lower case with hyphens');
    }
    final Object? what = entry['what'];
    if (what is! String || what.trim().isEmpty || what.trim().contains('\n')) {
      problems.add('$where: what is not one line');
    }

    final Object? pathsWritten = entry['paths'];
    if (pathsWritten == null ||
        pathsWritten is YamlList && pathsWritten.isEmpty) {
      problems.add('$where: no paths');
    }
    final globs = <Glob>[];
    for (final pattern in _stringsOf(entry, 'paths', where, problems)) {
      try {
        globs.add(Glob(pattern, caseSensitive: true));
      } on FormatException catch (error) {
        problems.add('$where: path $pattern is not a glob: ${error.message}');
      }
    }
    final tests = _stringsOf(entry, 'tests', where, problems);
    final checks = <String>[];
    for (final check in _stringsOf(entry, 'checks', where, problems)) {
      if (_check.hasMatch(check)) {
        checks.add(check);
      } else {
        problems.add('$where: check "$check" is not AF-NN or AF-NN/<section>');
      }
    }
    final checklists = <String>[];
    for (final item in _stringsOf(entry, 'checklists', where, problems)) {
      if (_checklist.hasMatch(item)) {
        checklists.add(item);
      } else {
        problems.add('$where: checklist "$item" is not UC-NN');
      }
    }

    final Object? risk = entry['risk'];
    if (risk != null && risk != _highRisk) {
      problems.add('$where: risk is "$risk", not "$_highRisk" or left out');
    }

    areas.add(
      Area(
        id: id,
        what: what is String ? what.trim() : '',
        globs: globs,
        tests: tests,
        checks: checks,
        checklists: checklists,
        source: source,
        isHighRisk: risk == _highRisk,
      ),
    );
  }
}

List<String> _stringsOf(
  YamlMap area,
  String key,
  String where,
  List<String> problems,
) {
  final Object? value = area[key];
  if (value == null) return const [];
  if (value is YamlList && value.every((item) => item is String)) {
    return value.cast<String>().toList();
  }
  problems.add('$where: $key is not a list of strings');
  return const [];
}

/// What `--check` finds wrong: each tracked file in no area, each way the
/// area files stray from the format, and each name in them that points at
/// nothing. It reads the tree as CI would: a file exists when git tracks it,
/// and an area file, the flows or the checklists git does not track are not
/// read at all.
List<String> checkAreaMap(
  AreaMap areaMap, {
  required List<String> trackedFiles,
  required String agentFlows,
  required String userChecklists,
}) {
  final trackedPaths = {
    for (final file in trackedFiles) ...[file, ..._foldersOf(file)],
  };
  final areas = [
    for (final area in areaMap.areas)
      if (trackedPaths.contains(area.source)) area,
  ];
  final problems = [
    for (final file in trackedFiles)
      if (!areas.any((area) => area.holds(file))) '$file: in no area',
    for (final source in [
      ...areaMap.sources,
      agentFlowsPath,
      userChecklistsPath,
    ])
      if (!trackedPaths.contains(source))
        '$source: not tracked by git, so CI does not read it',
    ...areaMap.problems,
  ];
  final flowHeadings =
      trackedPaths.contains(agentFlowsPath)
          ? headingIds(agentFlows).toSet()
          : const <String>{};
  final checklistItems =
      trackedPaths.contains(userChecklistsPath)
          ? headingIds(userChecklists).toSet()
          : const <String>{};

  for (final area in areas) {
    final where = '${area.source}: ${area.id}';
    for (final glob in area.globs) {
      if (!trackedFiles.any(glob.matches)) {
        problems.add('$where: path ${glob.pattern} matches no tracked file');
      }
    }
    for (final command in area.tests) {
      for (final path in pathsNamedBy(command)) {
        if (!trackedPaths.contains(path)) {
          problems.add('$where: $path does not exist, in "$command"');
        }
      }
    }
    for (final check in area.checks) {
      if (!flowHeadings.contains(check)) {
        // A flow is a heading of its own, and its sections sit under it.
        final heading = check.contains('/') ? '### $check' : '## $check';
        problems.add('$where: no heading "$heading" in $agentFlowsPath');
      }
    }
    for (final checklist in area.checklists) {
      if (!checklistItems.contains(checklist)) {
        problems.add(
          '$where: no heading "### $checklist" in $userChecklistsPath',
        );
      }
    }
  }
  return problems;
}

/// Every folder [file] sits in, from the outermost: `a`, `a/b` for `a/b/c`.
Iterable<String> _foldersOf(String file) sync* {
  for (var slash = file.indexOf('/'); slash != -1;) {
    yield file.substring(0, slash);
    slash = file.indexOf('/', slash + 1);
  }
}

/// The first word of each heading in [markdown], outside its code blocks:
/// `AF-06/server` of `### AF-06/server The Server screen`, `UC-02` of
/// `### UC-02 A finger on the phone`. In the order the document has them.
List<String> headingIds(String markdown) {
  final ids = <String>[];
  var isInCodeBlock = false;
  for (final line in LineSplitter.split(markdown)) {
    if (line.trimLeft().startsWith('```')) {
      isInCodeBlock = !isInCodeBlock;
      continue;
    }
    final heading = isInCodeBlock ? null : _heading.firstMatch(line);
    if (heading != null) ids.add(heading.group(1)!);
  }
  return ids;
}

/// The repository paths a `tests` command names, each once, as they are
/// reached from the root: every word that names a file or a folder, and the
/// folder a `cd` moves into, with what follows it read from there.
List<String> pathsNamedBy(String command) {
  final paths = <String>{};
  final outerFolders = <String>[];
  var folder = '';
  var isAtCommandStart = true;
  var nextWord = _NextWord.any;
  for (final word in _shellWords(command)) {
    if (word.isOperator) {
      if (word.text == '(') outerFolders.add(folder);
      if (word.text == ')') {
        folder = outerFolders.isEmpty ? '' : outerFolders.removeLast();
      }
      isAtCommandStart = word.text != ')';
      nextWord = _NextWord.any;
      continue;
    }
    final text = word.text;
    final role = nextWord;
    nextWord = _NextWord.any;
    switch (role) {
      case _NextWord.folderToEnter:
        folder = _pathFrom(folder, text);
        paths.add(folder);
        continue;
      case _NextWord.path:
        paths.add(_pathFrom(folder, text));
        continue;
      case _NextWord.output:
        continue;
      case _NextWord.any:
        break;
    }
    if (isAtCommandStart && text == 'cd') {
      nextWord = _NextWord.folderToEnter;
    } else if (_pathOptions.contains(text)) {
      nextWord = _NextWord.path;
    } else if (_outputOptions.contains(text)) {
      nextWord = _NextWord.output;
    } else if (_namesPath(text)) {
      paths.add(_pathFrom(folder, text));
    }
    isAtCommandStart = false;
  }
  // The root is there in every repository.
  return (paths..remove('')).toList();
}

/// What the next word of a command is, given the word before it.
enum _NextWord {
  /// The folder `cd` moves into.
  folderToEnter,

  /// A file or folder an option such as `-File` reads.
  path,

  /// A file an option such as `-o` writes, which need not exist yet.
  output,

  /// Whatever the word itself says it is.
  any,
}

/// Options whose next word is a folder or a file the command reads.
const _pathOptions = {'-File'};

/// Options whose next word is a file the command writes.
const _outputOptions = {'-o', '--output'};

/// The endings of a file a command runs or reads, so that one named without
/// a folder, as `python cardshot.py` after a `cd`, is a path too.
const _fileEndings = ['.dart', '.sh', '.ps1', '.py', '.yaml', '.yml', '.json'];

/// Words that cannot be a path in the repository: one with a space is a
/// quoted name, as `--plain-name` takes; a colon is a URL, an image's tag or
/// a `package:` URI; `=` sets a variable or an option; `$` reads a variable.
final _notAPath = RegExp(r'[\s:=$]');

/// Whether [word] names a file or a folder, rather than a flag, a name, a
/// value or a subcommand.
bool _namesPath(String word) {
  if (word.startsWith('-') || _notAPath.hasMatch(word)) return false;
  return word.contains('/') ||
      word.contains(r'\') ||
      word == '.' ||
      _fileEndings.any(word.endsWith);
}

String _pathFrom(String folder, String word) =>
    _joined(folder, word.replaceAll(r'\', '/'));

/// [path] read from [folder], with `.` and `..` resolved and no trailing
/// slash.
String _joined(String folder, String path) {
  final segments = <String>[];
  for (final segment in [...folder.split('/'), ...path.split('/')]) {
    if (segment.isEmpty || segment == '.') continue;
    if (segment == '..' && segments.isNotEmpty && segments.last != '..') {
      segments.removeLast();
    } else {
      segments.add(segment);
    }
  }
  return segments.join('/');
}

/// A word of a shell command with its quotes taken off, or an operator: one
/// that ends a command (`&&`, `||`, `;`, `|`, `&`) or opens or closes a
/// subshell.
typedef _ShellWord = ({String text, bool isOperator});

List<_ShellWord> _shellWords(String command) {
  final words = <_ShellWord>[];
  final word = StringBuffer();
  var hasWord = false;
  String? openQuote;
  void endWord() {
    if (hasWord) words.add((text: word.toString(), isOperator: false));
    word.clear();
    hasWord = false;
  }

  for (var index = 0; index < command.length; index++) {
    final character = command[index];
    if (openQuote != null) {
      if (character == openQuote) {
        openQuote = null;
      } else {
        word.write(character);
      }
    } else if (character == "'" || character == '"') {
      openQuote = character;
      hasWord = true;
    } else if (character == ' ' || character == '\t') {
      endWord();
    } else if ('()&|;'.contains(character)) {
      endWord();
      final isDoubled =
          (character == '&' || character == '|') &&
          index + 1 < command.length &&
          command[index + 1] == character;
      words.add((
        text: isDoubled ? '$character$character' : character,
        isOperator: true,
      ));
      if (isDoubled) index++;
    } else {
      word.write(character);
      hasWord = true;
    }
  }
  endWord();
  return words;
}

/// What a change touched: the areas that hold its files, and what those
/// areas say to run and to walk.
class Touched {
  Touched._({
    required this.files,
    required this.areas,
    required this.highRiskAreas,
    required this.filesInNoArea,
    required this.tests,
    required this.checks,
    required this.checklists,
  });

  /// What [files] touch among [areas]. The checks of one flow come in the
  /// order of [flowHeadings], the agent flows' headings.
  factory Touched.by(
    List<String> files,
    List<Area> areas, {
    List<String> flowHeadings = const [],
    List<String> derivedTests = const [],
  }) {
    final sortedFiles = {...files}.toList()..sort();
    final touchedAreas = [
      for (final area in areas)
        if (sortedFiles.any(area.holds)) area,
    ]..sort((first, second) => first.id.compareTo(second.id));

    final named = {for (final area in touchedAreas) ...area.checks};
    // A whole flow walks every section of it, so a section another area
    // names is already in it.
    final checks = [
      for (final check in named)
        if (!check.contains('/') || !named.contains(_flowOf(check))) check,
    ];
    final firstSeen = {
      for (final (index, check) in checks.indexed) check: index,
    };
    final placeInFlows = {
      for (final (index, heading) in flowHeadings.indexed) heading: index,
    };
    int place(String check) => placeInFlows[check] ?? flowHeadings.length;
    checks.sort((first, second) {
      final byFlow = _flowOf(first).compareTo(_flowOf(second));
      if (byFlow != 0) return byFlow;
      final byPlace = place(first).compareTo(place(second));
      if (byPlace != 0) return byPlace;
      return firstSeen[first]!.compareTo(firstSeen[second]!);
    });

    return Touched._(
      files: sortedFiles,
      areas: touchedAreas,
      highRiskAreas: [
        for (final area in touchedAreas)
          if (area.isHighRisk) area,
      ],
      filesInNoArea: [
        for (final file in sortedFiles)
          if (!areas.any((area) => area.holds(file))) file,
      ],
      tests: [
        ...{for (final area in touchedAreas) ...area.tests},
        ..._commandsFor(derivedTests, touchedAreas),
      ],
      checks: checks,
      checklists:
          {for (final area in touchedAreas) ...area.checklists}.toList()
            ..sort(),
    );
  }

  /// The files asked about, each once, sorted.
  final List<String> files;

  /// The areas holding any of [files], by id.
  final List<Area> areas;

  /// The areas among [areas] marked `risk: high`, by id.
  final List<Area> highRiskAreas;

  final List<String> filesInNoArea;

  /// The areas' test commands, each once, in the order the areas name them.
  final List<String> tests;

  /// The flows and sections to walk, as the area files write them, by flow
  /// and in each flow's order: `AF-03`, `AF-06/server`, `AF-06/files`. A
  /// whole flow stands in for any section of it.
  final List<String> checks;

  final List<String> checklists;

  String toText() {
    final text = StringBuffer();
    void section(String title, Iterable<String> lines) {
      if (text.isNotEmpty) text.writeln();
      text.writeln(title);
      if (lines.isEmpty) text.writeln('  none');
      for (final line in lines) {
        text.writeln('  $line');
      }
    }

    final idWidth = areas.fold(
      0,
      (width, area) => math.max(width, area.id.length),
    );
    section('Areas', [
      for (final area in areas) '${area.id.padRight(idWidth)}  ${area.what}',
    ]);
    if (highRiskAreas.isEmpty) {
      if (text.isNotEmpty) text.writeln();
      text.writeln('High risk: none');
    } else {
      section('High risk', [for (final area in highRiskAreas) area.id]);
    }
    if (filesInNoArea.isNotEmpty) section('In no area', filesInNoArea);
    section('Tests', tests);
    final sectionsByFlow = <String, List<String>>{};
    for (final check in checks) {
      final sections = sectionsByFlow.putIfAbsent(_flowOf(check), () => []);
      if (check.contains('/')) sections.add(check.split('/').last);
    }
    section('Checks', [
      for (final MapEntry(key: flow, value: sections) in sectionsByFlow.entries)
        '$flow: ${sections.isEmpty ? 'all sections' : sections.join(', ')}',
    ]);
    section('Checklists', checklists);
    return text.toString().trimRight();
  }

  Map<String, Object> toJson() => {
    'files': files,
    'areas': [
      for (final area in areas) {'id': area.id, 'what': area.what},
    ],
    'highRisk': [for (final area in highRiskAreas) area.id],
    'filesInNoArea': filesInNoArea,
    'tests': tests,
    'checks': checks,
    'checklists': checklists,
  };
}

/// `flutter test` commands for the test files in [derived] that no command of
/// [areas] already runs, one per folder so that a line stays pasteable.
List<String> _commandsFor(List<String> derived, List<Area> areas) {
  final named = {
    for (final area in areas)
      for (final test in area.tests) ...pathsNamedBy(test),
  };
  final byFolder = <String, List<String>>{};
  for (final file in derived) {
    final isRun = named.any(
      (path) => file == path || file.startsWith('$path/'),
    );
    if (isRun) continue;
    byFolder
        .putIfAbsent(file.substring(0, file.lastIndexOf('/')), () => [])
        .add(file);
  }
  return [
    for (final folder in byFolder.keys.toList()..sort())
      'flutter test ${byFolder[folder]!.join(' ')}',
  ];
}

/// The flow a check belongs to: `AF-06` of `AF-06/server`.
String _flowOf(String check) {
  final slash = check.indexOf('/');
  return slash == -1 ? check : check.substring(0, slash);
}
