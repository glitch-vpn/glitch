# K28 · Diagnostics, step 3 — the rules under the card

## Result

- Step 3: under the indicator, a summary — «28 of 30 servers answering» in the title role; under it, failures by kind: the kind in label-s muted-fg, the count in code-s danger 8 along, kinds 24 apart. With no failures, no row.
- Below, the same server rows as K27, with results, from the top of the list. Connect is the time to the first check's answer through the server, handshake included.
- A stopped run: under the summary, a body-s muted-fg line «Stopped at 12 of 30 servers» — checked, out of the provider's servers; the list holds only the checked ones.
- Closing step 3 (×, Esc, the scrim; on the phone a swipe and Back) before the report is saved or shared opens the F13 dialog «Discard the report?» with «Cancel» and «Discard» (danger). After Save or Share, × closes at once, with no dialog (DS5).

## Actions

- At the bottom, two F1 buttons of equal width, 12 apart, the primary at the right. Desktop: Share is secondary, Save is primary (the save-file dialog). Phone: Save is secondary, Share is primary (the system's share sheet).
- «Open provider support» is an F1 link in its external form (arrow_outward 12) above the buttons, only when the provider set a support-url: a press opens the browser. My own servers never has it.
- Until Save or Share, the report stays on the device.

## Report

- One JSON file: the app, core and engine versions, the OS, the routing mode, the provider's name; for each server — the name, protocol and host, the ping, connect (the time to the first check's answer, or the failure's type and code), the status and time of each check, the exit address; the core log at Debug — per server, only the lines that name that server's host or the check address's host, the last 300; redacted by how it is built.
- It holds no keys, UUIDs, passwords or subscription address, no other providers, and no HWID.
