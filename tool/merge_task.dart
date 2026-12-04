// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

const _usage = '''
usage: dart run tool/merge_task.dart <branch> [--worktrees <folder>] [--card B-NNNN]
                                     [--goldens] [--keep] [--dry-run [--no-tests]]''';

const _targetBranch = 'oss';

/// Under git's common directory, which every worktree of the repository shares,
/// so a merge started from any worktree sees the one lock.
const _lockName = 'merge-task.lock';
const _summaryLineLimit = 10;
const _failureTailLines = 4;
const _tailLineWidth = 140;

const _goldenFolder = 'test/golden';

final _cardId = RegExp(r'^B-\d{4}$');
final _doneHash = RegExp(r' — [0-9a-f]{7,40}(, [0-9a-f]{7,40})*$');

const _pubGet = ['flutter', 'pub', 'get'];
const _analyze = ['flutter', 'analyze'];
const _areasCheck = ['dart', 'run', 'tool/areas.dart', '--check'];
const _buildRunner = [
  'dart',
  'run',
  'build_runner',
  'build',
  '--delete-conflicting-outputs',
];
const _slang = ['dart', 'run', 'slang'];
const _designIndex = ['python', '-I', 'tool/design/design_index.py'];

Future<void> main(List<String> arguments) async {
  exitCode = await runMergeTask(
    arguments,
    root: Directory.current.path,
    output: stdout,
    errorOutput: stderr,
  );
}

/// What a command printed and how it ended.
class CommandResult {
  const CommandResult(this.exitCode, this.output, {String? standardOutput})
    : standardOutput = standardOutput ?? output;

  final int exitCode;

  /// Standard output and error together, for showing why a step failed.
  final String output;

  /// Standard output alone, for reading an answer out of: git warns about
  /// line endings on standard error, and such a line is no part of the answer.
  final String standardOutput;
}

/// Every check, generator and git call of the merge goes through one of
/// these, so a test replaces the slow ones.
typedef RunCommand =
    Future<CommandResult> Function(String directory, List<String> command);

