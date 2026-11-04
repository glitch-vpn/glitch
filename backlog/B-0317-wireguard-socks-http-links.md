# B-0317: The app does not read `wireguard://`, `socks://` or `http://` links

Domain: data, vpn
Kind: feature
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0177
Milestone: B-0067 (M1)

## What happens

`wireguard://`, `socks://` and `http://` server links are refused (`subscription.md`), while v2rayNG and Hiddify read them and mihomo carries them. `ssr://` and Hysteria v1 stay refused: dead protocols.

## What should happen

The person, 2026-10-28: add them. The parser reads each into a server, the engine mirror knows which engine carries it, the core builds it, and the pages list it. socks and http also serve as chain hops (B-0177).

## Plan, 2026-10-29

- Core is the parser of record. `wireguard://`/`wg://` fold into the existing WireGuard path
  (`awgconfig.NormalizeToINI`), keeping `reserved`, `dns` (as `DNS=`) and any AWG keys (which make it
  `amneziaWg`); `socks://`, `socks5://`, `socks5h://` and `http://`/`https://` proxies get builders on both
  xray and mihomo, so a mixed group can stay on xray. Userinfo plain `user:pass` or base64, read by the
  last `@`. Redaction: the socks schemes join `shareLinkSchemes`; http links already lose userinfo and tail.
- Plugin: doc of `VpnServerInfo.protocol`, then the pin.
- App: `ServerProtocol.socks` and `.http`, parser cases (v2rayNG, v2rayN, Hiddify spellings), the engine
  mirror, Clash `type: socks5`/`http`, docs and the provider page.

Decided by the coordinator, following the rules already in place:
- An `http(s)://` proxy line counts only in a body the provider signed (a subscription header or metadata
  line), with the strict shape (explicit port, empty path, no query but `sni`); unsigned, it stays an
  unreadable line (B-0321). A single pasted `http(s)://` line imports as a server only with userinfo or a
  `#name`; otherwise it is a subscription address.
- `socks4://` is refused as unsupported: mihomo has no SOCKS4 outbound and reading it as SOCKS5 would
  misdescribe it.
- An `https://` proxy with `insecure=1` is refused, like every other skip-verification link.

## After the core review, 2026-10-29

- `http(s)://` proxies run on xray only: mihomo skips a rule whose target lacks UDP and falls through to
  DIRECT, so UDP through an http proxy would leave in the clear; xray drops it. The app's mirror says the
  same.
- A link's userinfo holding `/` or `@` is read only when it is pure base64 (the v2rayNG form); otherwise the
  link is refused, so the app and the core always dial the host a URL parser shows.
- Control characters are refused in the decoded login, password, name and query values too.
- A `DNS=` with no usable IPv4 server continues awg's ladder to 1.1.1.1.
- The person, 2026-11-04: a plain `socks://` or `http://` server (no TLS) is marked as unencrypted in the
  list; `https://` is not. The mark needs a frame and copy (the design batch, with K8's protocol line).

## Paused, 2026-10-29

- Core: branch `feat/wireguard-socks-http-links` (worktree `libglitchcore-m2h`), rebased on main 8b645e7
  (B-0330), reviewed twice; the combined gate for v0.2.10 was stopped before it finished, so rerun it.
- App: unfinished work kept as a WIP commit on `worktree-agent-a6c32877d48ff8399`
  (`.claude/worktrees/agent-a6c32877d48ff8399`); not reviewed, not tested.

## Done

Released in core v0.2.10, plugin v0.2.10; the app reads the links (feat/B-0317-links merged) and pins it. The unencrypted mark is B-0336.
