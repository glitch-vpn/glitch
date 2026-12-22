# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Tells ci.yml whether a change can break the code: prints code=false when every path it touches is a design page or a
# document, else code=true. In doubt it answers true.
#   python -I tool/ci_scope.py                reads the change from the workflow's event
#   python -I tool/ci_scope.py <base> <head>  asks about two commits

import os
import subprocess
import sys

# No Flutter test, generator or build reads these, so a change held to them leaves the code and its images as they were.
# What does read them runs on every change.
PAGES_AND_DOCUMENTS = ('design/', 'docs/', '.claude/', '.codex/', 'tool/design/')


def touches_code(path):
    if path.endswith('.dart'):
        return True
    if path.startswith(PAGES_AND_DOCUMENTS):
        return False
    # A Markdown file is a document at the root only: under assets/ and the like it ships.
    return '/' in path or not path.endswith('.md')


def git(*arguments):
    return subprocess.run(['git', *arguments], check=True, capture_output=True, text=True, encoding='utf-8').stdout


def changed_paths(base, head):
    # Without rename detection a file that moves out of the code is also listed where it was.
    return git('diff', '--name-only', '--no-renames', '-z', base, head).split('\0')[:-1]


def event_base(event):
    """The commit the checked-out HEAD is compared with, or None where everything runs."""
    if event == 'pull_request':
        # HEAD is the merge of the pull request into its base, so its first parent is that base.
        git('rev-parse', '--verify', '--quiet', 'HEAD^2')
        return 'HEAD^1'
    if event == 'merge_group':
        # main, not the group's base_sha: the groups queued ahead are in this tree too, and their code with them.
        git('fetch', '--no-tags', '--depth=1', 'origin', 'main')
        return 'FETCH_HEAD'
    return None


def needs_full_run(base, head):
    paths = changed_paths(base, head)
    for path in paths:
        print(path, file=sys.stderr)
    return not paths or any(map(touches_code, paths))


def main(arguments):
    try:
        if arguments:
            base, head = arguments
        else:
            base, head = event_base(os.environ.get('GITHUB_EVENT_NAME')), 'HEAD'
        code = base is None or needs_full_run(base, head)
    except subprocess.CalledProcessError as error:
        print(f'{error}: {error.stderr}', file=sys.stderr)
        code = True
    sys.stdout.reconfigure(newline='\n')
    print(f'code={str(code).lower()}')


if __name__ == '__main__':
    main(sys.argv[1:])
