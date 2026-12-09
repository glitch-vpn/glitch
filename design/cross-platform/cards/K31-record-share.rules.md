# K31 · Share logs and routes — the rules under the card

## The container

- Share in the logs toolbar (K23) and the Routing Inspector (K24) — on the phone, in those screens' headers — opens this container, not the system's share sheet at once: on the desktop an F12 drawer (×, Esc, the scrim), on the phone an F6 sheet without × (a swipe, Back, the scrim), by content up to 80% (675). The title is «Share», as on K29.
- The body: a «Hide app names» row and, 12 under it, the preview; the footer is Copy and Share. Nothing leaves the device until Copy or Share is pressed; closing the container hands nothing over.
- The footer is two F1 secondaries of equal width, 12 apart: Copy (copy) on the left, Share (share) on the right. Copy confirms itself (F1 «copied»: copy becomes a check in accent-green for 1s, the label stays), with no toast. Share hands the preview's text to the system's share sheet. Both take exactly the text in the preview.

## The preview

- The F2 config editor — the same one as in K7's add step (AS2): exactly the text that will leave, already past RecordRedactor and in the form the switch sets. Read-only: the filled look (a strong-muted ring), no caret and no message line; the text can be selected.
- A number on every record: logs are one line a record (UTC time, level, component, message — shareText); the inspector is one line a route (time, status, engine, network, host:port, inbound, the exit as the core's tag, the rule in brackets; no source — connectionsShareText). A long record wraps at a token's edge and does not take a new number. The editor colours only INI, YAML and JSON — log and route lines go without highlighting.
- It grows with the text until the container hits its limit — the sheet at 675, the drawer at the window's bottom — then scrolls inside, vertically only, with a thin scroller; the switch's row and the buttons stay put. The field will not go under three lines — then the container's body scrolls.

## Hide app names

- An F19 row: visibility_off, a row-title label, an F3 toggle; a press anywhere on the row toggles it, hover is surface2. Off each time the container opens, and not remembered between shares. The label is a draft for the copywriter.
- Off — app and process names leave as they stand on the screen: the Android package and the Windows exe in brackets after the source in a mihomo log and in a ProcessName rule. On — they leave as <app>. The preview changes as soon as the switch is clicked.
- The rest of RecordRedactor's editing applies in either position: addresses become <ip>, your own servers' hosts <server>, server names from links <proxy>, keys and tokens <redacted>, links down to the scheme, host and port, and a route has no source.
