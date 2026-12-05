# B-0661: A second launch cannot reach the first on a FAT32 or exFAT volume

Domain: platform
Kind: defect
Weight: cosmetic
Found: 2026-12-05, the Windows tray's third review (Gemini), `windows/runner/win32_window.cpp:21-38`
Related: B-0147, B-0150

## What happens
The single-instance forward keys the window class on the executable's `FileIdInfo`, which FAT32 and exFAT do not
support; the code then falls back to a class name per process ID, so a second launch or a deep link no longer finds
the running window and opens a second instance instead of restoring the first.

## What should happen
A second launch reaches the first on every volume the app can be installed on.

## Notes
Rare: the installer puts the app under Program Files on the system volume. A fallback that does not depend on the
file system (the executable's normalised path hashed, or the install's own ID) would cover a portable copy on a USB
drive.
