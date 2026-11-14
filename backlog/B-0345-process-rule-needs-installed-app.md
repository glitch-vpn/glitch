# B-0345: A process rule can be picked only from installed apps

Domain: app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-05, the Windows walk of B-0331 (qa), oss at 2ba7c063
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
