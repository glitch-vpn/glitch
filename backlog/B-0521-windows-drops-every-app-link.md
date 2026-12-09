# B-0521: Windows drops every glitchvpn:// link

Domain: platform
Kind: defect
Weight: blocks a release
Found: 2026-11-19, the security review of B-0473 part 2a, `windows/runner/flutter_window.cpp:33`
Related: B-0473

## What happens

The Windows runner registers the link channel as `app.glitch.vpn/links`
(`windows/runner/flutter_window.cpp:33`, named so in `flutter_window.h:39`), while Dart listens on
`io.github.glitchvpn/links` (`lib/app/os_link_source.dart:31`). Since the package id moved
(da445e67) neither the link Windows starts the app with nor a second instance's link reaches Dart: a
subscription link from a browser, a routing link and the device link all do nothing on Windows.

## What should happen

Every copy of the channel's name is `io.github.glitchvpn/links`, and each copy names the others.

## How to see it

On Windows, with the installed app: open a `glitchvpn://` link from a browser.

## Notes

Android's copy (`MainActivity.kt`) is right.

## Done

The runner registers `io.github.glitchvpn/links`, and the three copies (the runner, `os_link_source.dart`,
`MainActivity.kt`) name each other. The Windows debug build compiles; not yet walked live with a link
opened from outside, which the next Windows walk takes.

2026-11-23, walked on Windows (oss c4fc616d): the debug app started with a made-up `glitchvpn://import/…`
link opened Add configuration with that server; a second launch with the same link while it ran handed it
to the running window.
