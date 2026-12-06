# B-0648: The TV's accept screen may show a received config's private key on screen

Domain: app-ui, design
Kind: defect
Weight: gets in the way
Found: 2026-12-03, the send-to-TV walk (phone → stick, an AmneziaWG config)
Related: B-0469, B-0473

## What happens

After Send to TV, the stick opens Add configuration with the received config in the editor, in plain text,
before «Добавить». The walk saw the [Peer] part and long parameter values; it did not scroll up, so whether the
[Interface] `PrivateKey` is on screen is unchecked. A TV is a shared screen: a key shown there is seen by the
room and by any capture of the screen.

## What should happen

A received config's secrets (a WireGuard/AmneziaWG `PrivateKey`, a `PresharedKey`, a password or UUID in a
link) are not shown in plain text on the accept screen; the TV shows what the user needs to decide (the
server's name, address, protocol) and adds on OK. Check against K38 and the add flow's frames (K7, F2).

## How to see it

Stick, receive from the phone a config with a private key; on the accept screen scroll to the top.

## Drawn and approved, 2026-12-06
The designer drew TV152 (an AmneziaWG config: the Server block, name, protocol, address), TV153 (a server link: TV86's
Server block, no UUID or password) and TV154 (a subscription: TV85's masked address), following TV85/TV86 (B-0574),
merged as proposals in `f58d14543`. The person approved them on 6 Dec 2026 (q117, «Утвердить TV152–TV154»), and
decided that a link typed on the TV itself (TV20) keeps TV21's editor (q118, «Оставить редактор для набранной»): the
summary is for what arrives from outside. The frames are marked approved on the pages.

## Card
Goal: a config that arrives on the TV by Send to TV opens at K7's step 2.2 as TV152–TV154 show: an AmneziaWG or
WireGuard config as its Server block (name, protocol, endpoint), a server link as TV86's Server block, a subscription
as TV85's masked address with no show or copy; Add in focus at the right of the band; Back asks «Stop adding?» as TV21
does. No raw config text, key, UUID or password is drawn on that screen. A link typed on the TV (TV20) keeps TV21's
editor (q118). What is added on Add is exactly the config received.
Domains: app-ui (TV) — the TV's receive path that now opens TV21's editor, reusing what TV85/TV86 built for a link
from outside (B-0574): one confirmation, no second.
Design: TV152, TV153, TV154 (approved 2026-12-06, q117), TV85, TV86, TV21; K34's rules (the B-0648 bullet).
Copy: none new.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names; walked on the stick after the merge.
Done when: a received AWG config, server link and subscription each open the confirmation and add on OK (tests pump
each, and assert no key, UUID or password text is in the tree); a typed link still opens the editor; goldens for
TV152–TV154 drawn and looked at; `flutter analyze` clean; areas `--check` and the named tests outside `test/golden`
pass; `dart run tool/merge_task.dart <branch> --dry-run --no-tests` passes.
Base: oss at 7d4c040ef

## Done
`42960e0a4` and the four commits before it, merged with the whole suite and the goldens. A config that arrives on the TV
by Send to TV opens TV152–TV154: its server's name, protocol and address, or a masked subscription; no raw text, key,
UUID or password on screen or in the accessibility tree; Add stores the config as received. A config file is sent with
the server's saved name in a leading comment that an older TV keeps and the core skips. A link typed on the TV keeps
the editor (q118). Walked on 6 Dec 2026: from the phone, Send to TV of an AmneziaWG server; the stick showed
«192.0.2.42:585 · awg · 192.0.2.42:585» (the server's saved name is its endpoint) and no key, and Add returned to
Home. Left open: B-0670 (several servers, drawn, waits on q122) and B-0671 (Load from file on the TV still shows a key).
