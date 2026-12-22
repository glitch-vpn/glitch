# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCOPE = Path(__file__).with_name('ci_scope.py')


class ScopeTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory(ignore_cleanup_errors=True)
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)
        self.git('init', '--quiet')
        self.base = self.commit(write=['lib/a.dart', 'README.md', '.github/workflows/ci.yml'])

    def git(self, *arguments):
        identity = ['-c', 'user.name=t', '-c', 'user.email=t@example.invalid', '-c', 'commit.gpgsign=false']
        return subprocess.run(['git', *identity, *arguments], cwd=self.root, check=True, capture_output=True,
                              text=True).stdout.strip()

    def commit(self, write=(), move=(), remove=()):
        for path in write:
            file = self.root / path
            file.parent.mkdir(parents=True, exist_ok=True)
            with file.open('a') as content:
                content.write(path + '\n')
        for source, target in move:
            (self.root / target).parent.mkdir(parents=True, exist_ok=True)
            self.git('mv', source, target)
        for path in remove:
            self.git('rm', '--quiet', path)
        self.git('add', '--all')
        self.git('commit', '--quiet', '--message', 'change')
        return self.git('rev-parse', 'HEAD')

    def scope(self, *arguments, event=None):
        environment = dict(os.environ, GITHUB_EVENT_NAME=event or '')
        return subprocess.run([sys.executable, '-I', str(SCOPE), *arguments], cwd=self.root, env=environment,
                              check=True, capture_output=True, text=True).stdout.strip()

    def test_pages_and_documents_alone_are_not_code(self):
        head = self.commit(write=['design/a.jsx', 'docs/map/a.md', '.claude/agents/a.md', 'README.md',
                                  'tool/design/a.py'])
        self.assertEqual(self.scope(self.base, head), 'code=false')

    def test_one_path_of_code_among_documents_is_code(self):
        for path in ['lib/a.dart', 'assets/a.md', 'releases/1.0.0.json', 'LICENSE', '.github/workflows/ci.yml',
                     'docs/a.dart', 'tool/ci_scope.py']:
            with self.subTest(path):
                before = self.git('rev-parse', 'HEAD')
                head = self.commit(write=['design/a.jsx', path])
                self.assertEqual(self.scope(before, head), 'code=true')

    def test_a_file_that_leaves_the_code_is_code(self):
        head = self.commit(move=[('lib/a.dart', 'docs/a.txt')])
        self.assertEqual(self.scope(self.base, head), 'code=true')

    def test_a_removed_file_is_code(self):
        head = self.commit(remove=['lib/a.dart'])
        self.assertEqual(self.scope(self.base, head), 'code=true')

    def test_in_doubt_it_is_code(self):
        self.assertEqual(self.scope(self.base, self.base), 'code=true')
        self.assertEqual(self.scope('0' * 40, self.base), 'code=true')
        self.assertEqual(self.scope(event='push'), 'code=true')
        self.commit(write=['docs/a.md'])
        # A pull request's checkout that is no merge commit.
        self.assertEqual(self.scope(event='pull_request'), 'code=true')

    def test_a_pull_request_is_compared_whole(self):
        self.git('checkout', '--quiet', '-b', 'topic')
        self.commit(write=['lib/b.dart'])
        self.commit(write=['docs/a.md'])
        self.git('checkout', '--quiet', '--detach', self.base)
        self.git('merge', '--quiet', '--no-ff', '--no-edit', 'topic')
        self.assertEqual(self.scope(event='pull_request'), 'code=true')

    def test_a_group_holds_the_code_queued_ahead_of_it(self):
        self.git('branch', '--quiet', '-M', 'main')
        self.git('remote', 'add', 'origin', str(self.root))
        self.git('checkout', '--quiet', '-b', 'queue')
        self.commit(write=['lib/b.dart'])
        self.commit(write=['docs/a.md'])
        self.assertEqual(self.scope(event='merge_group'), 'code=true')
        self.git('checkout', '--quiet', '-B', 'queue', 'main')
        self.commit(write=['docs/a.md'])
        self.assertEqual(self.scope(event='merge_group'), 'code=false')


if __name__ == '__main__':
    unittest.main()
