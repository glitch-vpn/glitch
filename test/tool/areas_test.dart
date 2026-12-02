// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/areas.dart';

const _appUiAreas = '''
domain: app-ui
areas:
  - id: app-ui/settings
    what: The Settings screen
    paths:
      - lib/features/settings/**
      - test/features/settings_*
    tests:
      - flutter test test/features/settings_screen_test.dart
      - flutter test --tags golden test/golden/screens_golden_test.dart --plain-name "the settings"
    checks: [AF-06/settings]
    checklists: [UC-02]
  - id: app-ui/kit
    what: The kit every screen is built from
    paths:
      - lib/core/ui/**
      - test/core/ui/kit_test.dart
      - test/golden/**
    tests:
      - flutter test test/core/ui/kit_test.dart
      - flutter test test/features/settings_screen_test.dart
    checks: [AF-06/files, AF-03/keys]
    checklists: [UC-02, UC-01]
''';

const _platformAreas = '''
domain: platform
areas:
  - id: platform/windows
    what: The Windows runner
    paths:
      - windows/runner/**
      - windows/test/**
    tests:
      - (cd windows && dart test test/runner_test.dart)
    checks: [AF-03/keys]
    checklists: []
''';

const _repoAreas = '''
domain: repo
areas:
  - id: repo/tool
    what: The tool, and the docs it reads
    paths: [tool/**, docs/**]
    tests: [dart run tool/areas.dart --check]
''';

/// An area file written and not yet added to git.
const _releaseAreas = '''
domain: release
areas:
  - id: release/store
    what: The store listing
    paths: [fastlane/**]
''';

const _agentFlows = '''
# Agent flows

## Before any flow

```sh
# a comment in a code block, not a heading
### AF-03/printed An example, not a heading
```

## AF-03 The Windows host

### AF-03/setup Before the host
### AF-03/keys The keys

## AF-06 The main window

### AF-06/setup A core and a window
### AF-06/settings The Settings screen
### AF-06/files The files
''';

const _userChecklists = '''
# User checklists

| UC-01 | The Russian reads as Russian |
| UC-02 | A finger on the phone |
| UC-03 | Onboarding |

### UC-01 The Russian reads as Russian
### UC-02 A finger on the phone
''';

const _trackedFiles = [
  'docs/map/areas/app-ui.yaml',
  'docs/map/areas/repo.yaml',
  'docs/map/areas/platform.yaml',
  'docs/qa/agent-flows.md',
  'docs/qa/user-checklists.md',
  'lib/core/ui/button.dart',
  'lib/features/settings/settings_screen.dart',
  'test/golden/screens_golden_test.dart',
  'test/core/ui/kit_test.dart',
  'test/features/settings_screen_test.dart',
  'tool/areas.dart',
  'windows/runner/main.cpp',
  'windows/test/runner_test.dart',
];

/// A repository of its own in the system's temp folder: its area files, its
/// flows and checklists on disk, and what git answers about it.
class _Repository {
  _Repository() : root = Directory.systemTemp.createTempSync('areas_test_') {
    write('docs/map/areas/app-ui.yaml', _appUiAreas);
    write('docs/map/areas/platform.yaml', _platformAreas);
    write('docs/map/areas/repo.yaml', _repoAreas);
    write('docs/qa/agent-flows.md', _agentFlows);
    write('docs/qa/user-checklists.md', _userChecklists);
  }

  final Directory root;
  final trackedFiles = [..._trackedFiles];

  /// What `git diff` answers for each range.
  final changedFilesByRange = <String, List<String>>{};
  final gitQuestions = <List<String>>[];

  /// What `git show` answers for `<revision>:<path>`, keyed that way.
  final filesAtRevision = <String, String>{};

