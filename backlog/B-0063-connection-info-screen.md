# B-0063: The Info destination draws the old panel, where the pages draw logs and the Routing Inspector

Domain: app-ui, vpn, copy
Kind: debt
Weight: gets in the way
Found: 2026-10-20, B-0040
Related: B-0040, B-0012, B-0021, B-0054

## What happens

The Info destination shows `ConnectionInfoPanel`. The pages' flow I («Сведения о подключении»,
frames IP1–IP3 on the advanced desktop and IM1–IM5 on the phone) adds the logs and the Routing
Inspector, each with a detail panel. The app has none of them.

## What should happen

Build the destination from the pages:

- **The connection strip and card (K22).** On the advanced desktop it is the strip under the window
  header; on the phone, the card on the Info screen. IPv4 and IPv6 sit in two labelled slots, and
  each takes `connectionInfo.address.*` when there is no address.
- **The logs (K23).** The level control is Off / Errors / Info / Debug, which is `setLogsVerbosity`
  −1 / 0 / 1 / 2, Off by default. Then come the search, pause, Clear and Share, and the table, or the
  two-line rows on the phone.
- **The Routing Inspector (K24).** `setConnectionInspector(true)` while its tab or screen is open, and
  off on leaving. The RULE column exists only while the engine reports a rule (Mihomo). The outbound
  tag is drawn in its outcome colour.
- **The detail panel (K25).** It is an inline column on the advanced desktop and an F6 sheet on the
  phone. On an engine that does not report the rule it says so (B-0021's note). «Copy JSON» confirms
  by turning its glyph into the check (F1, B-0054).
- **The phone.** Logs and Routing Inspector are pushed screens behind the Info screen's navigation
  cards (the K21 pattern).

The copy goes through the copywriter before any UI is drawn. The new strings are «Connection info»,
«Log level» and the four levels, «Search logs» and «Search hosts», Clear, the table heads, the detail
labels, «Copy JSON» and «Not reported by Xray-Core» (with the engine as a parameter).

## Notes

What leaves the device through Share and Copy JSON — log lines and connection records — goes past
the security reviewer first. A log line from the core can carry a server address or an identifier
from a config link, and nothing in the app yet says what of it may leave; the app's own rule for its
logs is `docs/map/data.md`, *The encrypted database* (only a type name and a result code).
The uncommitted Figma-era `ConnectionInfoScreen` is on `wip/old-figma-ui` for reference (B-0012).
