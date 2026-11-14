# B-0401: M9: The interface is finished, the way the pages draw it

Domain: app-ui, copy, design, vpn, data
Kind: idea
Weight: blocks a release
Found: 2026-11-14, the person
Related: B-0075

## Goal

Every screen of v1 is the one the pages draw, with no rough edge a user meets in daily use, before the app
learns to live on its machine (M11: tray, start at sign-in). The person: the interface is not finished, so
autostart and the like wait.

## Done when

Every card below is closed; the goldens of each screen it moves are read once; the changes that move the
interface are on the pages first.

## Cards

- B-0395 The advanced servers table jumps a provider to the top when one of its servers is picked (K12)
- B-0396 Done on the add-subscription stepper's last step turns a brand-red fill (AS6)
- B-0397 The add-subscription stepper's last step shows two scrollbars (AS6)
- B-0398 A routing group shows, and a user's group chooses, the servers it applies to (K16)
- B-0399 Share opens a sheet where the user chooses to hide app names (K23–K25)
- B-0400 About names the core's own version beside the engines' (K20)
- B-0402 A mihomo dial warning carries an app name past the redactor
- B-0404 The advanced window's About block sits left of centre
- B-0405 Four table heads upper-case their own text
- B-0406 Tab never reaches the servers table's rows past the lazy list's edge
- B-0407 The config field's fold chevron has no label a screen reader can say
- B-0409 The overline renders differently under the Windows platform theme
- B-0411 The phone chooses its engine in Advanced
- B-0413 Leaving Advanced resets the engine to Auto
- B-0414 The Inspector's share preview numbers drift when an entry wraps
- B-0415 A pasted config that does not parse is called a link
- B-0416 The keyboard covers Cancel and Save under the rules' text editor on the phone
- B-0417 «Supported formats» stays dimmed after a fold is opened — not confirmed
- B-0418 The servers table's search field sits between the groups in the Tab order
- B-0419 A selected server row looks the same as a hovered one
- B-0420 The empty Check address field ends 8 px short of the controls beside it
- B-0421 The ping address is named for pings and set in a sheet or drawer
- B-0422 Share with nothing to share throws
- B-0423 The engine's segments do not say which one is chosen
- B-0424 The user's own servers are named one way on the home and another in «Applies to»
- B-0425 A balancer's strategy is chosen in a sheet or drawer
- B-0426 The chosen rule type is marked in green, and its frame is no longer cut
- B-0427 The phone's rule form loses its rule when Route to or the app picker opens
- B-0428 A grey bar shows behind the toast's top edge in the light themes — not confirmed
- B-0429 The Routing Inspector filters its records by outcome
- B-0430 The Info screen's time and traffic counters race through a backlog after a return
- B-0391 The probe address is the user's setting (K15; the core and the plugin take it)
- B-0393 A reconnect asked from outside the home drops its failure
- B-0385 The subscription summary's buttons are secondary where K11 draws ghost icon buttons
- B-0386 The phone's routing screen goldens draw the settings home
- B-0384 A rule for a system app or one past the first 200 shows its package name
- B-0360 A long pasted config has no height cap with «Show all N lines»
- B-0339 The add-config field grows then scrolls, with line numbers and highlighting
- B-0403 The config field folds JSON and YAML blocks
- B-0432 On the desktop, a rule is added and edited in a drawer
- B-0434 The desktop's settings pages are laid out unlike each other and unlike the phone
- B-0435 The desktop header's logo touches its edges
- B-0436 The advanced servers table's columns can be resized
- B-0437 The focus ring on a server's options is cut by the row below
- B-0438 A routing group's DNS, Geo files and Applies to open in a sheet or drawer
- B-0439 The desktop Info strip cuts the server's name short
- B-0440 Interactive elements do not show the pointer cursor on the desktop
- B-0441 A provider has a Refresh button, and every server can be pinged and every subscription refreshed at once
- B-0442 The simple shell's connect and server buttons jump when the servers drawer opens
- B-0443 The notifications switches do not say what they switch
- B-0444 Split tunnelling's apps have no icons on the desktop
- B-0445 The phone's app picker hides preinstalled apps such as Chrome
- B-0447 The pickers list Glitch VPN's other build and its own process
- B-0448 A settings row overflows in German, a provider toggle sits off its column, «Приоритет» is cut
- B-0358 On the desktop a rule its engine ignores is dimmed with no word
- B-0355 Warning words in `accent-yellow` are hard to read in the light themes
- B-0351 Screens the B-0340 goldens show off the pages
- B-0345 A process rule can be picked only from installed apps
- B-0344 Editing rules through the text view regroups them by outcome
- B-0302 Tab jumps across the screen to an unrelated control instead of finishing its group
- B-0240 Connect with nothing selected does nothing and says nothing
- B-0241 With the keyboard open, the phone's floating bar covers the rule value field
- B-0238 Settings section titles are drawn in the overline style without its capitals

## Notes

B-0339's field (line numbers, highlighting) is the one B-0399's preview reuses: take B-0339 first.

## Done

M9 closed 2026-11-14 at oss b4035140. Every card above is Done but B-0451 (a decision, filed from the last
walk). The whole suite is green there: `flutter analyze` clean, 4287 unit and widget tests, 716 goldens in
batches, `areas --check`. Each merge that moved a screen was walked on the phone and on Windows before the
next card was taken (the rule since dd13136b); plugin v0.2.19 shipped through review, CI and its tag.

## Cost

Agents since the B-0430 merge, as their notifications gave them (tokens, tool calls, minutes):
- Builders (Sonnet, fullstack or domain-dev): B-0429 136k/52/8 and follow-up 95k/28/6; B-0426 387k/180/62;
  B-0432 369k/239/110 (scope changed mid-way from the input row to the drawer); small-defects pack
  (B-0437/39/40/42) 253k/134/43; plugin B-0444/45 221k/131/26; B-0434 549k/241/55; B-0438 364k/177/27;
  B-0441 504k/245/40; B-0447 144k/61/9; checkbox move 93k/32/4; B-0436 363k/142/45; B-0448 319k/115/29 and
  the drawer round 215k/190/36; B-0435 125k/58/11; copywriter 81k/18/3; page texts 115k/35/3;
  design-system sync 296k/112/10.
- Reviewers (Opus): style reviews of B-0429, B-0426, B-0432, B-0445+pack, B-0434, B-0438, B-0441, B-0436,
  B-0448 — 65k-100k and 6-15 calls each, 1-2 minutes; blocking findings 2, 1, 2, 4, 4, 3, 4, 3, 3. The
  plugin's separate reviewer 87k/34/5, none blocking.
- QA (Opus, medium): the cumulative phone walk 241k/172/49 and Windows walk 317k/181/23; d653cd77 330k/219/37;
  379b6def 284k/174/28; 63e117b8 202k/112/19; 6d2b408a 173k/89/18; b4035140 183k/86/12.
- The first Windows walk typed into the person's own window through SendKeys; the rule against it is in
  windows-host since 0138fafd.
