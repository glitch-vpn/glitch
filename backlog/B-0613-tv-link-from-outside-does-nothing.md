# B-0613: A glitchvpn:// link sent to the stick shows nothing

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-12-01, the qa walk of B-0608 on the stick
Related: B-0469

## What happens

On the stick, `adb shell am start` with a `glitchvpn://add/…` link (unreadable, encrypted, or a broken
vless) reaches the running activity («delivered to currently running top-most instance»), but no toast
and no screen follows, not even after a toast that held the D-pad closes. Not yet checked against an
older build, and not checked with a well-formed link.

## What should happen

A link from outside on the TV opens what it opens on the phone, or says why it cannot.

## How to see it

The stick, the app on Home: `adb -s 26919800005961273 shell am start -a android.intent.action.VIEW -d
'glitchvpn://add/<link>' io.github.glitchvpn.debug`.

## Notes

Check a well-formed link first, then the refusals; `test/app/tv_incoming_link_test.dart` covers the
TV's path in tests.

## Card
Goal: A glitchvpn:// link sent to the TV while the app runs opens what it opens on the phone — the add
with its result — or says in a toast why it cannot, as the phone does.
Out of scope: links on the phone and Windows, which work; a change to what a link may add.
Domains: app-ui — the TV's handling of a link from outside (`test/app/tv_incoming_link_test.dart`
covers it in tests); platform — the Android intent reaching a running activity, if the cause is there.
Contract: none. One mechanism: the TV takes the path the phone takes for a link from outside; a TV
path of its own is a finding.
Design: K34 (TV link) and the toast as B-0608 left it on the TV; nothing new is drawn.
Copy: none.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: the cause is named and reproduced on the stick before the fix — a well-formed made-up link
first, then an unreadable one; a test that fails without the fix; `flutter analyze` clean, areas
`--check` and the area tests pass; on the stick, a made-up well-formed link opens the add and an
unreadable one shows its refusal toast (seen through Marionette's screenshots). The made-up server it
adds is deleted after.
Base: oss at 0082d7ae1

## Done
The cause was B-0612, already fixed on the base (97a6025ed): with system animations off, a toast's
countdown ran at about 5 % of its time, so every timed toast left at once. The stick's walk had
animations off. cc7dd3708 and 599f69361 add the TV's tests with animations off, which fail without that
fix. On the stick, before and after, at animation scale 0 and 1: a well-formed link opens the add, an
unreadable one shows its refusal, and an add already in the group says «Уже в группе: 1».

## Cost
- fullstack, Sonnet, the type's effort, both cards in one run: 219k tokens, 122 tool calls, 26 min,
  with a walk on the stick. The coordinator read the diff whole (tests only); no blocking findings.
  Whole suite at the merge: 7497 passed.
