# B-0471: A server can be a favourite on every platform

Domain: data, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person's review of the TV design (B-0469)
Related: B-0469, B-0472

## What happens

There are no favourite servers. The TV design draws a Favourites group, but the phone and the desktop
have none, so nothing could fill it.

## What should happen

A server can be marked a favourite, from its row, in one step, on the phone, the desktop and the TV.
Favourites form a group at the top of server selection (the TV's is drawn in flow T). A favourite
survives a subscription refresh for as long as the server is still in it.

## Notes

The TV draws the mark as an `icon-btn` in the server row (B-0469, review item 9). The phone and the
desktop need frames on the pages first.

## Card
Goal: A server can be marked a favourite and unmarked in one step, and the app knows its favourites as a
group: a contract the TV, the tablet, the phone and the desktop build their ★ and their Favourites group on.
Out of scope: the UI of any shell (B-0469, B-0478, and the phone and desktop rows later). This card is the
data and the provider.
Domains: data. The store holds a favourite for a server. A favourite survives a subscription refresh while
the server is still in it, so it is keyed by what identifies a server across refreshes, not by a row id
that a refresh renews. A Riverpod provider gives the favourites and a toggle.
Contract: the provider and the toggle, named for the domain. The coordinator sends the merged commit to
the UI builders.
Design: K33 (TV row ★, Favourites tile), K36 (tablet), TB6 menu. Favourites is a group listed after Auto.
Copy: none (the strings are in, 53e8294f).
Flows: none; the UI cards walk it.
Done when:
- a Drift schema step with `schemaVersion` bumped and the schema artefacts generated (CLAUDE.md, *A build
  does not run what it did not generate*);
- migration tests from the previous version;
- tests that a favourite survives a refresh that keeps the server, and goes with a refresh that drops it;
- `flutter analyze` is clean, and the data tests that `tool/areas.dart` names pass.
Base: oss at e147678a.

## Phone and desktop drawn, 2026-11-17

f4d3313f..69f0ef04, with B-0472's «Check ping»:
- F1's two-position icon button (☆/★) and F18's «Server options» menu;
- K10–K12 with the Favourites group after Auto;
- flow S steps 16–20: SS9–SS13, SP1 and SP7–SP10, SM14–SM18.

How each surface carries it:
- **Phone:** a ★ on every row, and a provider's server opens its options by a long press.
- **Desktop:** the ★ and ⋮ show under the pointer and in focus, and a favourite's ★ stays at rest.
- **Unmarking the last favourite** keeps the row until the list is left.
- **«No favourites»** keeps the group, inert.
- **«Check ping»** loads in the row's ping slot without re-sorting.

For the person: SM10's Auto caption is cut once own servers' rows reserve the ★ and ⋮. Either the cut
stands, or the phone opens own servers' options by a long press too, as it does for a provider's
servers and as the tablet does.
