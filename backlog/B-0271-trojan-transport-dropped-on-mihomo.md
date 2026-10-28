# B-0271: A Trojan link's h2 transport or HTTP header is dropped when it runs on mihomo

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-10-26, the security review of the core's B-0225 fix
Related: B-0225
Milestone: B-0068 (M2)
Lands in: libglitchcore

## What happens

`mihomoconfig.ProxyMapFromLink` turns a Trojan link with `type=h2` or `headerType=http` into a plain TLS
Trojan proxy with no transport options, so a connect or a ping on mihomo uses another transport than
the link names. TLS and its verification stay on; only the transport differs. Auto mode already sends
such links to mihomo, since xray cannot carry them.

## What should happen

mihomo carries the transport the link names (its Trojan `network: h2` / the HTTP options), or the link
is refused on mihomo with a reason, rather than run as something else.

## Done

Core v0.2.6 (512dd10): mihomo carries a Trojan link over tcp/raw, ws, httpupgrade and grpc, and refuses h2,
an HTTP tcp header, xhttp, kcp, quic and any other transport rather than running another one; plugin
v0.2.6; the app pins it (9d30ab6e) and its mirror (`mihomoCarries`, e86a2afa) keeps such links off mihomo.
