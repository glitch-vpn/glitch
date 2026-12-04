// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/merge_task.dart';

const _lockPath = '.git/merge-task.lock';

const _board = '''
# Backlog

## In progress

- [B-0001](backlog/B-0001-first.md) `repo` The first card
  - [B-0002](backlog/B-0002-child.md) `repo` Its child
- [B-0003](backlog/B-0003-other.md) `repo` Another card

## Next

## Done

- [B-0000](backlog/B-0000-old.md) `repo` An old card — 1234abcd
''';

/// A temporary repository on `oss` with a `feature` branch held by its own
/// worktree, and a runner that sends git to the real thing and every other
/// command to [answers] (exit 0 where it has none).
class _Repository {
  _Repository() {
    base = Directory.systemTemp.createTempSync('merge_task_test');
    repository = '${base.path}/repository';
    worktrees = '${base.path}/worktrees';
    Directory(repository).createSync();
    git(['init', '-q', '-b', 'oss']);
    git(['config', 'user.email', 'test@example.com']);
    git(['config', 'user.name', 'Test']);
    git(['config', 'core.autocrlf', 'false']);
    write(repository, 'a.txt', 'one\n');
    write(repository, 'BACKLOG.md', _board);
    write(repository, 'test/app/app_test.dart', '');
    write(repository, 'test/golden/golden_test.dart', '');
    commitAll(repository, 'Start');
    git(['worktree', 'add', '-q', '-b', 'feature', agentWorktree]);
  }

  late final Directory base;
  late final String repository;
  late final String worktrees;

  String get agentWorktree => '${base.path}/agent';

  final Map<String, CommandResult Function(String directory)> answers = {};
  final List<String> calls = [];

  String git(List<String> arguments, {String? directory}) {
    final result = Process.runSync(
      'git',
      arguments,
      workingDirectory: directory ?? repository,
    );
    if (result.exitCode != 0) {
      throw StateError('git ${arguments.join(' ')}: ${result.stderr}');
    }
    return (result.stdout as String).trim();
  }

