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
