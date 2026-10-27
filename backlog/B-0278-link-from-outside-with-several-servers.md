# B-0278: A link from outside that carries several servers is refused

Domain: design, app-ui, copy
Kind: decision
Weight: gets in the way
Found: 2026-10-27, B-0114
Related: B-0114, B-0022
Milestone: B-0070 (M4)

## What happens

A `glitchvpn://` link whose payload holds more than one server is refused as «This link could not be
read»: the pages draw the confirmation for a subscription and for one server only. The same payload
pasted into the add stepper is read.

## What should happen

The person decides: a confirmation that lists the servers (their names, the count, no addresses beyond
host:port), or the add stepper opened with the servers read as a paste would read them. The pages draw
it, the copywriter names it.

## Decided, 2026-10-27

q52: the add stepper opens with the servers read, as after a paste.

2026-10-27, the person: the stepper does not draw the link's raw text (it carries UUIDs, passwords and
keys); its field shows a summary «$n servers from a link» / «$n сервер(а/ов) из ссылки», and the read
list below names each server (name, protocol, host), clamped. Add stores them as a paste would.

## Done

A link with several servers opens the stepper holding them: the field shows «$n servers from a link», the
list names each (name, protocol, host) clamped, Add stores them as a paste would; the user's own text is
never replaced. The pages do not draw this state yet.

2026-10-27, the person, after weighing it: a link with several servers fills the field exactly as a paste
does (its text, step 2.1), no summary and no list — the link already travelled through other apps, so
hiding it on screen protects nothing. The guard stays: an incoming link never replaces text in the field.
