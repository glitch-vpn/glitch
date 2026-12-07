# B-0667: On mihomo a VLESS xhttp link runs without its extra

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-12-06, the review of B-0666, libglitchcore v0.2.39 `internal/mihomoconfig/mihomoconfig.go:1122-1133`
Related: B-0460, B-0662, B-0666, B-0271, B-0668

## What happens
The core's mihomo parser builds a VLESS xhttp link's `xhttp-opts` from `path`, `host` and `mode` only; nothing in
`internal/mihomoconfig` reads `extra`. So on mihomo the link runs without everything xhttp keeps there: its
`downloadSettings` (its own address, security and sockopt), headers, padding, `xmux`, `noGRPCHeader` and post sizes.
A server that needs them fails or behaves differently, with no word. Mihomo is the stored engine on the test phone,
and since B-0666 an xhttp group xray refuses can move to mihomo.

## What should happen
On mihomo an xhttp link's `extra` is carried as far as mihomo's own xhttp options reach (read mihomo's adapter for
v1.19.34, B-0662), each field mapped exactly; a link whose `extra` holds a field mihomo cannot carry is refused with
its reason, so `auto` runs it on xray. The app's `mihomoCarries` follows the core in the same change (B-0666's mirror).

## How to see it
Build a mihomo config from `vless://…@example.com:443?type=xhttp&security=tls&extra=<{"downloadSettings":{…},"headers":{…}}>`
and read its `xhttp-opts`: only path, host and mode.

## Evidence
`review-claude` of B-0666 (session scratchpad, `b0666-review/`): «mihomoconfig.go:1122-1133 builds xhttp-opts from
path, host and mode only, and nothing in internal/mihomoconfig reads extra».

## Notes
Same class as B-0271 (a Trojan transport dropped on mihomo), done. Belongs with the core's mihomo work (B-0460's Core C,
after B-0662's update), since mihomo's xhttp options depend on its version.

## Card (with B-0668)
Goal: on mihomo a VLESS xhttp link carries its `extra` as far as mihomo's xhttp options reach, each field mapped
exactly — mihomo v1.19.34 already maps xray's `extra` into its native `xhttp-opts` in `common/convert/v.go` (headers,
padding, uplink method, session and sequence placement, POST sizes, `reuse-settings` for XMUX, `download-settings` with
its own server, port, path, headers, TLS/REALITY, certificate and reuse options): reuse or follow that converter rather
than write a second one. A link whose `extra` holds a field mihomo cannot carry is refused on mihomo with its reason, so
`auto` runs it on xray; a link carried before, with no `extra`, builds exactly as before. B-0668 in the same change: a
VLESS link with `type=splithttp` is xhttp on mihomo, as on xray (or refused there if mihomo's converter cannot carry it).
`extra` is decoded once, as `internal/xrayconfig` does (`parseXHTTPExtra`), with the same refusals (`env:` values, a
`downloadSettings` without an address or port).
Repository: libglitchcore, branch `b0667-mihomo-xhttp` in `F:/projects/Glitch-VPN/libglitchcore-wt-b0667`, off main 5eef1d7.
Done when: tests per mapped field, per refused field, splithttp, and links without `extra` unchanged; the core's gate
passes; two reviewers on other models find nothing blocking; then the chain (release, plugin, app pin; the app's
`mihomoCarries` follows until B-0669 replaces it).

## Core landed, 2026-12-06
libglitchcore `b6c8473` on main, released as v0.2.41, after two rounds (GPT in Cursor) and reviews by Claude and Gemini
that measured each field on xray and mihomo. On mihomo a VLESS xhttp link now carries its `extra` with the meaning xray
gives it (upload headers, padding, placement, POST sizes, XMUX; a download leg with its own address, transport, TLS or
REALITY identity, fingerprint, XMUX and keep-alive), and a field mihomo cannot carry with that meaning refuses the link on
mihomo with its reason (`sockopt`, `finalmask`, download trust certificates, `allowInsecure`, padding or placement it
cannot keep off the download leg). `extra` is decoded by the same code as on xray. `splithttp` is xhttp (B-0668). A later
HTTP/3 hop resolves through the previous hop; a VLESS REALITY link without its public key is refused on both engines
(B-0674). The app's pin moves with B-0669, which replaces the app's copy of the engines' rules, so no copy has to learn
these refusals by hand.

## Done
In the app with B-0669's pin (plugin v0.2.43 over core v0.2.42, oss `c9e033f69`, 2026-12-07); the app's copy of the
mihomo rules went with B-0669, so the core's refusals are the app's.

## Cost
fullstack (GPT-6.2 Sol in Cursor), two rounds; domain-reviewer (Claude Opus in Claude Code) and (Gemini 4 Neon High in
agy), a review each and a recheck.
