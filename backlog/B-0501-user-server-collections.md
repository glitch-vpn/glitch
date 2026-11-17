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
does, and servers of its own as «Мои серверы» takes them, and uses it as any group: its list by ping, Ping all, its Auto, the choice. A server a provider
drops on a refresh leaves the group. The group can be renamed and deleted.

## Notes
The person, 2026-11-17: not for now; the most likely work after the release. A group holds members of
two kinds, its own servers and references to servers other groups own (B-0471, «How the group is
modelled»), so this lands as user groups in the groups' table and a `group_members(group_id,
server_key)` table for references, with Favourites' mark moved into it in the same schema step.
