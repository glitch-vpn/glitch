# B-0501: The user makes groups of servers from several providers

Domain: data, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-17, the person, while Favourites became a group (B-0471)
Related: B-0471

## What happens
Servers are grouped only by where they came from (a provider's subscription, the user's own) and by the
star. A user who wants the servers an AI service works through, from several providers, in one place
has nowhere to put them.

## What should happen
The user creates a named group («Gemini»), adds servers to it from any provider by reference, as a star
does, and uses it as any group: its list by ping, Ping all, its Auto, the choice. A server a provider
drops on a refresh leaves the group. The group can be renamed and deleted.

## Notes
The person, 2026-11-17: not for now; the most likely work after the release. B-0471 models Favourites
as a `CollectionGroup` read through one membership interface so this lands as `collections` and
`collection_members` tables keyed by the server's refresh-proof key, with Favourites moved into a
built-in collection in the same schema step.