  void write(String path, String text) =>
      File('${root.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(text);

  Future<List<String>> _git(String root, List<String> arguments) async {
    gitQuestions.add(arguments);
    if (arguments.first == 'ls-files') return trackedFiles;
    final range = arguments[arguments.length - 2];
    final changedFiles = changedFilesByRange[range];
    if (changedFiles == null) {
      throw GitRefusal("fatal: bad revision '$range'");
    }
    return changedFiles;
  }

  Future<({int code, String output, String errorOutput})> run(
    List<String> arguments,
  ) async {
    final output = StringBuffer();
    final errorOutput = StringBuffer();
    final code = await runAreas(
      arguments,
      root: root.path,
      git: _git,
      fileAt:
          (root, revision, path) async => filesAtRevision['$revision:$path'],
      output: output,
      errorOutput: errorOutput,
    );
    return (
      code: code,
      output: output.toString(),
      errorOutput: errorOutput.toString(),
    );
  }
}

void main() {
  late _Repository repository;

  setUp(() => repository = _Repository());
  tearDown(() => repository.root.deleteSync(recursive: true));

  group('what a change touched', () {
    test('names its areas, their tests once each, the checks by flow in the '
        "flows' order, and the checklists", () async {
      final answer = await repository.run([
        '--files',
        'lib/features/settings/settings_screen.dart',
        'lib/core/ui/button.dart',
      ]);

      expect(answer.code, 0);
      expect(answer.errorOutput, isEmpty);
      expect(answer.output, '''
Areas
  app-ui/kit       The kit every screen is built from
  app-ui/settings  The Settings screen

High risk: none

Tests
  flutter test test/core/ui/kit_test.dart
  flutter test test/features/settings_screen_test.dart
  flutter test --tags golden test/golden/screens_golden_test.dart --plain-name "the settings"

Checks
  AF-03: keys
  AF-06: settings, files

Checklists
  UC-01
  UC-02
''');
    });

    test('names every area that holds a file', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas.replaceFirst(
          '      - windows/test/**\n',
          '      - windows/test/**\n      - lib/core/ui/**\n',
        ),
      );

      final answer = await repository.run([
        '--files',
        'lib/core/ui/button.dart',
      ]);
      final check = await repository.run(['--check']);

      expect(answer.output, '''
Areas
  app-ui/kit        The kit every screen is built from
  platform/windows  The Windows runner

High risk: none

Tests
  flutter test test/core/ui/kit_test.dart
  flutter test test/features/settings_screen_test.dart
  (cd windows && dart test test/runner_test.dart)

Checks
  AF-03: keys
  AF-06: files

Checklists
  UC-01
  UC-02
''');
      expect(check.code, 0, reason: check.errorOutput);
    });

    test('reads an area file git does not track yet', () async {
      repository.write('docs/map/areas/release.yaml', _releaseAreas);

      final answer = await repository.run(['--files', 'fastlane/metadata.txt']);

      expect(answer.code, 0);
      expect(
        answer.output,
        startsWith('Areas\n  release/store  The store listing\n'),
      );
    });

    test('says which files are in no area', () async {
      final answer = await repository.run([
        '--files',
        r'.\notes.txt',
        'windows/runner/main.cpp',
      ]);

      expect(answer.code, 0);
      expect(answer.output, '''
Areas
  platform/windows  The Windows runner

High risk: none

In no area
  notes.txt

Tests
  (cd windows && dart test test/runner_test.dart)

Checks
  AF-03: keys

Checklists
  none
''');
    });

    test('of a range is what git says the range changed', () async {
      repository.changedFilesByRange['main..work'] = [
        'test/features/settings_screen_test.dart',
      ];

      final answer = await repository.run(['main..work']);

      expect(answer.code, 0);
      expect(repository.gitQuestions, [
        ['diff', '--name-only', '--no-renames', '-z', 'main..work', '--'],
      ]);
      expect(
        answer.output,
        startsWith('Areas\n  app-ui/settings  The Settings'),
      );
    });

    test('fails with what git said when it refuses the range', () async {
      final answer = await repository.run(['main..nowhere']);

      expect(answer.code, 1);
      expect(answer.output, isEmpty);
      expect(answer.errorOutput, contains("bad revision 'main..nowhere'"));
    });

    test('fails, saying so, where a range changes no files', () async {
      repository.changedFilesByRange['HEAD..HEAD'] = [];

      final answer = await repository.run(['HEAD..HEAD']);

      expect(answer.code, 1);
      expect(answer.output, isEmpty);
      expect(answer.errorOutput, 'HEAD..HEAD changes no files.\n');
    });

    test('takes no option for a file', () async {
      final answer = await repository.run([
        '--files',
        'lib/core/ui/button.dart',
        '--json',
      ]);

      expect(answer.code, 0);
      expect((jsonDecode(answer.output) as Map<String, Object?>)['files'], [
        'lib/core/ui/button.dart',
      ]);
    });

    test('fails, saying so, where --files names no files', () async {
      final answer = await repository.run(['--files']);

      expect(answer.code, 1);
      expect(answer.output, isEmpty);
      expect(answer.errorOutput, '--files names no files.\n');
    });

    test('is the same in JSON', () async {
      final answer = await repository.run([
        '--json',
        '--files',
        'lib/core/ui/button.dart',
        'notes.txt',
      ]);

      expect(answer.code, 0);
      expect(jsonDecode(answer.output), {
        'files': ['lib/core/ui/button.dart', 'notes.txt'],
        'areas': [
          {'id': 'app-ui/kit', 'what': 'The kit every screen is built from'},
        ],
        'highRisk': <String>[],
        'filesInNoArea': ['notes.txt'],
        'tests': [
          'flutter test test/core/ui/kit_test.dart',
          'flutter test test/features/settings_screen_test.dart',
        ],
        'checks': ['AF-03/keys', 'AF-06/files'],
        'checklists': ['UC-01', 'UC-02'],
      });
    });

    test('keeps a whole flow whole where another area names one of its '
        'sections', () async {
      repository.write(
        'docs/map/areas/app-ui.yaml',
        _appUiAreas.replaceFirst(
          '[AF-06/files, AF-03/keys]',
          '[AF-06, AF-03/keys]',
        ),
      );
      final files = [
        '--files',
        'lib/features/settings/settings_screen.dart',
        'lib/core/ui/button.dart',
      ];

      final text = await repository.run(files);
      final json = await repository.run([...files, '--json']);

      expect(
        text.output,
        contains('Checks\n  AF-03: keys\n  AF-06: all sections\n'),
      );
      expect((jsonDecode(json.output) as Map<String, Object?>)['checks'], [
        'AF-03/keys',
        'AF-06',
      ]);
    });

    test('names the high-risk areas it touched under a heading of their own, '
        'and says none where there are none', () async {
      repository.write(
        'docs/map/areas/app-ui.yaml',
        _appUiAreas.replaceFirst(
          '    checklists: [UC-02]\n',
          '    checklists: [UC-02]\n    risk: high\n',
        ),
      );

      final risky = await repository.run([
        '--files',
        'lib/features/settings/settings_screen.dart',
        'lib/core/ui/button.dart',
      ]);
      final riskyJson = await repository.run([
        '--json',
        '--files',
        'lib/features/settings/settings_screen.dart',
      ]);
      final ordinary = await repository.run([
        '--files',
        'lib/core/ui/button.dart',
      ]);

      expect(
        risky.output,
        contains(
          'The Settings screen\n\nHigh risk\n  app-ui/settings\n\nTests\n',
        ),
      );
      expect(
        (jsonDecode(riskyJson.output) as Map<String, Object?>)['highRisk'],
        ['app-ui/settings'],
      );
      expect(ordinary.output, contains('\n\nHigh risk: none\n\nTests\n'));
    });

    test('takes no risk but high', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas.replaceFirst(
          'checklists: []',
          'checklists: []\n    risk: low',
        ),
      );

      final answer = await repository.run([
        '--files',
        'windows/runner/main.cpp',
      ]);
      final check = await repository.run(['--check']);

      expect(answer.code, 1);
      expect(answer.output, isEmpty);
      expect(
        answer.errorOutput,
        startsWith(
          'docs/map/areas/platform.yaml: platform/windows: risk is "low", not "high" '
          'or left out\n',
        ),
      );
      expect(check.code, 1);
    });

    test('refuses area files that stray from the format', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas.replaceFirst('checks:', 'check:'),
      );

      final answer = await repository.run([
        '--files',
        'windows/runner/main.cpp',
      ]);

      expect(answer.code, 1);
      expect(answer.output, isEmpty);
      expect(
        answer.errorOutput,
        startsWith(
          'docs/map/areas/platform.yaml: platform/windows: unknown key "check"\n',
        ),
      );
    });

    test('a range git answers names the area a renamed file left', () async {
      final root = Directory.systemTemp.createTempSync('areas_rename_test_');
      addTearDown(() => root.deleteSync(recursive: true));
      Future<String> git(List<String> arguments) async {
        final answer = await Process.run(
          'git',
          arguments,
          workingDirectory: root.path,
        );
        expect(answer.exitCode, 0, reason: '${answer.stderr}');
        return (answer.stdout as String).trim();
      }

      File('${root.path}/docs/map/areas/design.yaml')
        ..createSync(recursive: true)
        ..writeAsStringSync('''
  domain: design
  areas:
    - id: design/round-five
      what: The card renderer of the fifth round
      paths: [tool/design/r5_cardshot.py]
    - id: design/cards
      what: The card renderer
      paths: [tool/design/cardshot.py]
  ''');
      File('${root.path}/tool/design/r5_cardshot.py')
        ..createSync(recursive: true)
        ..writeAsStringSync('print()\n');
      await git(['init', '--quiet']);
      await git(['add', '--all']);
      // Two trees stand for the two ends of the range: git diff compares them
      // as it would two commits, and no commit has to be made.
      final before = await git(['write-tree']);
      await git([
        'mv',
        'tool/design/r5_cardshot.py',
        'tool/design/cardshot.py',
      ]);
      final after = await git(['write-tree']);

      final output = StringBuffer();
      final code = await runAreas(
        ['$before..$after', '--json'],
        root: root.path,
        git: runGit,
        output: output,
        errorOutput: StringBuffer(),
      );

      expect(code, 0);
      final touched = jsonDecode(output.toString()) as Map<String, Object?>;
      expect(touched['files'], [
        'tool/design/cardshot.py',
        'tool/design/r5_cardshot.py',
      ]);
      expect(touched['areas'], [
        {'id': 'design/cards', 'what': 'The card renderer'},
        {
          'id': 'design/round-five',
          'what': 'The card renderer of the fifth round',
        },
      ]);
    });
  });

  group('the tests that reach a change', () {
    void writeSources() {
      repository
        ..write('lib/core/ui/blocks.dart', 'class Blocks {}\n')
        ..write(
          'lib/features/settings/page.dart',
          "import 'package:glitch_vpn/core/ui/blocks.dart';\n"
              "part 'page_parts.dart';\n"
              'final label = context.t.settings.reduceMotion.description;\n',
        )
        ..write(
          'lib/features/settings/page_parts.dart',
          'part of "page.dart";\n',
        )
        ..write(
          'lib/features/info/info.dart',
          "import '../settings/page.dart';\n"
              'final other = context.t.info.title;\n',
        )
        ..write(
          'lib/features/home/home.dart',
          "import 'package:glitch_vpn/features/info/info.dart'\n"
              "    if (dart.library.io) 'package:glitch_vpn/features/home/home_io.dart';\n",
        )
        ..write('lib/features/home/home_io.dart', 'final b = 1;\n')
        ..write(
          'lib/features/standalone.dart',
          'final other = context.t.settings.title;\n',
        )
        ..write(
          'test/golden/about_golden_test.dart',
          "import 'package:glitch_vpn/features/info/info.dart';\n",
        )
        ..write(
          'test/golden/home_golden_test.dart',
          "import 'package:glitch_vpn/features/home/home.dart';\n",
        )
        ..write(
          'test/features/standalone_test.dart',
          "import 'package:glitch_vpn/features/standalone.dart';\n",
        )
        ..write(
          'test/features/settings_screen_test.dart',
          "import '../../lib/features/settings/page.dart';\n",
        );
    }

    test('a changed file names each test importing it, directly or through '
        'others, in a command per folder', () async {
      writeSources();

      final answer = await repository.run([
        '--files',
        'lib/core/ui/blocks.dart',
      ]);

      expect(answer.code, 0);
      expect(
        answer.output,
        contains(
          'flutter test test/golden/about_golden_test.dart '
          'test/golden/home_golden_test.dart\n',
        ),
      );
      expect(answer.output, isNot(contains('standalone_test')));
    });

    test('a test an area already runs is not named twice', () async {
      writeSources();

      final answer = await repository.run([
        '--files',
        'lib/core/ui/blocks.dart',
      ]);

      // settings_screen_test.dart is in the kit's tests, as a command.
      expect(
        answer.output,
        isNot(
          contains(
            'flutter test test/features/settings_screen_test.dart '
            'test',
          ),
        ),
      );
      expect(
        RegExp('settings_screen_test').allMatches(answer.output),
        hasLength(1),
      );
    });

    test('a part file reaches what imports its library', () async {
      writeSources();

      final answer = await repository.run([
        '--files',
        'lib/features/settings/page_parts.dart',
      ]);

      expect(answer.output, contains('test/golden/about_golden_test.dart'));
    });

    test('a changed string names the tests reaching a file that reads it, '
        'and nothing for a string that did not change', () async {
      writeSources();
      repository
        ..filesAtRevision['HEAD:lib/i18n/en.i18n.json'] =
            '{"settings":{"title":"Settings","reduceMotion":'
            '{"description":"Old"}},"info":{"title":"Info"}}'
        ..write(
          'lib/i18n/en.i18n.json',
          '{"settings":{"title":"Settings","reduceMotion":'
              '{"description":"New"}},"info":{"title":"Info"}}',
        );

      final answer = await repository.run(['--files', 'lib/i18n/en.i18n.json']);

      expect(answer.output, contains('test/golden/about_golden_test.dart'));
      expect(answer.output, contains('test/golden/home_golden_test.dart'));
      expect(answer.output, isNot(contains('standalone_test')));
    });

    test('a translation file with no changed value names no test beyond the '
        'areas', () async {
      writeSources();
      const same = '{"settings":{"title":"Settings"},"info":{"title":"Info"}}';
      repository
        ..filesAtRevision['HEAD:lib/i18n/en.i18n.json'] = same
        ..write('lib/i18n/en.i18n.json', same);

      final answer = await repository.run(['--files', 'lib/i18n/en.i18n.json']);

      expect(answer.output, isNot(contains('flutter test test/golden')));
      expect(answer.output, isNot(contains('standalone_test')));
    });

    test('a range compares the translation file at its two ends', () async {
      writeSources();
      repository
        ..changedFilesByRange['a..b'] = ['lib/i18n/en.i18n.json']
        ..filesAtRevision['a:lib/i18n/en.i18n.json'] =
            '{"settings":{"title":"One"}}'
        ..filesAtRevision['b:lib/i18n/en.i18n.json'] =
            '{"settings":{"title":"Two"}}';

      final answer = await repository.run(['a..b']);

      expect(answer.output, contains('test/features/standalone_test.dart'));
    });

    test(
      '--base names the revision a translation file is compared with',
      () async {
        writeSources();
        repository
          ..filesAtRevision['v1:lib/i18n/en.i18n.json'] =
              '{"settings":{"title":"One"}}'
          ..write('lib/i18n/en.i18n.json', '{"settings":{"title":"Two"}}');

        final answer = await repository.run([
          '--files',
          'lib/i18n/en.i18n.json',
          '--base',
          'v1',
        ]);

        expect(answer.output, contains('test/features/standalone_test.dart'));
      },
    );
  });

  group('--check', () {
    test(
      'passes where every file is in an area and every name is real',
      () async {
        final answer = await repository.run(['--check']);

        expect(answer.errorOutput, isEmpty);
        expect(answer.code, 0);
        expect(
          answer.output,
          'Areas check passed: 4 areas hold all 13 tracked files.\n',
        );
      },
    );

    /// The problems a failed check printed, one per line, without the
    /// summary under them.
    Future<List<String>> problemsOf(List<String> arguments) async {
      final answer = await repository.run(arguments);
      expect(answer.code, 1);
      final lines = LineSplitter.split(answer.errorOutput).toList();
      expect(lines.last, startsWith('Areas check failed: '));
      return lines.sublist(0, lines.length - 1);
    }

    test('names a tracked file in no area', () async {
      repository.trackedFiles.addAll(['notes.txt', 'lib/ui/settings.dart']);

      expect(await problemsOf(['--check']), [
        'notes.txt: in no area',
        'lib/ui/settings.dart: in no area',
      ]);
    });

    test('names an id that is not <domain>/<name>', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas.replaceFirst('platform/windows', 'app-ui/Windows'),
      );

      expect(await problemsOf(['--check']), [
        'docs/map/areas/platform.yaml: app-ui/Windows: id is not platform/<name>, '
            'lower case with hyphens',
      ]);
    });

    test('names an id used twice', () async {
      repository.write(
        'docs/map/areas/repo.yaml',
        _repoAreas + _repoAreas.split('areas:\n').last,
      );

      expect(await problemsOf(['--check']), [
        'docs/map/areas/repo.yaml: repo/tool: id already in '
            'docs/map/areas/repo.yaml',
      ]);
    });

    test('names a check with no heading in the agent flows', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas.replaceFirst(
          '[AF-03/keys]',
          '[AF-03/typing, AF-03, AF-07]',
        ),
      );

      expect(await problemsOf(['--check']), [
        'docs/map/areas/platform.yaml: platform/windows: no heading "### AF-03/typing" '
            'in docs/qa/agent-flows.md',
        'docs/map/areas/platform.yaml: platform/windows: no heading "## AF-07" '
            'in docs/qa/agent-flows.md',
      ]);
    });

    test('names a check or a checklist that is not one by its shape', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas
            .replaceFirst('[AF-03/keys]', '[Before, AF-3/keys, AF-03/Keys]')
            .replaceFirst('checklists: []', 'checklists: [Agent, UC-2]'),
      );

      expect(await problemsOf(['--check']), [
        'docs/map/areas/platform.yaml: platform/windows: check "Before" is not AF-NN '
            'or AF-NN/<section>',
        'docs/map/areas/platform.yaml: platform/windows: check "AF-3/keys" is not AF-NN '
            'or AF-NN/<section>',
        'docs/map/areas/platform.yaml: platform/windows: check "AF-03/Keys" is not '
            'AF-NN or AF-NN/<section>',
        'docs/map/areas/platform.yaml: platform/windows: checklist "Agent" is not UC-NN',
        'docs/map/areas/platform.yaml: platform/windows: checklist "UC-2" is not UC-NN',
      ]);
    });

    test('takes no line in a code block for a heading', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas.replaceFirst('AF-03/keys', 'AF-03/printed'),
      );

      expect(await problemsOf(['--check']), [
        'docs/map/areas/platform.yaml: platform/windows: no heading "### AF-03/printed" '
            'in docs/qa/agent-flows.md',
      ]);
    });

    test('names a checklist the user checklists do not have', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas.replaceFirst('checklists: []', 'checklists: [UC-03]'),
      );

      expect(await problemsOf(['--check']), [
        'docs/map/areas/platform.yaml: platform/windows: no heading "### UC-03" in '
            'docs/qa/user-checklists.md',
      ]);
    });

    test('names a path in a test command that does not exist', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas.replaceFirst(
          '      - (cd windows && dart test test/runner_test.dart)\n',
          '      - (cd windows && dart test test/runner_test.dart)\n'
              '      - (cd windows && dart test test/gone_test.dart)\n'
              '      - flutter test test/gone\n'
              '      - dart run tool/gone.dart\n'
              '      - bash tool/package/gone.sh\n',
        ),
      );

      expect(await problemsOf(['--check']), [
        'docs/map/areas/platform.yaml: platform/windows: windows/test/gone_test.dart does '
            'not exist, in "(cd windows && dart test test/gone_test.dart)"',
        'docs/map/areas/platform.yaml: platform/windows: test/gone does not exist, in '
            '"flutter test test/gone"',
        'docs/map/areas/platform.yaml: platform/windows: tool/gone.dart does not exist, '
            'in "dart run tool/gone.dart"',
        'docs/map/areas/platform.yaml: platform/windows: tool/package/gone.sh does not '
            'exist, in "bash tool/package/gone.sh"',
      ]);
    });

    test('reads no area file git does not track, as CI could not', () async {
      repository
        ..write('docs/map/areas/release.yaml', _releaseAreas)
        ..trackedFiles.add('fastlane/metadata.txt');

      expect(await problemsOf(['--check']), [
        'fastlane/metadata.txt: in no area',
        'docs/map/areas/release.yaml: not tracked by git, so CI does not read it',
      ]);
    });

    test('reads no flows or checklists git does not track', () async {
      repository.trackedFiles.removeWhere(
        (file) => file.startsWith('docs/qa/'),
      );

      expect(await problemsOf(['--check']), [
        'docs/qa/agent-flows.md: not tracked by git, so CI does not read it',
        'docs/qa/user-checklists.md: not tracked by git, so CI does not read '
            'it',
        'docs/map/areas/app-ui.yaml: app-ui/settings: no heading '
            '"### AF-06/settings" in docs/qa/agent-flows.md',
        'docs/map/areas/app-ui.yaml: app-ui/settings: no heading "### UC-02" in '
            'docs/qa/user-checklists.md',
        'docs/map/areas/app-ui.yaml: app-ui/kit: no heading "### AF-06/files" '
            'in docs/qa/agent-flows.md',
        'docs/map/areas/app-ui.yaml: app-ui/kit: no heading "### AF-03/keys" '
            'in docs/qa/agent-flows.md',
        'docs/map/areas/app-ui.yaml: app-ui/kit: no heading "### UC-02" in '
            'docs/qa/user-checklists.md',
        'docs/map/areas/app-ui.yaml: app-ui/kit: no heading "### UC-01" in '
            'docs/qa/user-checklists.md',
        'docs/map/areas/platform.yaml: platform/windows: no heading "### AF-03/keys" in '
            'docs/qa/agent-flows.md',
      ]);
    });

    test(
      'takes a file only on this disk for one that does not exist',
      () async {
        repository
          ..write('tool/untracked.dart', '')
          ..write(
            'docs/map/areas/repo.yaml',
            _repoAreas.replaceFirst('tool/areas.dart', 'tool/untracked.dart'),
          );

        expect(await problemsOf(['--check']), [
          'docs/map/areas/repo.yaml: repo/tool: tool/untracked.dart does not '
              'exist, in "dart run tool/untracked.dart --check"',
        ]);
      },
    );

    test('names a path that matches no tracked file', () async {
      repository.write(
        'docs/map/areas/platform.yaml',
        _platformAreas.replaceFirst(
          '      - windows/test/**\n',
          '      - windows/tests/**\n',
        ),
      );

      expect(await problemsOf(['--check']), [
        'windows/test/runner_test.dart: in no area',
        'docs/map/areas/platform.yaml: platform/windows: path windows/tests/** matches no '
            'tracked file',
      ]);
    });

    test('names what strays from the format', () async {
      repository
        ..write('docs/map/areas/platform.yaml', '''
domain: desktop
areas:
  - id: platform/windows
    what:
    paths: []
    tests: flutter test
  - name: platform/keys
''')
        ..write('docs/map/areas/repo.yaml', 'domain: repo\nareas: [\n');

      expect(await problemsOf(['--check']), [
        for (final file in _trackedFiles)
          if (!file.startsWith('lib/core/') &&
              !file.startsWith('lib/features/') &&
              !file.startsWith('test/core/') &&
              !file.startsWith('test/features/') &&
              !file.startsWith('test/golden/'))
            '$file: in no area',
        'docs/map/areas/platform.yaml: domain is "desktop", not "platform"',
        'docs/map/areas/platform.yaml: platform/windows: what is not one line',
        'docs/map/areas/platform.yaml: platform/windows: no paths',
        'docs/map/areas/platform.yaml: platform/windows: tests is not a list of strings',
        'docs/map/areas/platform.yaml: area 2 has no id',
        startsWith('docs/map/areas/repo.yaml: not YAML at line 3: '),
      ]);
    });

    test('is the same in JSON', () async {
      repository.trackedFiles.add('notes.txt');

      final answer = await repository.run(['--check', '--json']);

      expect(answer.code, 1);
      expect(jsonDecode(answer.output), {
        'problems': ['notes.txt: in no area'],
      });
    });
  });

  group('the paths a test command names', () {
    final cases = <String, List<String>>{
      'flutter test test/features/settings_screen_test.dart test/ui': [
        'test/features/settings_screen_test.dart',
        'test/ui',
      ],
      'flutter test --plain-name "a test.dart" test/golden/': ['test/golden'],
      'flutter test --exclude-tags "golden || native"': [],
      'dart run tool/areas.dart --check': ['tool/areas.dart'],
      '(cd windows && dart test test/runner_test.dart)': [
        'windows',
        'windows/test/runner_test.dart',
      ],
      '(cd packages/glitch_core && dart test) && flutter test test/app': [
        'packages/glitch_core',
        'test/app',
      ],
      '(cd windows && dart test ../test/tool/areas_test.dart)': [
        'windows',
        'test/tool/areas_test.dart',
      ],
      'bash tool/package/linux_appimage.sh': ['tool/package/linux_appimage.sh'],
      r'powershell -ExecutionPolicy Bypass -File tool\design\shot.ps1 -Scale 2':
          ['tool/design/shot.ps1'],
      'python tool/design/cardshot.py --output build/cards': [
        'tool/design/cardshot.py',
      ],
      '(cd tool/design && python probe_page.py)': [
        'tool/design',
        'tool/design/probe_page.py',
      ],
      'dart run slang --config slang.yaml': ['slang.yaml'],
      'dart compile exe tool/areas.dart -o build/areas': ['tool/areas.dart'],
      'curl https://example.invalid/a && flutter pub get': [],
      r'CHROME=build/chrome flutter test test/app $HOME/x': ['test/app'],
    };
    for (final MapEntry(key: command, value: paths) in cases.entries) {
      test(command, () => expect(pathsNamedBy(command), paths));
    }
  });

  group('is called wrong', () {
    final cases = <String, List<String>>{
      'with nothing': [],
      'with --json alone': ['--json'],
      'with a range and --check': ['main..work', '--check'],
      'with two ranges': ['main..work', 'main..other'],
      'with an unknown flag': ['--frobnicate'],
      'with a revision that is not a range': ['main'],
      'with --files and then --check': ['--files', 'notes.txt', '--check'],
      'with --files twice': ['--files', 'a.txt', '--files', 'b.txt'],
      'with --files and an unknown flag after its files': [
        '--files',
        'notes.txt',
        '--frobnicate',
      ],
    };
    for (final MapEntry(key: name, value: arguments) in cases.entries) {
      test(name, () async {
        final answer = await repository.run(arguments);

        expect(answer.code, 2);
        expect(
          answer.errorOutput,
          startsWith('usage: dart run tool/areas.dart'),
        );
        expect(repository.gitQuestions, isEmpty);
      });
    }
  });
}
