# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

import os
import subprocess
import sys


def tracked_tests():
    paths = subprocess.check_output(['git', 'ls-files', '-z', '--', 'test/*_test.dart'])
    return paths.decode('utf-8').split('\0')[:-1]


def job_for(path):
    if path.startswith(('test/golden/', 'test/engines/')):
        return None  # ci.yml runs these directories with their own setup.
    if path in ('test/data/db/key_protection_test.dart', 'test/data/db/database_key_test.dart'):
        return 'keys'
    if path.startswith('test/features/'):
        return 'features'
    return 'other'


def tests_for(job, files):
    selected = [path for path in files if job_for(path) == job]
    if not selected:
        raise ValueError(f'No tests for {job}')
    return selected


if __name__ == '__main__':
    job, = sys.argv[1:]
    flutter = 'flutter.bat' if os.name == 'nt' else 'flutter'
    sys.exit(subprocess.call([flutter, 'test', '--concurrency=4', *tests_for(job, tracked_tests())]))
