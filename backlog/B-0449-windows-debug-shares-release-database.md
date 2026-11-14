# B-0449: A Windows debug build migrates the installed app's database

Domain: platform, data
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the M9 walks (B-0401); `.claude/skills/windows-host/SKILL.md`, *Running the app*
Related: B-0436

## What happens

A Windows debug build keeps its data in the same folder as an installed release
(`%APPDATA%\app.glitch.vpn\Glitch\glitch.db`). Every walk on a newer schema migrates the installed
app's database forward: B-0436's schema 35 ran against it on 2026-11-14, and schemas 32 to 34 did before.
A release built before that schema then opens a database newer than it knows, and a walk's change to a
setting or a rule lands in the person's own app.

## What should happen

A debug build keeps its own data folder on Windows, as the Android debug build keeps its own package
(`app.glitch.vpn.debug`), so a walk never touches the installed app's database.

## How to see it

Install a release, run `flutter run -d windows` on a commit with a newer `schemaVersion`, then open the
release.

## Evidence

The walk at 63e117b8 noted `glitch.db` written at schema 35 after that commit; the installed app is from
5 Nov 2026.

## Notes

The windows-host skill's rule — put back every change, make none that cannot be put back — cannot cover
a schema migration. The data folder comes from the app's support directory on Windows; a debug suffix
there mirrors Android's. Whether the person's installed app still opens its database today is not
checked (it is theirs to start).

The person, 2026-11-14: not urgent; take it before the release (pre-release, with M12).
