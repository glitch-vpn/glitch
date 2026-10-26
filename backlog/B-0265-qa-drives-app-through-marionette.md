# B-0265: QA drives the app through its widgets, not through screen coordinates

Domain: tooling, platform
Kind: idea
Weight: gets in the way
Found: 2026-10-26, the person, on how the QA agent walks the app
Related: B-0256
Milestone: none

## What happens

The QA agent and the coordinator walk the app on the phone by screenshot, reading coordinates off the
image and pressing them with `adb shell input tap` (`android-device` skill). Every step is a
screenshot round trip, a coordinate breaks when anything covers the control (another app's floating
window did on 2026-10-26), text cannot be typed into a field reliably, and the Windows app has no
driver at all.

## What should happen

A trial of Marionette (LeanCode's `marionette_flutter` and its CLI/MCP, Apache-2.0): the agent reads
the app's interactive elements as text and taps, types and scrolls by text or key, on the phone and on
Windows. It runs only in a debug run the agent starts, through an entrypoint outside `lib/` with the
package as a dev dependency, so no release build carries it. System surfaces (VPN consent, the
installer, notifications, the tray, UAC) stay on adb and screenshots.

The trial walks one flow of `docs/qa/agent-flows.md` both ways and compares steps and tokens; if it
holds, the `android-device` skill, a Windows counterpart and the `qa` agent are rewritten around it.