Future<CommandResult> runProcess(String directory, List<String> command) async {
  // flutter and dart are batch files on Windows; git is not.
  final needsShell = Platform.isWindows && command.first != 'git';
  try {
    final answer = await Process.run(
      command.first,
      command.sublist(1),
      workingDirectory: directory,
      runInShell: needsShell,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    return CommandResult(
      answer.exitCode,
      '${answer.stdout}${answer.stderr}',
      standardOutput: '${answer.stdout}',
    );
  } on ProcessException catch (error) {
    return CommandResult(
      127,
      '${command.first} did not start: ${error.message}',
    );
  }
}

/// Rebases the branch named in [arguments] onto `oss` in a check worktree,
/// checks it, and fast-forwards `oss` only when every step exited 0. Prints
/// a short summary and writes the full log to a file it names.
///
/// Exits 0 when merged (with `--dry-run`, when every check passed), 1 when a
/// step failed, 2 when called wrong. `--no-tests` is for a dry run only: it
/// skips the test step, which the real merge runs once.
Future<int> runMergeTask(
  List<String> arguments, {
  required String root,
  RunCommand run = runProcess,
  required StringSink output,
  required StringSink errorOutput,
}) async {
  final request = _Request.parse(arguments);
  if (request == null) {
    errorOutput.writeln(_usage);
    return 2;
  }
  final merge = _Merge(request, root: root, run: run);
  final summary = await merge.execute();
  output.writeln(summary.take(_summaryLineLimit).join('\n'));
  return merge.succeeded ? 0 : 1;
}

class _Request {
  _Request({
    required this.branch,
    required this.worktrees,
    required this.card,
    required this.goldens,
    required this.keep,
    required this.dryRun,
    required this.noTests,
  });

  final String branch;
  final String? worktrees;
  final String? card;
  final bool goldens;
  final bool keep;
  final bool dryRun;
  final bool noTests;

  static _Request? parse(List<String> arguments) {
    String? branch;
    String? worktrees;
    String? card;
    var goldens = false;
    var keep = false;
    var dryRun = false;
    var noTests = false;
    for (var index = 0; index < arguments.length; index++) {
      final argument = arguments[index];
      switch (argument) {
        case '--goldens':
          goldens = true;
        case '--keep':
          keep = true;
        case '--dry-run':
          dryRun = true;
        case '--no-tests':
          noTests = true;
        case '--worktrees' || '--card':
          if (index + 1 >= arguments.length) return null;
          final value = arguments[++index];
          if (argument == '--card') {
            card = value;
          } else {
            worktrees = value;
          }
        default:
          if (argument.startsWith('-') || branch != null) return null;
          branch = argument;
      }
    }
    if (branch == null ||
        (noTests && !dryRun) ||
        (card != null && !_cardId.hasMatch(card))) {
      return null;
    }
    return _Request(
      branch: branch,
      worktrees: worktrees,
      card: card,
      goldens: goldens,
      keep: keep,
      dryRun: dryRun,
      noTests: noTests,
    );
  }
}

/// A step that did not pass: its name and the lines worth reading.
class _StepFailure implements Exception {
  _StepFailure(this.step, this.detail);

  final String step;
  final List<String> detail;
}

class _Merge {
  _Merge(this.request, {required this.root, required this.run});

  final _Request request;
  final String root;
  final RunCommand run;

  bool succeeded = false;

  late final String _worktreesDirectory =
      request.worktrees ?? '${Directory(root).parent.path}/worktrees';
  late final String _branchFolderName = request.branch.replaceAll(
    RegExp(r'[^A-Za-z0-9._-]'),
    '-',
  );
  late final String _checkPath =
      '$_worktreesDirectory/check-$_branchFolderName';
  late final File _log = File(
    '$_worktreesDirectory/merge-$_branchFolderName.log',
  );

  final List<String> _steps = [];
  var _checkWorktreeExists = false;
  var _shortTip = '';

  Future<List<String>> execute() async {
    Directory(_worktreesDirectory).createSync(recursive: true);
    _log.writeAsStringSync('');
    final commonDirectory =
        (await _require('start', root, [
          'git',
          'rev-parse',
          '--path-format=absolute',
          '--git-common-dir',
        ])).trim();
    // A dry run merges nothing, so builders may check their branches side by
    // side while a merge holds the lock.
    final lock = request.dryRun ? null : File('$commonDirectory/$_lockName');
    final held = lock == null ? null : _takeLock(lock);
    if (held != null) return ['refused: $held', 'log: ${_log.path}'];
    try {
      await _guardMainCheckout();
      final tip = await _rebaseInCheckWorktree();
      final commitCount = await _checkEveryCommit(tip);
      await _checkGenerators();
      if (request.noTests) {
        _steps.add('tests: skipped (--no-tests)');
      } else {
        final testedFolders = await _runTests();
        _steps.add('tests: ${testedFolders.join(' ')}');
      }
      if (request.dryRun) {
        await _removeCheckWorktreeUnlessKept();
        _steps.add('dry run: nothing merged, tip $_shortTip');
      } else {
        await _require('fast-forward', root, [
          'git',
          'merge',
          '--ff-only',
          tip,
        ]);
        await _cleanUp();
        _steps.add(
          'merged: ${request.branch} at $_shortTip ($commitCount commits)',
        );
        if (request.card != null) await _moveCardToDone();
      }
      succeeded = true;
    } on _StepFailure catch (failure) {
      _steps
        ..add('FAILED at ${failure.step}')
        ..addAll(failure.detail)
        ..add('nothing merged');
      if (_checkWorktreeExists) _steps.add('check worktree: $_checkPath');
    } finally {
      if (lock != null && lock.existsSync()) lock.deleteSync();
    }
    _steps.add('log: ${_log.path}');
    return _steps;
  }

  String? _takeLock(File lock) {
    try {
      lock.createSync(exclusive: true);
    } on FileSystemException {
      final lockHolder =
          lock.existsSync()
              ? lock.readAsStringSync().trim().replaceAll('\n', ' ')
              : 'unknown';
      return 'another merge holds ${lock.path} ($lockHolder)';
    }
    lock.writeAsStringSync(
      '${request.branch}, pid $pid, since ${DateTime.now().toIso8601String()}',
    );
    return null;
  }

  Future<CommandResult> _run(String directory, List<String> command) async {
    final result = await run(directory, command);
    _log.writeAsStringSync(
      '\$ ${command.join(' ')}   (in $directory)\n'
      'exit ${result.exitCode}\n${result.output}\n',
      mode: FileMode.append,
    );
    return result;
  }

  Future<CommandResult> _git(String directory, List<String> arguments) =>
      _run(directory, ['git', ...arguments]);

  /// Runs [command]; anything but exit 0 fails [step], whatever it printed,
  /// and exit 0 passes it, whatever it printed.
  Future<String> _require(
    String step,
    String directory,
    List<String> command,
  ) async {
    final result = await _run(directory, command);
    if (result.exitCode != 0) {
      throw _StepFailure(step, [
        '${command.join(' ')} exited ${result.exitCode}',
        ..._tail(result.output),
      ]);
    }
    return result.standardOutput;
  }

  List<String> _lines(String text) => [
    for (final line in text.split('\n'))
      if (line.trim().isNotEmpty) line.trimRight(),
  ];

  List<String> _tail(String text) {
    final lines = _lines(text);
    final skipped =
        lines.length > _failureTailLines ? lines.length - _failureTailLines : 0;
    return [
      for (final line in lines.skip(skipped))
        line.length > _tailLineWidth ? line.substring(0, _tailLineWidth) : line,
    ];
  }

  Future<void> _guardMainCheckout() async {
    if (request.branch == _targetBranch) {
      throw _StepFailure('start', ['the branch to merge is $_targetBranch']);
    }
    // A dry run leaves the target branch alone, so a builder may start one from
    // its own worktree, whatever that worktree has checked out.
    if (!request.dryRun) {
      final current =
          (await _git(root, [
            'symbolic-ref',
            '--short',
            'HEAD',
          ])).standardOutput.trim();
      if (current != _targetBranch) {
        throw _StepFailure('start', [
          'the main checkout is on ${current.isEmpty ? 'a detached HEAD' : current}, not $_targetBranch',
        ]);
      }
      final stagedDiff = await _git(root, ['diff', '--cached', '--quiet']);
      if (stagedDiff.exitCode != 0) {
        throw _StepFailure('start', ['the main checkout has staged changes']);
      }
    }
    final branchKnown = await _git(root, [
      'rev-parse',
      '--verify',
      '--quiet',
      '${request.branch}^{commit}',
    ]);
    if (branchKnown.exitCode != 0) {
      throw _StepFailure('start', ['no branch ${request.branch}']);
    }
  }

  Future<String> _rebaseInCheckWorktree() async {
    if (Directory(_checkPath).existsSync()) {
      await _removeWorktree(_checkPath);
    }
    await _require('check worktree', root, [
      'git',
      'worktree',
      'add',
      '-q',
      '--detach',
      _checkPath,
      request.branch,
    ]);
    _checkWorktreeExists = true;
    final rebase = await _git(_checkPath, ['rebase', _targetBranch]);
    if (rebase.exitCode != 0) {
      final conflicts = await _git(_checkPath, [
        'diff',
        '--name-only',
        '--diff-filter=U',
      ]);
      final files = _lines(conflicts.output);
      throw _StepFailure('rebase', [
        if (files.isEmpty) ..._tail(rebase.output) else 'conflicts in:',
        ...files.take(_failureTailLines),
      ]);
    }
    final tip =
        (await _require('rebase', _checkPath, [
          'git',
          'rev-parse',
          'HEAD',
        ])).trim();
    _shortTip = tip.substring(0, 8);
    final count =
        (await _require('rebase', _checkPath, [
          'git',
          'rev-list',
          '--count',
          '$_targetBranch..$tip',
        ])).trim();
    if (count == '0') {
      throw _StepFailure('rebase', [
        '${request.branch} has no commit over $_targetBranch',
      ]);
    }
    await _require('pub get', _checkPath, _pubGet);
    await _restoreRegistrants();
    _steps.add('rebased: $count commits onto $_targetBranch, tip $_shortTip');
    return tip;
  }

  /// `pub get` rewrites the Windows plugin registrants in line endings only.
  Future<void> _restoreRegistrants() => _git(_checkPath, [
    'checkout',
    '-q',
    '--',
    'windows/flutter/generated_plugin*',
  ]);

  Future<int> _checkEveryCommit(String tip) async {
    final commits =
        _lines(
          await _require('commits', _checkPath, [
            'git',
            'rev-list',
            '--reverse',
            '$_targetBranch..$tip',
          ]),
        ).map((line) => line.trim()).toList();
    var previous = _targetBranch;
    for (final commit in commits) {
      final shortCommit = commit.substring(0, 8);
      await _require('checkout $shortCommit', _checkPath, [
        'git',
        'checkout',
        '-q',
        '--detach',
        commit,
      ]);
      final pubspecMoved = await _git(_checkPath, [
        'diff',
        '--quiet',
        previous,
        commit,
        '--',
        'pubspec.yaml',
        'pubspec.lock',
      ]);
      if (pubspecMoved.exitCode != 0) {
        await _require('pub get at $shortCommit', _checkPath, _pubGet);
      }
      try {
        await _require('analyze at $shortCommit', _checkPath, _analyze);
        await _require('areas check at $shortCommit', _checkPath, _areasCheck);
      } finally {
        await _restoreRegistrants();
      }
      previous = commit;
    }
    await _require('checkout tip', _checkPath, [
      'git',
      'checkout',
      '-q',
      '--detach',
      tip,
    ]);
    _steps.add(
      'per commit: analyze and areas check passed on ${commits.length}',
    );
    return commits.length;
  }

  Future<void> _checkGenerators() async {
    final generators = <String, List<String>>{
      'build_runner': _buildRunner,
      'slang': _slang,
      'design index': _designIndex,
    };
    for (final MapEntry(key: name, value: command) in generators.entries) {
      await _require(name, _checkPath, command);
      await _restoreRegistrants();
      final changed = await _changedFiles();
      if (changed.isNotEmpty) {
        throw _StepFailure('$name left a diff', [
          ...changed.take(_failureTailLines),
        ]);
      }
    }
    _steps.add('generators: build_runner, slang, design index leave no diff');
  }

  /// Files a generator changed or added. A file that differs in line endings
  /// only does not count.
  Future<List<String>> _changedFiles() async {
    final numstat = await _require('diff', _checkPath, [
      'git',
      'diff',
      '--ignore-cr-at-eol',
      '--numstat',
    ]);
    final changed = <String>[];
    for (final line in _lines(numstat)) {
      final parts = line.trim().split(RegExp(r'\s+'));
      if (parts.length < 3 || (parts[0] == '0' && parts[1] == '0')) continue;
      changed.add(parts.sublist(2).join(' '));
    }
    final untracked = await _require('diff', _checkPath, [
      'git',
      'ls-files',
      '--others',
      '--exclude-standard',
    ]);
    return [...changed, ..._lines(untracked).map((line) => line.trim())];
  }

  Future<List<String>> _runTests() async {
    final folders =
        [
            for (final entry in Directory('$_checkPath/test').listSync())
              if (entry is Directory)
                'test/${entry.uri.pathSegments.lastWhere((name) => name.isNotEmpty)}',
          ].where((folder) => request.goldens || folder != _goldenFolder).toList()
          ..sort();
    if (folders.isNotEmpty) {
      await _require('tests', _checkPath, ['flutter', 'test', ...folders]);
    }
    return folders;
  }

  Future<void> _removeCheckWorktreeUnlessKept() async {
    if (request.keep) return;
    final undeletedNote = await _removeWorktree(_checkPath);
    _checkWorktreeExists = undeletedNote != null;
    if (undeletedNote != null) _steps.add(undeletedNote);
  }

  Future<void> _cleanUp() async {
    final holdingWorktree = await _worktreeHolding(request.branch);
    await _removeCheckWorktreeUnlessKept();
    if (holdingWorktree != null) {
      final undeletedNote = await _removeWorktree(holdingWorktree);
      if (undeletedNote != null) _steps.add(undeletedNote);
    }
    await _git(root, ['branch', '-D', request.branch]);
  }

  /// The worktree that has [branch] checked out, other than the main one.
  Future<String?> _worktreeHolding(String branch) async {
    final listing = await _git(root, ['worktree', 'list', '--porcelain']);
    String? path;
    for (final line in listing.output.split('\n')) {
      final text = line.trimRight();
      if (text.startsWith('worktree ')) path = text.substring(9);
      if (text == 'branch refs/heads/$branch' && path != null) {
        return _sameDirectory(path, root) ? null : path;
      }
    }
    return null;
  }

  bool _sameDirectory(String first, String second) =>
      Directory(first).absolute.path.replaceAll('\\', '/').toLowerCase() ==
      Directory(second).absolute.path.replaceAll('\\', '/').toLowerCase();

  /// Removes a worktree, locked or not. Answers a line to report when the
  /// folder stayed because the system refused to delete it.
  Future<String?> _removeWorktree(String path) async {
    await _git(root, ['worktree', 'remove', '-f', '-f', path]);
    final folder = Directory(path);
    if (folder.existsSync()) {
      try {
        folder.deleteSync(recursive: true);
      } on FileSystemException {
        await _git(root, ['worktree', 'prune']);
        return 'not deleted: $path';
      }
    }
    await _git(root, ['worktree', 'prune']);
    return null;
  }

  Future<void> _moveCardToDone() async {
    final card = request.card!;
    final board = File('$root/BACKLOG.md');
    final text = board.readAsStringSync();
    final lineBreak = text.contains('\r\n') ? '\r\n' : '\n';
    final lines = text.split(lineBreak);
    final start = lines.indexWhere((line) => line.contains('[$card]('));
    if (start < 0 || !lines.any((line) => line.trim() == '## Done')) {
      throw _StepFailure('board', [
        'merged, but BACKLOG.md has no $card line or no Done section',
      ]);
    }
    int indentOf(String line) => line.length - line.trimLeft().length;
    var end = start + 1;
    while (end < lines.length &&
        lines[end].trim().isNotEmpty &&
        indentOf(lines[end]) > indentOf(lines[start])) {
      end++;
    }
    final block = lines.sublist(start, end);
    block[0] = '${block.first.replaceFirst(_doneHash, '')} — $_shortTip';
    lines.removeRange(start, end);
    final done = lines.indexWhere((line) => line.trim() == '## Done');
    lines.insertAll(done + 2, block);
    board.writeAsStringSync(lines.join(lineBreak));
    await _require('board', root, ['git', 'add', 'BACKLOG.md']);
    await _require('board', root, [
      'git',
      'commit',
      '-q',
      '-m',
      'Move $card to Done on the board',
    ]);
    _steps.add('board: $card moved to Done');
  }
}
