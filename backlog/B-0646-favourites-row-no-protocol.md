# B-0646: Favourites' rows show no protocol

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-03, the person
Related: B-0612

## What happens

In Favourites a server's row does not show its protocol, where the same server in its provider's list does.

## What should happen

A row in Favourites shows the protocol line as every server row does, beside the provider it comes from
(Favourites is a group of servers like a provider's, which shows each row's provider).

## How to see it

Star a server, open Favourites (phone, desktop, TV): its row has no protocol.

## Card
Goal: Favourites' rows show the protocol as every server row does, on every shell.
Out of scope: anything else in Favourites.
Domains: app-ui — the row that Favourites draws and the data it is given (the protocol line, `ProtocolLine`).
Contract: none. Favourites is a group of servers drawn by the same rows as a provider's; find where it takes
another path or drops the field.
Design: the server row as drawn (K-frames for the list and the table; Favourites shows the provider too).
Copy: none.
Flows: the sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a widget test shows a Favourites row with its protocol (it fails before the fix) on the phone and
the desktop list; goldens that move redrawn and read; `flutter analyze` clean; `tool/merge_task.dart <branch>
--dry-run --goldens` passes.
Base: oss at 77a84e505

## Done
28be0fe00 (design: K11, K33, K42's search rows), 74ccc0aff, 5dade0312 — the design had put the provider in the protocol line's place; the person wanted both. A Favourites row (and the all-servers search) reads the provider, 8 px, then the protocol line; the provider gives way to an ellipsis, the protocol stays whole. Phone, desktop list and TV; the table keeps its protocol column.

## Cost
- fullstack, Sonnet: 132k tokens, 75 tool calls, 27 min.
- designer, Opus: 197k tokens, 56 tool calls, 7 min.