  void write(String directory, String path, String content) {
    final file = File('$directory/$path');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  void commitAll(String directory, String message) {
    git(['add', '-A'], directory: directory);
    git(['commit', '-q', '-m', message], directory: directory);
  }

  Future<CommandResult> run(String directory, List<String> command) async {
    if (command.first == 'git') return runProcess(directory, command);
    final key = command.join(' ');
    calls.add(key);
    return answers[key]?.call(directory) ?? const CommandResult(0, '');
  }

  Future<({int code, String output})> merge(List<String> extra) async {
    final output = StringBuffer();
    final code = await runMergeTask(
      ['feature', '--worktrees', worktrees, ...extra],
      root: repository,
      run: run,
      output: output,
      errorOutput: output,
    );
    return (code: code, output: output.toString());
  }

  String head(String branch) => git(['rev-parse', branch]);

  bool branchExists(String branch) =>
      Process.runSync('git', [
        'rev-parse',
        '--verify',
        '--quiet',
        branch,
      ], workingDirectory: repository).exitCode ==
      0;

  void dispose() {
    try {
      base.deleteSync(recursive: true);
    } on FileSystemException {
      // A read-only git object the system will not delete: the temp folder is
      // cleaned by the system.
    }
  }
}

void main() {
  late _Repository repository;

  setUp(() {
    repository = _Repository();
    // One commit on the branch, and one on oss after it, so the branch needs
    // a rebase.
    repository.write(repository.agentWorktree, 'b.txt', 'feature\n');
    repository.commitAll(repository.agentWorktree, 'Add b');
    repository.write(repository.repository, 'c.txt', 'oss moved\n');
    repository.commitAll(repository.repository, 'Move oss');
  });

  tearDown(() => repository.dispose());

  test('a green branch is rebased, merged and cleaned up', () async {
    final result = await repository.merge([]);

    expect(result.code, 0, reason: result.output);
    expect(result.output.trim().split('\n').length, lessThanOrEqualTo(10));
    expect(repository.git(['log', '--format=%s', '-2']), 'Add b\nMove oss');
    expect(repository.branchExists('feature'), isFalse);
    expect(Directory(repository.agentWorktree).existsSync(), isFalse);
    expect(
      Directory('${repository.worktrees}/check-feature').existsSync(),
      isFalse,
    );
    expect(File('${repository.repository}/$_lockPath').existsSync(), isFalse);
    expect(repository.calls, contains('flutter analyze'));
    expect(repository.calls, contains('dart run tool/areas.dart --check'));
    expect(repository.calls, contains('dart run slang'));
    expect(repository.calls, contains('flutter test test/app'));
  });

  test('a failing analyzer merges nothing and exits non-zero', () async {
    final before = repository.head('oss');
    repository.answers['flutter analyze'] =
        (_) => const CommandResult(1, '3 issues found');

    final result = await repository.merge([]);

    expect(result.code, 1);
    expect(result.output, contains('FAILED at analyze'));
    expect(result.output, contains('3 issues found'));
    expect(repository.head('oss'), before);
    expect(repository.branchExists('feature'), isTrue);
    expect(Directory(repository.agentWorktree).existsSync(), isTrue);
  });

  test(
    'a step that exits non-zero fails the run whatever it printed',
    () async {
      final before = repository.head('oss');
      repository.answers['python -I tool/design/design_index.py'] =
          (_) => const CommandResult(1, 'error: no such frame');

      final result = await repository.merge([]);

      expect(result.code, 1);
      expect(result.output, contains('FAILED at design index'));
      expect(repository.head('oss'), before);
    },
  );

  test('a step that prints an error but exits 0 passes', () async {
    repository.answers['dart run slang'] =
        (_) => const CommandResult(0, 'error: a warning in disguise');

    final result = await repository.merge([]);

    expect(result.code, 0, reason: result.output);
  });

  test('a failing test run merges nothing', () async {
    final before = repository.head('oss');
    repository.answers['flutter test test/app'] =
        (_) => const CommandResult(1, 'Some tests failed.');

    final result = await repository.merge([]);

    expect(result.code, 1);
    expect(result.output, contains('FAILED at tests'));
    expect(repository.head('oss'), before);
  });

  test('a generator that leaves a real diff fails the run', () async {
    final before = repository.head('oss');
    repository.answers['dart run slang'] = (directory) {
      File('$directory/a.txt').writeAsStringSync('generated\n');
      return const CommandResult(0, '');
    };

    final result = await repository.merge([]);

    expect(result.code, 1);
    expect(result.output, contains('slang left a diff'));
    expect(result.output, contains('a.txt'));
    expect(repository.head('oss'), before);
  });

  test('a generator that changes line endings only passes', () async {
    repository.answers['dart run slang'] = (directory) {
      File('$directory/a.txt').writeAsStringSync('one\r\n');
      return const CommandResult(0, '');
    };

    final result = await repository.merge([]);

    expect(result.code, 0, reason: result.output);
  });

  test(
    'a line-ending warning git prints is not read as a changed file',
    () async {
      repository.git(['config', 'core.autocrlf', 'true']);
      repository.answers['dart run slang'] = (directory) {
        File('$directory/a.txt').writeAsStringSync('one\n');
        return const CommandResult(0, '');
      };

      final result = await repository.merge([]);

      expect(result.code, 0, reason: result.output);
    },
  );

  group('a dry run from a linked worktree', () {
    late String linked;

    setUp(() {
      final outside = Directory.systemTemp.createTempSync('merge_task_linked_');
      addTearDown(() => outside.deleteSync(recursive: true));
      linked = '${outside.path}/linked';
      repository.git(['worktree', 'add', '-q', '--detach', linked, 'oss']);
    });

    Future<({int code, String output})> dryRunFrom(String root) async {
      final output = StringBuffer();
      final code = await runMergeTask(
        ['feature', '--worktrees', repository.worktrees, '--dry-run'],
        root: root,
        output: output,
        errorOutput: output,
        run: repository.run,
      );
      return (code: code, output: output.toString());
    }

    test('checks the branch and merges nothing', () async {
      final before = repository.head('oss');

      final result = await dryRunFrom(linked);

      expect(result.code, 0, reason: result.output);
      expect(repository.head('oss'), before);
    });

    test('runs while another session holds the merge lock', () async {
      File(
        '${repository.repository}/$_lockPath',
      ).writeAsStringSync('another session');

      final result = await dryRunFrom(linked);

      expect(result.code, 0, reason: result.output);
    });
  });

  test(
    'a merge from a linked worktree sees the lock in the common directory',
    () async {
      final outside = Directory.systemTemp.createTempSync('merge_task_lock_');
      addTearDown(() => outside.deleteSync(recursive: true));
      final linked = '${outside.path}/linked';
      repository.git(['worktree', 'add', '-q', '--detach', linked, 'oss']);
      File(
        '${repository.repository}/$_lockPath',
      ).writeAsStringSync('another session');

      final output = StringBuffer();
      final code = await runMergeTask(
        ['feature', '--worktrees', repository.worktrees],
        root: linked,
        output: output,
        errorOutput: output,
        run: repository.run,
      );

      expect(code, 1);
      expect(output.toString(), contains('another merge holds'));
    },
  );

  test('a rebase conflict stops, names the files and merges nothing', () async {
    repository.write(repository.agentWorktree, 'a.txt', 'feature\n');
    repository.commitAll(repository.agentWorktree, 'Change a on the branch');
    repository.write(repository.repository, 'a.txt', 'oss\n');
    repository.commitAll(repository.repository, 'Change a on oss');
    final before = repository.head('oss');

    final result = await repository.merge([]);

    expect(result.code, 1);
    expect(result.output, contains('FAILED at rebase'));
    expect(result.output, contains('a.txt'));
    expect(repository.head('oss'), before);
    expect(
      Directory('${repository.worktrees}/check-feature').existsSync(),
      isTrue,
    );
    expect(repository.calls, isEmpty);
  });

  test('a held lock refuses the merge', () async {
    File(
      '${repository.repository}/$_lockPath',
    ).writeAsStringSync('other-branch, pid 1');
    final before = repository.head('oss');

    final result = await repository.merge([]);

    expect(result.code, 1);
    expect(result.output, contains('another merge holds'));
    expect(result.output, contains('other-branch'));
    expect(repository.head('oss'), before);
    expect(File('${repository.repository}/$_lockPath').existsSync(), isTrue);
  });

  test('a main checkout off oss refuses the merge', () async {
    repository.git(['checkout', '-q', '-b', 'elsewhere']);

    final result = await repository.merge([]);

    expect(result.code, 1);
    expect(result.output, contains('not oss'));
  });

  test('staged changes in the main checkout refuse the merge', () async {
    repository.write(repository.repository, 'staged.txt', 'x\n');
    repository.git(['add', 'staged.txt']);

    final result = await repository.merge([]);

    expect(result.code, 1);
    expect(result.output, contains('staged changes'));
  });

  test('--card moves the card to the top of Done with the tip', () async {
    final result = await repository.merge(['--card', 'B-0001']);

    expect(result.code, 0, reason: result.output);
    final board =
        File('${repository.repository}/BACKLOG.md').readAsStringSync();
    final tip = repository.git(['rev-parse', '--short=8', 'HEAD~1']);
    final done = board.substring(board.indexOf('## Done'));
    expect(
      done,
      startsWith(
        '## Done\n\n'
        '- [B-0001](backlog/B-0001-first.md) `repo` The first card — $tip\n'
        '  - [B-0002](backlog/B-0002-child.md) `repo` Its child\n'
        '- [B-0000]',
      ),
    );
    expect(board, contains('- [B-0003]'));
    expect(board.indexOf('[B-0001]'), greaterThan(board.indexOf('## Done')));
    expect(repository.git(['log', '--format=%s', '-1']), contains('B-0001'));
  });

  test('--dry-run checks and does not merge', () async {
    final before = repository.head('oss');

    final result = await repository.merge(['--dry-run']);

    expect(result.code, 0, reason: result.output);
    expect(repository.head('oss'), before);
    expect(repository.branchExists('feature'), isTrue);
    expect(repository.calls, contains('flutter test test/app'));
  });

  group('--no-tests', () {
    test('skips the test command and says so', () async {
      final result = await repository.merge(['--dry-run', '--no-tests']);

      expect(result.code, 0, reason: result.output);
      expect(
        repository.calls.where((call) => call.contains('flutter test')),
        isEmpty,
      );
      expect(result.output, contains('tests: skipped'));
    });

    test('is refused without --dry-run', () async {
      final before = repository.head('oss');

      final result = await repository.merge(['--no-tests']);

      expect(result.code, 2);
      expect(result.output, contains('usage:'));
      expect(repository.head('oss'), before);
    });

    test('still fails on a per-commit failure', () async {
      repository.answers['flutter analyze'] =
          (_) => const CommandResult(1, 'error • broken');

      final result = await repository.merge(['--dry-run', '--no-tests']);

      expect(result.code, 1);
    });
  });

  test('--keep leaves the check worktree', () async {
    final result = await repository.merge(['--keep']);

    expect(result.code, 0, reason: result.output);
    expect(
      Directory('${repository.worktrees}/check-feature').existsSync(),
      isTrue,
    );
  });

  test('the goldens run only with --goldens', () async {
    await repository.merge(['--dry-run']);
    expect(
      repository.calls.where((call) => call.contains('test/golden')),
      isEmpty,
    );

    repository.calls.clear();
    await repository.merge(['--dry-run', '--goldens']);
    expect(repository.calls, contains('flutter test test/app test/golden'));
  });

  test('a call without a branch prints the usage and exits 2', () async {
    final output = StringBuffer();
    final code = await runMergeTask(
      [],
      root: repository.repository,
      run: repository.run,
      output: output,
      errorOutput: output,
    );

    expect(code, 2);
    expect(output.toString(), contains('usage:'));
  });
}
