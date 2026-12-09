# B-0685: Present the repository to an outside reader

Domain: repo, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-12-08, the person («Readme написать, оформить его по красоте, с баннером»)
Related: B-0684, B-0647, B-0686, B-0687

## What happens
`README.md` describes the proprietary client this one grew out of: its API protection, its DNS TXT scheme, its
obfuscated secrets, its Microsoft Store and Google Play builds. There is no CONTRIBUTING or SECURITY.md, the issue
templates predate the decisions of B-0684, and the product names its source as `github.com/glitch-vpn/glitch-client`.

## What should happen
On oss, before B-0684's rewrite:
- `README.md` for someone who lands on the repository. It has a banner (dark and light through `<picture>`), badges
  (CI, licence, platforms, the community chat), the client in one paragraph, what it does, screenshots of the phone,
  the desktop and the TV, where to get it, how to build it from source, where the rules live (AGENTS.md, `docs/map/`),
  how to contribute, how to report a vulnerability, the licence (MPL-2.0 sources; the shipped binary is a GPL-3.0
  combined work) and the engines it is built on. It describes the finished client in the present tense (AGENTS.md,
  *How copy reads*).
- The banner and GitHub's social preview (1280×640) are drawn on the design pages by the `designer` and exported as
  PNG. The screenshots show built frames only, with made-up servers.
