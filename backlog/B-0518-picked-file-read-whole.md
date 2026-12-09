# B-0518: A picked file is read whole into memory before its size is checked

Domain: platform, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the review of B-0469 slice 10 (`lib/core/utils/picked_text_file.dart`)
Related: B-0469

## What happens

On Android, `file_selector_android` 0.5.2+11 (`FileSelectorApiImpl.toFileResponse`) allocates
`new byte[size]` and reads the whole picked file before Dart sees it, and catches only `IOException`.
The app's `maximumPayloadBytes` check runs only after that, so a large file picked by mistake is read
whole: on the TV stick, with 1 GB of RAM, an out-of-memory error would end the app. The TV's Import from
file and Routing's New group from file both go through it.

## What should happen

A file over the app's ceiling is refused before it is read, on every platform.

## How to see it

On the stick, Add configuration › Import from file, pick a file of a few hundred MB (the picker offers
text types only since slice 10, which makes this less likely, not impossible).

## Evidence

The reviewer read the plugin's source at the locked version; not run on the device.

## Notes

Options: a picker path that hands a content URI and lets the app read with a bound (a small platform
method, or another package whose licence is checked first), or a change to the plugin upstream.

## Done

bd5303e1, a8401821. On Android the app picks through its own `openDocument` on the documents channel:
only a `content` URI from another app, refused over the limit by its reported size, otherwise read to
the limit plus one with a 15 s silence timeout and a 60 s deadline; on Windows the file is opened once
and read to the limit plus one. Walked on the phone: a 315 MB file refused with no crash, a small profile
accepted. A security review found the Windows read raceable and four smaller gaps; all are closed. The
whole suite passed at the merge (7197 tests). The last Kotlin tidy (two refusals merged into one
condition) was built but not re-walked.

## Cost

Three builder runs, two security reviews and three phone walks.
