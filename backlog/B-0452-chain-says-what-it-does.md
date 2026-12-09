# B-0452: A chain in a rule's outcome says what it does

Domain: copy, app-ui, design
Kind: idea
Weight: gets in the way
Found: 2026-11-14, the person (M9's open questions)
Related: B-0177, B-0181, B-0182

## What happens

A rule's «Server» outcome can name a chain: traffic goes through several servers in turn. Nothing on the
screen says so in a few words, and a chain the engine cannot carry turns the rule into a block with only a
mark.

## What should happen

The person, 2026-11-14: make it clearer, not a wiki. The chain choice in Route to and a chain's row say what
a chain is in one short line in the field's terms, and a chain the engine cannot carry says so where the
mark is, in a few words. The technical writer's style and the copy rules (CLAUDE.md, *How copy reads*;
`docs/map/copy.md`).

## How to see it

Settings → Routing (Advanced), Add rule → Server → Route to; a rule with a chain in the table.

## Evidence

The person's answer, 2026-11-14.

## Notes

xray carries a chain for vless, vmess, shadowsocks and trojan hops; mihomo carries more through
dialer-proxy. An uncarried chain becomes a block with the notCarried mark.

The person approved both strings, 2026-11-14.

## Done

294fa134, 98aa1855, fee2838a: Route to's chain line says traffic goes through each server in order and exits at the last; a chain the engine cannot carry reads «Chain not supported by $engine»; the pages carry both. Walked at fee2838a on the phone and Windows, 2026-11-15. The leftover `app.glitch.vpn.debug` bypass rule on the phone was deleted as the person asked.