- `CONTRIBUTING.md`, `SECURITY.md` (GitHub's private vulnerability reporting) and `.github/ISSUE_TEMPLATE/` as B-0684
  decided: the bug template asks for the version, the platform and the log, and forbids a subscription link or a
  config; questions go to the community chat.
- `glitch-vpn/glitch-client` becomes `glitch-vpn/glitch` wherever the product or the rules name it: About ›
  Open-source licences (`licence_catalogue_provider.dart`), the update check's release path (`release_manifest.dart`)
  and AGENTS.md's hard rule. `glitch-client` has no release, so no installed build loses its updates.

## Notes
The person also plans a Telegram community for support and news (2026-12-08); its shape is asked on the questions
page, and its link goes into the README and the issue templates.

## Decision, 2026-12-08 (the person, q139–q143)
- **Telegram is one supergroup with topics**: News (only admins post), Help, Bugs, Ideas, General. Weighed: right for one
  person; one place to moderate and one link, against a channel and a group. A reader who wants only releases mutes
  every topic but News, and a channel can be added later without anyone moving.
- **News goes out in English and Russian, and help is given in either.** Weighed: right; one group keeps support in one
  place for its only admin, and the README stays English (AGENTS.md).
- **The app links the group from About** (B-0687, before v1). Weighed: right; clients of this kind show their community
  there, and the app only hands the address to the system on a tap, as it does the documentation.
- **The banner and the social preview are redrawn** (K52). The person rejected all three taglines and the platform
  list: «no account» means nothing for a client, which has none; «local-first» and «every screen» say nothing a reader
  can check; a list of platforms locks the banner while Linux, macOS and iOS are coming. The client is a VPN client and
  says so, no more. The logo reads best as in C; B's desktop window is too round and presses on its content; the
  mascot is never drawn without its mask. Weighed: right; the rule now stands in AGENTS.md, *How copy reads*, and
  `docs/map/design.md`, *The mascot*. The coordinator passed the taglines on unweighed and recommended one.

## Decision, 2026-12-08 (the person, q147–q148, round 2)
- **The README banner and the social preview are variant 2: the wordmark beside the masked mascot, with «VPN client»
  under the wordmark.** The dog is idle, not connecting, and its visor is empty: no word, no loader bars. The wordmark is
  the very frame of variant 1 in every image; round 2 drew variant 3 with another, which the coordinator passed on
  unnoticed. Variants 1 and 3 go, and with 3 the `allowance` it added to K4's status bar.
  Weighed: right; the idle dog is the mascot at rest, the bars show an action the banner does not lead to, and a word
  turns the banner into a button. An empty visor is a form the app never draws, so it is allowed in brand images only
  (`docs/map/design.md`, *The mascot*).

## Decision, 2026-12-08 (the person, q149, round 3)
- **Round 3 is rejected as dull: «нужно что-то интересней».** The next round explores directions before any is finished:
  four that differ, at least two animated, drawn rough, for the person to pick one to finish.
  Weighed: right; the wordmark and the mascot side by side are a business card, and the two things this client has that
  others do not, the moving glitch and the visor, stand still on it. GitHub shows animated images in a README (SVG with
  CSS animation, GIF, WebP), so motion costs file size (kept to about 2 MB), a still frame for the link preview, which
  Telegram and X do not animate, and a still for readers who turned motion off.

## Decision, 2026-12-08 (the person, round 4)
- **All four directions were one idea, the wordmark beside the mascot, and the person called it out: the banner was
  never looked at from another angle.** The coordinator's seeds for round 4 put the mascot in three of four. Round 5
  explores angles the mascot does not lead: the wordmark as the whole image, the app itself, what the client does
  (made-up config links glitching into the wordmark, or traffic's path), the brand's glitch as texture, and no banner
  at all (icon, name, badges and a strip of screenshots, as Hiddify and v2rayNG do). The mascot appears in one at most.
  Weighed: right; the brief, not the designer, narrowed the search.

## Decision, 2026-12-08 (the person, q151, round 5)
- **The banner is angle 3: made-up config links running behind the wordmark, the screenshots in a block of their own
  below it.** Changes for the finished banner: a livelier stretch of the wordmark's glitch (the recorded one is dull);
  the slices must not stop at the plate behind the wordmark; the plate becomes an overlay across the whole banner with
  the same moving links under it. The screenshots block draws each screen in its device's frame with space between
  them, and the app icon is drawn from its vector at size, not scaled up. The made-up provider is «Example VPN», as the
  links use `example.net`. Angle 5 stays the fallback; angles 2 and 4 go.
  Weighed: right on each point; a plate that cuts the glitch reads as a fault, a full overlay lets the links cross the
  whole banner while keeping the wordmark legible, and three screens without frames or space read as one image.

## Decision, 2026-12-08 (the person, q152)
- **K52 is approved as round 6 drew it**: the config-links banner (dark and light, animated with a still for motion
  off), the screenshots block in device frames, and the social preview. Weighed: right; it says what the client is
  without a word, as no client of this kind does, and every point of q151 is met. The shared status bar's new
  `allowance` value defaults to the exact values it replaced, so SS1, SM1 and their siblings draw as before (checked in
  the diff).
- **The screenshots show a different Home on each device** (the person asked why every one showed Power Comet): the
  phone the default Button Home with the Glitch Dog (SM33), the desktop the List Home (LS2), the TV Power Comet
  (TV89). Round 6 showed Power Comet everywhere because round 5's brief kept the mascot out of the banner's idea and
  the screenshots followed it. Weighed: right; the screenshots show the app as people will see it, and three Homes at
  once say there is a choice. The screenshots specimen stays a proposal until the person answers q153.
- **The screenshots block is approved** (q153): SM33, LS2 and TV89, one Home a device. Weighed: right; it shows the three
  Homes the app has as people will see them.

## Decision, 2026-12-08 (the person, the README's features)
- **The person names the features; the README carries no section until they do.** Two drafts listed what the code does,
  as same-shaped sentences and then as labels, and the person rejected both as padded and as reading like a model's
  text; «Supports Remnawave subscriptions» is the kind of line they want. Clash YAML is out until a walk confirms it,
  and xray JSON is not built (B-0178). Weighed: right; a reader looks for the few things that set a client's reach —
  the panels it reads, the protocols — and an inventory buries them. The rule is in AGENTS.md, *How copy reads*.

## Decision, 2026-12-08 (the person, q154)
- **The README is approved**: the banner, «Glitch is a VPN client.», the screenshots, the person's features as plain
  lines (protocols, Remnawave subscriptions, logs and the Routing Inspector, three Home layouts, two routing modes,
  diagnostics for chosen groups, provider announcements with push and no Firebase, disguise as another app, no
  telemetry), Download, Build from source, Contributing, Security, a Licence section that names `libglitchcore`, and
  Acknowledgements to the upstream projects. No engine is named outside the acknowledgements and the licence: which
  engines carry a protocol is the core's and differs by platform. Weighed: right; every line is one the person chose
  or a fact a reader needs, with no adjective about the client. It lands with B-0689's branch, whose golden pass it
  needs.

## Done
The README with its banner (dark, light and still) and the screens, CONTRIBUTING, SECURITY and the issue forms were
merged before the move; this pull request adds the social preview, exported from K52 as
`docs/assets/readme/social-preview.png` (1280 × 640, dark, still). GitHub has no API for the social preview: the
person uploads the picture in the repository's settings.
