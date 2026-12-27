# K44 · The first run — the rules under the card
Status: approved 2026-12-03 B-0611

## What it is, and when

- The person's decision (q55, 2026-12-01, «as proposed»): at most three steps, each one skippable, shown once. The steps: Add servers, Home style, Settings mode (Standard or Advanced). No theme (it follows the system), no permissions: each is asked where it is needed (K45).
- Once means until Done on the last step, or until the steps are skipped. The app closed in the middle — the next launch starts the steps from the first again: nothing is decided yet, and a server already added stands in Add servers as its own block.
- A launch through a provider's import link (glitch://): its confirmation and K7 come first, and after Done the steps start at Home style, one of two (OM5). The import is already under way, so Add servers is not needed.
- The words on the frames are drafts until the copywriter.

## A step's page

- A screen of its own, with no header, not a sheet over the empty Home: there are several steps, each with its own content and its own height, and a sheet over a Home with the mascot and an «Add configuration» button would be saying two things at once.
- Phone: the status bar on bg; a 56 row — ← from the second step, and the system's Back does the same (#1287), the K16 step indicator (StepSegments) between two 32 slots; the step centred in the 358 column; the action at the bottom, full width, 24 above the screen's edge.
- The step's title is display, centred, and under it one line in body muted-fg. The content is the column wide: F19 rows, tiles, a choice with radios. Rejected: aligning to the left edge, as settings do — on a page with no header and no list, a title on the left and a mascot in the centre pull apart.
- One action. Add servers is Skip (secondary) until something is added, then Next (primary). Skip skips only this step and leads to Home style; the first run does not end (the person's decision, 2026-12-03); on TV the step is the only one, and its Skip finishes. On Home style and Settings mode a default is already chosen (Button, Standard), so Next keeps it and a separate skip button is not needed; on the last step it is Done. Rejected: Skip at the top right on every step (on steps 2 and 3 it does what Next does — two buttons for one action); Next on an empty Add servers (it calls onward when nothing has been done).
- The move between steps (q85, 2026-12-03) is the content changing by a 200 ms ease-out crossfade, as a step of K7's stepper (F14 «sheet step»): one system. Under Reduce motion the crossfade is 150 ms. Rejected: a shift of 24 on the axis with a crossfade (it speaks of a direction, but it is a new motion in the system); live — design/explorations/B-0611-first-run.html.

## The steps

- Add servers: the mascot at rest and not pressable, as on the empty Home (K3); F19 rows open K7: Paste link or config — step 1 with the clipboard read; Scan QR code — the F20 sheet. There is no «from another device» row: the phone receives a config from another device only by a Share code (K29), and the same scanner reads it — the row's description says so («From a provider or another device»). Rejected: a third row leading to the same scanner.
- My own servers appears with its first server. After K7, what was added stands above the rows in a block of its own: a glyph, the name, the number of servers, the green check of a done thing; the rows stay, for a second provider.
- Home style: K43's thumbnails drawn larger — ×2 on the phone and the tablet (88 × 176), ×1.75 on the desktop (140 × 98) — in the picker's large tiles (PickerTile grow), which share the column equally; under the name, a body-s muted-fg line of what a newcomer cannot yet read off the picture. The set is fixed (two or three Homes), so the tiles can stretch, unlike Settings, where the list grows (K43). Rejected: the 96 tiles from Settings (on an empty page they look forgotten); reduced frames of Home (K43: noise).
- Settings mode: the Advanced settings switch (K43) as two choices with radios in one F19 block — Standard and Advanced, one line each. Rejected: one switch on the page (half the page empty, and it is not obvious what off means).

## The shells

- Desktop: in the window, under the header, with no rail — the app is not set up yet, and there is nowhere to go. A 560 column centred; the indicator at the top of the column; at the bottom Back on the left (from the second step) and the action on the right, sized to its label. There is no camera — Add servers has one row. Home style is three Homes, with Table.
- Tablet: the phone's page in a 480 column centred on the screen, at a finger's density; Home style uses the phone's thumbnails, as in the tablet's Settings (K43).
- TV: one step — Add servers, so no indicator. It is the link screen K34 (TV19), already listening for the code: in the band, the logo where the back button stands, the title, and Skip at the end; on the left the typing device's step and Other ways (TV18's ways), on the right the code. The focus is on Other ways: someone with the phone in hand scans and presses no key. Rejected: the ways screen TV18 first (an extra step before the fastest path).

- TV is one step, servers from the phone (q86, 2026-12-03): K43 left the TV with no Advanced settings and one Home, so neither Home style nor Settings mode is asked there.
- The Home style thumbnails' captions and Standard's description are drafts in English; the copywriter writes the locales.

## The TV once something is in (approved 2026-12-23 #982)

- On the TV the first run ends with the first server, whether a phone, a file, a typed link or a provider's import link brought it. Done and Back on «Subscription added» (TV84) open Home, which is what TV84 already says; a server of the user's own opens Home from Add, with the toast (TV178). Closed before Done, the next launch opens Home too.
- Home then opens with the new subscription's list open under the shelf and the D-pad on Connect (TV177): its name and its servers are the answer to «is it in», and OK is the next thing to do. Rejected: the Auto tile open, as on a Home nobody has chosen on — one row and an empty half, and the subscription only a tile.
- A second subscription is the shelf's +: → → from Connect, then OK twice to the code. Rejected: Add another beside Done on TV84 — it shows once, and the place that stays for good is on the next screen.
- Rejected: the first run's screen staying and saying what is in, with its check and Done — a big QR code still asks for what has just been done, and Home comes one screen later for everyone.
- Rejected: Connect in place of Done on TV84 — it would bring the VPN disclosure up over a summary, and hide the Home where Connect lives.
- The band names the page it goes back to (K32): Add servers until a server is in (TV176, TV189), Home after.
- A subscription with no servers does not end the first run: kept after a failed fetch, or come empty (TV84 then reads Servers 0 and its Done comes here). It stands over the step with why it has none, and Update in focus (TV194); the code listens for another, and Skip leads to Home. Rejected: Home at once — with no server anywhere it reads «No servers» and does not show the subscription.
- On every shell a subscription that is in with no servers says why in its row, in place of a check, with Update at its end (OM26, OS4, TV194); Next goes on, and Home says the same (K3, «A subscription with no servers»).
- No new words: every label is one the app has.
