# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# What the Python design tools share: the repository's folders, the Chrome to
# run, the lock that keeps one headless Chrome at a time, and where output goes.

import contextlib
import os
import shutil
import subprocess
import sys
import tempfile
import uuid

TOOL = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(TOOL))
DESIGN = os.path.join(REPO, 'design')

# The same name shot.ps1 and live-shot.ps1 take, so every tool waits for the others.
MUTEX = 'Local\\xp-headless-chrome'


def find_chrome():
    named = os.environ.get('CHROME')
    if named:
        if os.path.isfile(named):
            return named
        raise SystemExit(f'CHROME names {named}, which is not a file')
    candidates = []
    if sys.platform == 'win32':
        for base in ('ProgramFiles', 'ProgramFiles(x86)', 'LOCALAPPDATA'):
            if os.environ.get(base):
                candidates.append(os.path.join(os.environ[base], 'Google', 'Chrome', 'Application', 'chrome.exe'))
    elif sys.platform == 'darwin':
        candidates.append('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome')
    else:
        candidates += [shutil.which(name) for name in ('google-chrome', 'google-chrome-stable', 'chromium')]
    for candidate in candidates:
        if candidate and os.path.isfile(candidate):
            return candidate
    raise SystemExit('No Chrome found: set CHROME to the browser executable')


@contextlib.contextmanager
def chrome_lock():
    if sys.platform != 'win32':
        import fcntl
        with open(os.path.join(tempfile.gettempdir(), 'xp-headless-chrome.lock'), 'w') as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            yield
        return
    import ctypes
    kernel32 = ctypes.WinDLL('kernel32', use_last_error=True)
    kernel32.CreateMutexW.restype = ctypes.c_void_p
    kernel32.WaitForSingleObject.argtypes = (ctypes.c_void_p, ctypes.c_uint32)
    kernel32.ReleaseMutex.argtypes = (ctypes.c_void_p,)
    kernel32.CloseHandle.argtypes = (ctypes.c_void_p,)
    handle = kernel32.CreateMutexW(None, False, MUTEX)
    if not handle:
        raise SystemExit(f'Could not open the {MUTEX} mutex')
    try:
        # WAIT_ABANDONED (0x80) hands the mutex over just as WAIT_OBJECT_0 does.
        if kernel32.WaitForSingleObject(handle, 0xFFFFFFFF) not in (0, 0x80):
            raise SystemExit(f'Could not take the {MUTEX} mutex')
        try:
            yield
        finally:
            kernel32.ReleaseMutex(handle)
    finally:
        kernel32.CloseHandle(handle)


def run_headless(arguments, timeout):
    """Runs one headless Chrome under the lock, in a profile of its own."""
    profile = os.path.join(tempfile.gettempdir(), 'xp-chrome-' + uuid.uuid4().hex)
    # Extensions the machine's registry lists install into every fresh profile, and a Chrome that exits
    # after one render leaves their unpacked copies in the temp folder, gigabytes a day under steady use.
    # shot.ps1 and live-shot.ps1 pass the same flag.
    command = [find_chrome(), '--headless=new', '--disable-gpu', '--no-first-run', '--disable-extensions',
               '--allow-file-access-from-files', '--user-data-dir=' + profile, *arguments]
    try:
        with chrome_lock():
            return subprocess.run(command, capture_output=True, timeout=timeout)
    finally:
        shutil.rmtree(profile, ignore_errors=True)


def output_dir(named=None):
    folder = named or os.path.join(tempfile.gettempdir(), 'glitch-design-shots')
    os.makedirs(folder, exist_ok=True)
    return os.path.abspath(folder)


def file_url(path):
    return 'file:///' + os.path.abspath(path).replace(os.sep, '/').lstrip('/')


def with_base(source, folder):
    """The page's text with a <base> pointing at [folder], so a copy elsewhere still finds its files."""
    return source.replace('<head>', '<head>\n<base href="' + file_url(folder) + '/">', 1)
