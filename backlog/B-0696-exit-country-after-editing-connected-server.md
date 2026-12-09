# B-0696: An edited server can take the old exit's country

Domain: vpn, data
Kind: defect
Weight: cosmetic
Found: 2026-12-09, the review of B-0691, read from the code only
Related: B-0691

## What happens
When the user edits the config of the server the tunnel is connected to and gives it a new host, the session still
runs on the old endpoint until Reconnect. An exit-country answer that arrives in that window (`exitCountryLearning`,
`lib/data/exit_country_learning.dart`, which stores the country on the connected server's row) would store the old
exit's country on the row that now holds the new link, and `replaceServerConfig` cleared the country only at the
moment of the edit.

## What should happen
A country learned from a session belongs to the link that session runs: it is stored only while the row still holds
that link (compare the row's `rawLink`, or the host, with the session's), so an edit before Reconnect drops it.

## How to see it
Not reproduced. Connect to an own server, edit its config to another host while connected, and watch the row's country
before pressing Reconnect, on a server whose link names no flag.

## Notes
Not part of B-0691's diff; the reviewer saw it while checking the country rule of `replaceServerConfig`.

## Done
Pull request #9: the country the core's echo names for a session's exit is stored only while the server still holds
the link the session runs (the store matches the link in the same update), so an own server edited to a new link before
Reconnect no longer takes the old exit's country; a name-only change stays the same server, as a refresh pairs it.
Data tests 2702 passed; CI green. Not walked on a device.
