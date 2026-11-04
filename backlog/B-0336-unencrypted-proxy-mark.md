# B-0336: A plain SOCKS or HTTP server is not marked as unencrypted

Domain: design, app-ui, copy
Kind: feature
Weight: blocks a release
Found: 2026-11-04, the person's decision on B-0317; the security review of its app half
Related: B-0317
Milestone: B-0072 (M6)

## What happens

The app reads plain `socks://` and `http://` servers (B-0317), which send the login and every destination
in the clear. `ParsedServer.isUnencrypted` / `isUnencryptedProxyLink` say so, but nothing draws it, and
the K8 protocol line gives socks and http the neutral `strongMuted` colour as a placeholder.

## What should happen

The person, 2026-11-04: such a server is marked as unencrypted wherever a server is shown (the server row,
the details, the connection card); `https://` is not. The design draws the mark and names the socks and
http colours in K8 first, the copywriter writes the string in six locales, then the screens read the flag.
