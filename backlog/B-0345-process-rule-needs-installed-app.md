# B-0345: A process rule can be picked only from installed apps

Domain: app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-05, the Windows walk of B-0331 (qa), oss at 91d41393
Related: B-0341
Milestone: B-0401 (M9)

## What happens

On Windows the rule table's «Select process» lists installed apps only; a tool with no installed-app entry
(`curl.exe`, a portable app) answers «No apps found», and the rule can be written only through the text
view as `process:curl.exe`.

## What should happen

The picker also takes an executable's name typed in, or one chosen from a running process or a file.

## How to see it

Windows, Settings → Routing (advanced), a group's table, type `process` → Select process → search
`curl.exe`.

## Notes

Needs a design decision on the picker (frame) and copy.

## Done

The rebased 246f342d (running processes on Windows through `dart:ffi` — `EnumProcesses`,
`QueryFullProcessImageNameW`, the file description from `version.dll` — on a short-lived isolate; 26–40 ms
warm, about 5 s on a cold disk cache) and 82a444f5 (the three process pickers: Installed | Running, «Use
<name>», «Browse…» through `file_selector`, a held name first; only the exe name stored; Android unchanged).
Not walked on Windows: the file dialog, real icons, the cold start.
