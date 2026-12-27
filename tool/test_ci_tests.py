# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from pathlib import Path
import unittest

from ci_tests import tests_for, tracked_tests


class TestDivision(unittest.TestCase):
    def test_every_suite_has_one_job(self):
        files = tracked_tests()
        assigned = [path for job in ('features', 'other', 'keys') for path in tests_for(job, files)]
        # These two directories go straight to Flutter in ci.yml.
        for directory in ('test/golden', 'test/engines'):
            assigned.extend(path.as_posix() for path in Path(directory).rglob('*_test.dart'))
        self.assertCountEqual(assigned, [path.as_posix() for path in Path('test').rglob('*_test.dart')])
        self.assertCountEqual(tests_for('keys', files), [
            'test/data/db/key_protection_test.dart',
            'test/data/db/database_key_test.dart',
        ])

    def test_new_files_follow_their_directory_or_run_with_analysis(self):
        feature = 'test/features/new/a_test.dart'
        other = ['test/new/b_test.dart', 'test/root_test.dart', 'test/features_extra/c_test.dart',
                 'test/data/db/another_test.dart', 'test/support/with spaces_test.dart']
        files = [feature, *other, 'test/golden/new_test.dart', 'test/engines/new_test.dart']
        self.assertEqual(tests_for('features', files), [feature])
        self.assertEqual(tests_for('other', files), other)

    def test_an_empty_selection_cannot_start_the_whole_suite(self):
        with self.assertRaises(ValueError):
            tests_for('features', ['test/root_test.dart'])


if __name__ == '__main__':
    unittest.main()
